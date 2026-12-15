import 'package:drift/drift.dart';

import 'libro.dart';

/// Un problema en una fila del CSV (fila 1 = encabezado, la primera de datos es la 2).
class ErrorImportacion {
  ErrorImportacion(this.archivo, this.fila, this.motivo);
  final String archivo;
  final int fila;
  final String motivo;
  @override
  String toString() => '$archivo, fila $fila: $motivo';
}

/// Qué pasó con un archivo: cuántas filas entraron, cuántas ya estaban y cuáles fallaron.
class ResumenArchivo {
  int entraron = 0;
  int repetidos = 0;
  final List<ErrorImportacion> errores = [];
  @override
  String toString() =>
      'entraron $entraron, repetidos $repetidos, con error ${errores.length}';
}

class ResumenImportacion {
  final productos = ResumenArchivo();
  final precios = ResumenArchivo();
  final compras = ResumenArchivo();

  /// Compras que entraron con fecha NULL y marcadas para revisar a mano (regla 8).
  int comprasConFechaDudosa = 0;

  List<ErrorImportacion> get errores => [
    ...productos.errores,
    ...precios.errores,
    ...compras.errores,
  ];
}

/// Importa los CSV de `datos/limpios/` (formato de mensajes/009) con usuario `importacion`.
///
/// Recibe el TEXTO de cada CSV (no archivos) para poder probarlo. Una fila mala no frena
/// las demás. Importar dos veces el mismo texto no duplica nada (D-27).
class Importador {
  Importador(this.libro);
  final Libro libro;

  static const _estados = {
    'activo': EstadoProducto.activo,
    'inactivo': EstadoProducto.inactivo,
    'pendiente_verificar': EstadoProducto.pendienteVerificar,
    'descontinuado': EstadoProducto.descontinuado,
  };

  Future<ResumenImportacion> importar({
    String? productosCsv,
    String? preciosCsv,
    String? comprasCsv,
  }) async {
    final r = ResumenImportacion();
    // Código de origen suelto ("P-0001") -> id del producto. Incluye lo importado antes.
    final porCodigo = await _codigosExistentes();
    if (productosCsv != null) await _productos(productosCsv, r, porCodigo);
    if (preciosCsv != null) await _precios(preciosCsv, r, porCodigo);
    if (comprasCsv != null) await _compras(comprasCsv, r, porCodigo);
    return r;
  }

  Future<Map<String, String>> _codigosExistentes() async {
    final filas = await libro.db
        .customSelect(
          'SELECT id, codigo_origen FROM productos WHERE codigo_origen IS NOT NULL',
        )
        .get();
    final m = <String, String>{};
    for (final f in filas) {
      for (final c in _partes(f.read<String>('codigo_origen'))) {
        m[c] = f.read<String>('id');
      }
    }
    return m;
  }

  static Iterable<String> _partes(String codigo) =>
      codigo.split('|').map((c) => c.trim()).where((c) => c.isNotEmpty);

  Future<void> _productos(
    String csv,
    ResumenImportacion r,
    Map<String, String> porCodigo,
  ) async {
    const archivo = 'productos.csv';
    final res = r.productos;
    await for (final f in _filas(csv, archivo, [
      'codigo_origen',
      'nombre',
    ], res)) {
      try {
        final codigo = f.dato('codigo_origen');
        final partes = _partes(codigo).toList();
        if (partes.any(porCodigo.containsKey)) {
          res.repetidos++;
          continue;
        }
        final nombre = f.dato('nombre');
        if (nombre.isEmpty) throw ReglaRota('falta el nombre');
        final estadoTxt = f.dato('estado');
        final estado = estadoTxt.isEmpty
            ? EstadoProducto.pendienteVerificar
            : _estados[estadoTxt];
        if (estado == null) throw ReglaRota('estado desconocido "$estadoTxt"');
        final unidad = f.dato('unidad');
        final id = await libro.crearProducto(
          nombre,
          unidad: unidad.isEmpty ? 'unidad' : unidad,
          codigoOrigen: codigo.isEmpty ? null : codigo,
          estado: estado,
        );
        for (final c in partes) {
          porCodigo[c] = id;
        }
        res.entraron++;
      } catch (e) {
        res.errores.add(ErrorImportacion(archivo, f.numero, _motivo(e)));
      }
    }
  }

  Future<void> _precios(
    String csv,
    ResumenImportacion r,
    Map<String, String> porCodigo,
  ) async {
    const archivo = 'precios_iniciales.csv';
    final res = r.precios;
    await for (final f in _filas(csv, archivo, [
      'codigo_origen',
      'tipo',
      'centavos',
    ], res)) {
      try {
        final productoId = _producto(f.dato('codigo_origen'), porCodigo);
        if (productoId == null) throw ReglaRota('falta el código de origen');
        final tipo = f.dato('tipo');
        if (tipo != 'venta' && tipo != 'compra') {
          throw ReglaRota('tipo debe ser venta o compra, vino "$tipo"');
        }
        final centavos = _entero(f.dato('centavos'), 'centavos');
        final confianza = f.dato('confianza');
        if (confianza.isNotEmpty &&
            !const {'alta', 'media', 'baja'}.contains(confianza)) {
          throw ReglaRota('confianza desconocida "$confianza"');
        }
        // Ya tiene un precio inicial de este tipo: es una repetición, no se agrega otro.
        final ya = await libro.db
            .customSelect(
              "SELECT 1 FROM precios WHERE producto_id = ? AND tipo = ? AND usuario = 'importacion'",
              variables: [
                Variable.withString(productoId),
                Variable.withString(tipo),
              ],
            )
            .get();
        if (ya.isNotEmpty) {
          res.repetidos++;
          continue;
        }
        final fuente = f.dato('fuente');
        await libro.nuevoPrecio(
          productoId,
          esVenta: tipo == 'venta',
          centavos: centavos,
          usuario: Usuario.importacion,
          fuente: fuente.isEmpty ? null : fuente,
          confianza: confianza.isEmpty ? null : confianza,
        );
        res.entraron++;
      } catch (e) {
        res.errores.add(ErrorImportacion(archivo, f.numero, _motivo(e)));
      }
    }
  }

  Future<void> _compras(
    String csv,
    ResumenImportacion r,
    Map<String, String> porCodigo,
  ) async {
    const archivo = 'compras.csv';
    final res = r.compras;
    await for (final f in _filas(csv, archivo, [
      'fecha',
      'revisar_fecha',
      'monto_centavos',
    ], res)) {
      try {
        final monto = _entero(f.dato('monto_centavos'), 'monto_centavos');
        if (monto <= 0) throw ReglaRota('el monto tiene que ser mayor que 0');
        final cantTxt = f.dato('cantidad');
        int? cantidad;
        if (cantTxt.isNotEmpty) {
          cantidad = _entero(cantTxt, 'cantidad');
          if (cantidad <= 0) throw ReglaRota('la cantidad tiene que ser > 0');
        }
        final codigo = f.dato('codigo_origen');
        final productoId = _producto(codigo, porCodigo);
        final revisar = f.dato('revisar_fecha');
        if (revisar != '0' && revisar != '1') {
          throw ReglaRota('revisar_fecha debe ser 0 o 1, vino "$revisar"');
        }
        final fechaTxt = f.dato('fecha');
        // Dudosa o vacía: no se adivina (regla 8). Queda NULL y marcada para revisar.
        final int? fecha = (revisar == '1' || fechaTxt.isEmpty)
            ? null
            : _fecha(fechaTxt);
        final fuente = f.dato('fuente');
        // Las compras no traen id: la marca de la nota identifica la fila para no repetirla.
        final marca =
            'importado: ${fuente.isEmpty ? archivo : fuente} | fila ${f.numero} | '
            '$fechaTxt | $monto | $codigo';
        final ya = await libro.db
            .customSelect(
              'SELECT 1 FROM movimientos WHERE tipo = ? AND nota = ?',
              variables: [
                Variable.withString('compra'),
                Variable.withString(marca),
              ],
            )
            .get();
        if (ya.isNotEmpty) {
          res.repetidos++;
          continue;
        }
        await libro.importacion.registrarCompra(
          monto,
          fecha: fecha,
          productoId: productoId,
          cantidad: cantidad,
          nota: marca,
        );
        if (fecha == null) r.comprasConFechaDudosa++;
        res.entraron++;
      } catch (e) {
        res.errores.add(ErrorImportacion(archivo, f.numero, _motivo(e)));
      }
    }
  }

  String? _producto(String codigo, Map<String, String> porCodigo) {
    if (codigo.isEmpty) return null;
    for (final c in _partes(codigo)) {
      final id = porCodigo[c];
      if (id != null) return id;
    }
    throw ReglaRota('no hay un producto con el código "$codigo"');
  }

  /// Entero en centavos o cantidad: nada de decimales (regla 5). "4.35" es un error.
  int _entero(String t, String campo) {
    if (!RegExp(r'^[0-9]{1,12}$').hasMatch(t)) {
      throw ReglaRota(
        t.contains(RegExp('[.,]'))
            ? '$campo con decimales ("$t"): tiene que ser un entero'
            : '$campo no es un entero válido ("$t")',
      );
    }
    return int.parse(t);
  }

  int _fecha(String t) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(t);
    if (m == null) throw ReglaRota('fecha "$t" no es AAAA-MM-DD');
    final y = int.parse(m[1]!), mes = int.parse(m[2]!), d = int.parse(m[3]!);
    final dt = DateTime.utc(y, mes, d);
    if (dt.year != y || dt.month != mes || dt.day != d) {
      throw ReglaRota('fecha "$t" no existe');
    }
    return dt.millisecondsSinceEpoch;
  }

  String _motivo(Object e) =>
      e is ReglaRota ? e.mensaje : 'la base la rechazó: $e';

  Stream<_Fila> _filas(
    String csv,
    String archivo,
    List<String> obligatorias,
    ResumenArchivo res,
  ) async* {
    final tabla = _leerCsv(csv);
    if (tabla.isEmpty) return;
    final cab = tabla.first.map((c) => c.trim().toLowerCase()).toList();
    final faltan = obligatorias.where((c) => !cab.contains(c)).toList();
    if (faltan.isNotEmpty) {
      res.errores.add(
        ErrorImportacion(archivo, 1, 'faltan columnas: ${faltan.join(', ')}'),
      );
      return;
    }
    for (var i = 1; i < tabla.length; i++) {
      final celdas = tabla[i];
      if (celdas.every((c) => c.trim().isEmpty)) continue;
      if (celdas.length != cab.length) {
        res.errores.add(
          ErrorImportacion(
            archivo,
            i + 1,
            'tiene ${celdas.length} columnas y el encabezado ${cab.length}',
          ),
        );
        continue;
      }
      yield _Fila(i + 1, {
        for (var j = 0; j < cab.length; j++) cab[j]: celdas[j],
      });
    }
  }

  /// CSV simple (RFC 4180): comillas, comas y saltos de línea dentro de comillas, BOM.
  List<List<String>> _leerCsv(String texto) {
    if (texto.startsWith('﻿')) texto = texto.substring(1);
    final filas = <List<String>>[];
    var fila = <String>[];
    final celda = StringBuffer();
    var entreComillas = false;
    var hayAlgo = false;
    for (var i = 0; i < texto.length; i++) {
      final c = texto[i];
      if (entreComillas) {
        if (c == '"') {
          if (i + 1 < texto.length && texto[i + 1] == '"') {
            celda.write('"');
            i++;
          } else {
            entreComillas = false;
          }
        } else {
          celda.write(c);
        }
      } else if (c == '"') {
        entreComillas = true;
        hayAlgo = true;
      } else if (c == ',') {
        fila.add(celda.toString());
        celda.clear();
        hayAlgo = true;
      } else if (c == '\n' || c == '\r') {
        if (c == '\r' && i + 1 < texto.length && texto[i + 1] == '\n') i++;
        if (hayAlgo || celda.isNotEmpty) {
          fila.add(celda.toString());
          filas.add(fila);
        }
        fila = <String>[];
        celda.clear();
        hayAlgo = false;
      } else {
        celda.write(c);
      }
    }
    if (hayAlgo || celda.isNotEmpty) {
      fila.add(celda.toString());
      filas.add(fila);
    }
    return filas;
  }
}

class _Fila {
  _Fila(this.numero, this._datos);
  final int numero;
  final Map<String, String> _datos;
  String dato(String columna) => (_datos[columna] ?? '').trim();
}
