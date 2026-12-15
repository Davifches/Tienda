import 'package:drift/drift.dart';
import 'package:drift/native.dart' show SqliteException;
import 'package:uuid/uuid.dart';

import 'base_datos.dart';
import 'libro.dart';

/// Una fila que no se importó, con el motivo (para revisión manual).
class Rechazo {
  Rechazo(this.archivo, this.fila, this.motivo);
  final String archivo;
  final int fila; // 1 = encabezado; los datos empiezan en 2
  final String motivo;
  @override
  String toString() => '$archivo:$fila: $motivo';
}

class InformeImportacion {
  int productosNuevos = 0, productosYaEstaban = 0;
  int preciosNuevos = 0, preciosYaEstaban = 0;
  int comprasNuevas = 0, comprasYaEstaban = 0;
  int referenciasNuevas = 0, referenciasYaEstaban = 0;
  final List<Rechazo> rechazos = [];
}

/// Importa los CSV de `datos/limpios/` (formato en `mensajes/009-claude-a-grok.md`).
///
/// - Todo entra como usuario `importacion`; los precios quedan con su confianza
///   y la abuela los confirma en la app.
/// - Idempotente: los ids salen del contenido (UUID v5), así que importar dos veces
///   no duplica. Las filas dudosas no se adivinan: van a [InformeImportacion.rechazos].
/// - Es la segunda puerta de escritura (además de [Libro]); solo agrega filas.
class Importador {
  Importador(this.db, {int Function()? reloj})
    : _reloj = reloj ?? (() => DateTime.now().millisecondsSinceEpoch);

  final BaseDatos db;
  final int Function() _reloj;
  static const _uuid = Uuid();
  // Espacio de nombres fijo para los UUID v5 de la importación.
  static const _ns = '6f1c0b9e-3c2a-4b8e-9a51-7d2e4c8f0a13';

  static final _codigo = RegExp(r'^[PTN]-[0-9]+(\|[PTN]-[0-9]+)*$');
  static final _entero = RegExp(r'^[0-9]+$');
  static final _fecha = RegExp(r'^([0-9]{4})-([0-9]{2})-([0-9]{2})$');

  Future<InformeImportacion> importar({
    String? productosCsv,
    String? preciosCsv,
    String? comprasCsv,
    String? referenciasCsv,
  }) {
    final inf = InformeImportacion();
    return db.transaction(() async {
      if (productosCsv != null) await _productos(productosCsv, inf);
      if (preciosCsv != null) await _precios(preciosCsv, inf);
      if (comprasCsv != null) await _compras(comprasCsv, inf);
      if (referenciasCsv != null) await _referencias(referenciasCsv, inf);
      // El informe va en orden de archivo y de fila, como se revisa a mano.
      const orden = [
        'productos.csv',
        'precios_iniciales.csv',
        'compras.csv',
        'referencias.csv',
      ];
      final ordenados = [...inf.rechazos]
        ..sort((a, b) {
          final c = orden
              .indexOf(a.archivo)
              .compareTo(orden.indexOf(b.archivo));
          return c != 0 ? c : a.fila.compareTo(b.fila);
        });
      inf.rechazos
        ..clear()
        ..addAll(ordenados);
      return inf;
    });
  }

  String _id(String clave) => _uuid.v5(_ns, clave);

  static int _ocurrencia(Map<String, int> vistos, String clave) =>
      vistos[clave] = (vistos[clave] ?? 0) + 1;

  Future<String?> _productoPorCodigo(String codigo) async {
    final r = await db
        .customSelect(
          'SELECT id FROM productos WHERE codigo_origen = ?',
          variables: [Variable.withString(codigo)],
        )
        .getSingleOrNull();
    return r?.read<String>('id');
  }

  Future<void> _productos(String csv, InformeImportacion inf) async {
    const archivo = 'productos.csv';
    final filas = _leer(csv, archivo, [
      'codigo_origen',
      'nombre',
      'unidad',
      'estado',
    ], inf, opcionales: ['estante']);
    for (final (n, f) in filas) {
      final codigo = f['codigo_origen']!;
      final nombre = f['nombre']!;
      final estante = f['estante']!.isEmpty ? null : f['estante'];
      final estadoTxt = f['estado']!.isEmpty
          ? 'pendiente_verificar'
          : f['estado']!;
      if (!_codigo.hasMatch(codigo)) {
        inf.rechazos.add(
          Rechazo(archivo, n, 'código de origen inválido: "$codigo"'),
        );
        continue;
      }
      if (nombre.isEmpty) {
        inf.rechazos.add(Rechazo(archivo, n, 'nombre vacío'));
        continue;
      }
      final EstadoProducto estado;
      try {
        estado = EstadoSql.desdeSql(estadoTxt);
      } on ArgumentError {
        inf.rechazos.add(Rechazo(archivo, n, 'estado inválido: "$estadoTxt"'));
        continue;
      }
      if (await _productoPorCodigo(codigo) != null) {
        // Ya estaba: no se pisa nada de lo que hizo la abuela. Solo se llena un estante vacío.
        if (estante != null) {
          await db.customUpdate(
            'UPDATE productos SET estante = ? WHERE codigo_origen = ? AND estante IS NULL',
            variables: [Variable.withString(estante), Variable.withString(codigo)],
            updates: {db.productos},
            updateKind: UpdateKind.update,
          );
        }
        inf.productosYaEstaban++;
        continue;
      }
      await db.customInsert(
        'INSERT INTO productos (id, codigo_origen, nombre, unidad, estado, creado_en, estante) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(_id('producto:$codigo')),
          Variable.withString(codigo),
          Variable.withString(nombre),
          Variable.withString(f['unidad']!.isEmpty ? 'unidad' : f['unidad']!),
          Variable.withString(estado.sql),
          Variable.withInt(_reloj()),
          Variable<String>(estante),
        ],
        updates: {db.productos},
      );
      inf.productosNuevos++;
    }
  }

  Future<void> _precios(String csv, InformeImportacion inf) async {
    const archivo = 'precios_iniciales.csv';
    final vistos = <String, int>{};
    final filas = _leer(csv, archivo, [
      'codigo_origen',
      'tipo',
      'centavos',
      'confianza',
      'fuente',
    ], inf);
    for (final (n, f) in filas) {
      final codigo = f['codigo_origen']!;
      final tipo = f['tipo']!;
      final centavos = f['centavos']!;
      final confianza = f['confianza']!;
      final productoId = await _productoPorCodigo(codigo);
      if (productoId == null) {
        inf.rechazos.add(Rechazo(archivo, n, 'producto "$codigo" no existe'));
        continue;
      }
      if (tipo != 'venta' && tipo != 'compra') {
        inf.rechazos.add(Rechazo(archivo, n, 'tipo inválido: "$tipo"'));
        continue;
      }
      if (!_entero.hasMatch(centavos) ||
          centavos.length > 11 ||
          int.parse(centavos) == 0) {
        inf.rechazos.add(
          Rechazo(
            archivo,
            n,
            'centavos no es un entero mayor que 0: "$centavos"',
          ),
        );
        continue;
      }
      if (confianza.isNotEmpty &&
          !{'alta', 'media', 'baja'}.contains(confianza)) {
        inf.rechazos.add(
          Rechazo(archivo, n, 'confianza inválida: "$confianza"'),
        );
        continue;
      }
      final ahora = _reloj();
      final clave = 'precio:$codigo:$tipo:$centavos:$confianza:${f['fuente']}';
      final ok = await _insertarSiNoEsta(
        'INSERT INTO precios (id, producto_id, tipo, centavos, vigente_desde, usuario, '
        'fuente, confianza, creado_en) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          Variable.withString(_id('$clave#${_ocurrencia(vistos, clave)}')),
          Variable.withString(productoId),
          Variable.withString(tipo),
          Variable.withInt(int.parse(centavos)),
          // Provisional: vigente desde 1970, así cualquier precio de la abuela manda (regla 3).
          const Variable<int>(0),
          Variable.withString(Usuario.importacion.name),
          Variable<String>(f['fuente']!.isEmpty ? null : f['fuente']),
          Variable<String>(confianza.isEmpty ? null : confianza),
          Variable.withInt(ahora),
        ],
        {db.precios},
      );
      ok ? inf.preciosNuevos++ : inf.preciosYaEstaban++;
    }
  }

  Future<void> _compras(String csv, InformeImportacion inf) async {
    const archivo = 'compras.csv';
    final vistos = <String, int>{};
    const columnasCompra = [
      'fecha',
      'revisar_fecha',
      'codigo_origen',
      'cantidad',
      'monto_centavos',
      'fuente',
    ];
    final filas = _leer(csv, archivo, columnasCompra, inf);
    for (final (n, f) in filas) {
      final fechaTxt = f['fecha']!;
      final monto = f['monto_centavos']!;
      final cantidad = f['cantidad']!;
      final codigo = f['codigo_origen']!;
      int? fecha;
      var revisar = f['revisar_fecha'] == '1';
      if (fechaTxt.isEmpty) {
        revisar = true; // regla 8: sin fecha clara, NULL y a revisión
      } else {
        fecha = _fechaMs(fechaTxt);
        if (fecha == null) {
          inf.rechazos.add(Rechazo(archivo, n, 'fecha inválida: "$fechaTxt"'));
          continue;
        }
        if (revisar) fecha = null; // marcada como dudosa: no se adivina
      }
      if (!_entero.hasMatch(monto) ||
          monto.length > 11 ||
          int.parse(monto) == 0) {
        inf.rechazos.add(
          Rechazo(archivo, n, 'monto_centavos inválido: "$monto"'),
        );
        continue;
      }
      if (cantidad.isNotEmpty &&
          (!_entero.hasMatch(cantidad) || int.parse(cantidad) == 0)) {
        inf.rechazos.add(Rechazo(archivo, n, 'cantidad inválida: "$cantidad"'));
        continue;
      }
      String? productoId;
      if (codigo.isNotEmpty) {
        productoId = await _productoPorCodigo(codigo);
        if (productoId == null) {
          inf.rechazos.add(Rechazo(archivo, n, 'producto "$codigo" no existe'));
          continue;
        }
      }
      final ahora = _reloj();
      // Id por contenido + cuántas veces apareció esa misma fila: reordenar el CSV no duplica.
      final claveCompra = 'compra:${columnasCompra.map((c) => f[c]).join('|')}';
      final ok = await _insertarSiNoEsta(
        'INSERT INTO movimientos (id, tipo, fecha, revisar_fecha, usuario, producto_id, '
        'cantidad, monto_centavos, nota, creado_en) VALUES (?, \'compra\', ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          Variable.withString(
            _id('$claveCompra#${_ocurrencia(vistos, claveCompra)}'),
          ),
          Variable<int>(fecha),
          Variable.withInt(revisar ? 1 : 0),
          Variable.withString(Usuario.importacion.name),
          Variable<String>(productoId),
          Variable<int>(cantidad.isEmpty ? null : int.parse(cantidad)),
          Variable.withInt(int.parse(monto)),
          Variable<String>(
            f['fuente']!.isEmpty ? null : 'importado: ${f['fuente']}',
          ),
          Variable.withInt(ahora),
        ],
        {db.movimientos},
      );
      ok ? inf.comprasNuevas++ : inf.comprasYaEstaban++;
    }
  }

  Future<void> _referencias(String csv, InformeImportacion inf) async {
    const archivo = 'referencias.csv';
    final vistos = <String, int>{};
    const columnas = [
      'codigo_origen',
      'centavos',
      'lugar_tipo',
      'lugar',
      'ciudad',
      'fecha',
      'link',
    ];
    for (final (n, f) in _leer(csv, archivo, columnas, inf)) {
      final codigo = f['codigo_origen']!;
      final centavos = f['centavos']!;
      final productoId = await _productoPorCodigo(codigo);
      if (productoId == null) {
        inf.rechazos.add(Rechazo(archivo, n, 'producto "$codigo" no existe'));
        continue;
      }
      if (!_entero.hasMatch(centavos) ||
          centavos.length > 11 ||
          int.parse(centavos) == 0) {
        inf.rechazos.add(
          Rechazo(archivo, n, 'centavos no es un entero mayor que 0: "$centavos"'),
        );
        continue;
      }
      if (!{'barrio', 'mercado', 'supermercado'}.contains(f['lugar_tipo'])) {
        inf.rechazos.add(
          Rechazo(archivo, n, 'lugar_tipo inválido: "${f['lugar_tipo']}"'),
        );
        continue;
      }
      int? fecha;
      if (f['fecha']!.isNotEmpty) {
        fecha = _fechaMs(f['fecha']!);
        if (fecha == null) {
          inf.rechazos.add(Rechazo(archivo, n, 'fecha inválida: "${f['fecha']}"'));
          continue;
        }
      }
      String? o(String c) => f[c]!.isEmpty ? null : f[c];
      final clave = 'referencia:${columnas.map((c) => f[c]).join('|')}';
      final ok = await _insertarSiNoEsta(
        'INSERT INTO precios_referencia (id, producto_id, centavos, lugar_tipo, lugar, '
        'ciudad, fecha, link, creado_en) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          Variable.withString(_id('$clave#${_ocurrencia(vistos, clave)}')),
          Variable.withString(productoId),
          Variable.withInt(int.parse(centavos)),
          Variable.withString(f['lugar_tipo']!),
          Variable<String>(o('lugar')),
          Variable<String>(o('ciudad')),
          Variable<int>(fecha),
          Variable<String>(o('link')),
          Variable.withInt(_reloj()),
        ],
        {db.preciosReferencia},
      );
      ok ? inf.referenciasNuevas++ : inf.referenciasYaEstaban++;
    }
  }

  /// Inserta; si el id ya existe (reimportación), devuelve false en vez de fallar.
  Future<bool> _insertarSiNoEsta(
    String sql,
    List<Variable> vars,
    Set<TableInfo> tablas,
  ) async {
    try {
      await db.customInsert(sql, variables: vars, updates: tablas);
      return true;
    } on SqliteException catch (e) {
      if (e.message.contains('ya existe')) return false;
      rethrow;
    }
  }

  /// "AAAA-MM-DD" → mediodía de Bolivia (UTC−4) en ms. NULL si la fecha no existe.
  static int? _fechaMs(String s) {
    final m = _fecha.firstMatch(s);
    if (m == null) return null;
    final y = int.parse(m[1]!), mes = int.parse(m[2]!), d = int.parse(m[3]!);
    if (y < 2000 || y > 2100) return null; // año absurdo: no se adivina
    final dt = DateTime.utc(y, mes, d, 16);
    if (dt.year != y || dt.month != mes || dt.day != d) {
      return null; // ej. 2024-02-30
    }
    return dt.millisecondsSinceEpoch;
  }

  /// Lee un CSV con encabezado. Devuelve (número de fila, valores por columna).
  List<(int, Map<String, String>)> _leer(
    String csv,
    String archivo,
    List<String> columnas,
    InformeImportacion inf, {
    List<String> opcionales = const [],
  }) {
    final List<List<String>> filas;
    try {
      filas = leerCsv(csv);
    } on FormatException catch (e) {
      inf.rechazos.add(Rechazo(archivo, 1, 'archivo dañado: ${e.message}'));
      return [];
    }
    if (filas.isEmpty) return [];
    final cab = filas.first.map((c) => c.trim()).toList();
    final faltan = columnas.where((c) => !cab.contains(c)).toList();
    if (faltan.isNotEmpty) {
      inf.rechazos.add(
        Rechazo(archivo, 1, 'faltan columnas: ${faltan.join(', ')}'),
      );
      return [];
    }
    final salida = <(int, Map<String, String>)>[];
    for (var i = 1; i < filas.length; i++) {
      final f = filas[i];
      if (f.length == 1 && f.first.trim().isEmpty) continue; // línea vacía
      if (f.length != cab.length) {
        inf.rechazos.add(
          Rechazo(
            archivo,
            i + 1,
            'tiene ${f.length} columnas, se esperaban ${cab.length}',
          ),
        );
        continue;
      }
      salida.add((
        i + 1,
        {
          for (final c in columnas) c: f[cab.indexOf(c)].trim(),
          for (final c in opcionales)
            c: cab.contains(c) ? f[cab.indexOf(c)].trim() : '',
        },
      ));
    }
    return salida;
  }
}

/// CSV simple (RFC 4180): comas, comillas dobles, "" como comilla, CRLF o LF, BOM.
List<List<String>> leerCsv(String texto) {
  var s = texto.startsWith('﻿') ? texto.substring(1) : texto;
  s = s.replaceAll('\r\n', '\n');
  final filas = <List<String>>[];
  var fila = <String>[];
  final campo = StringBuffer();
  var entreComillas = false;
  var hayCampo = false; // para no perder una última fila como `""`
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (entreComillas) {
      if (c == '"') {
        if (i + 1 < s.length && s[i + 1] == '"') {
          campo.write('"');
          i++;
        } else {
          entreComillas = false;
        }
      } else {
        campo.write(c);
      }
    } else if (c == '"') {
      entreComillas = true;
      hayCampo = true;
    } else if (c == ',') {
      fila.add(campo.toString());
      campo.clear();
    } else if (c == '\n') {
      fila.add(campo.toString());
      campo.clear();
      filas.add(fila);
      fila = <String>[];
      hayCampo = false;
    } else {
      campo.write(c);
    }
  }
  if (entreComillas) {
    throw const FormatException('una comilla quedó sin cerrar');
  }
  if (campo.isNotEmpty || fila.isNotEmpty || hayCampo) {
    fila.add(campo.toString());
    filas.add(fila);
  }
  return filas;
}
