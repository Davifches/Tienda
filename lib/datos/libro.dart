import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../dinero/dinero.dart';
import 'base_datos.dart';

/// Quién anota. 'familiar' no existe acá a propósito: el familiar solo lee (regla de roles).
enum Usuario { abuela, importacion }

/// Estados de producto (regla 7).
enum EstadoProducto { activo, inactivo, pendienteVerificar, descontinuado }

extension EstadoSql on EstadoProducto {
  String get sql => switch (this) {
    EstadoProducto.activo => 'activo',
    EstadoProducto.inactivo => 'inactivo',
    EstadoProducto.pendienteVerificar => 'pendiente_verificar',
    EstadoProducto.descontinuado => 'descontinuado',
  };

  static EstadoProducto desdeSql(String s) => EstadoProducto.values.firstWhere(
    (e) => e.sql == s,
    orElse: () =>
        throw ArgumentError.value(s, 'estado', 'no es un estado válido'),
  );
}

/// Un producto tal como lo ve la pantalla. [stock] NULL = desconocido (regla 4).
class ProductoVista {
  ProductoVista({
    required this.id,
    required this.nombre,
    required this.unidad,
    required this.estado,
    required this.favorito,
    this.codigoOrigen,
    this.fotoRuta,
    this.precioVenta,
  });
  final String id;
  final String nombre;
  final String unidad;
  final EstadoProducto estado;
  final bool favorito;
  final String? codigoOrigen;
  final String? fotoRuta;
  final int? precioVenta; // NULL = sin precio todavía
}

/// Minúsculas y sin tildes, para buscar «limón» con «LIMON».
String normalizar(String s) {
  const de = 'áàäâéèëêíìïîóòöôúùüûñ';
  const a = 'aaaaeeeeiiiioooouuuun';
  final b = StringBuffer();
  for (final c in s.trim().toLowerCase().split('')) {
    final i = de.indexOf(c);
    b.write(i >= 0 ? a[i] : c);
  }
  return b.toString();
}

/// Un movimiento como lo muestra la pantalla «Caja de hoy».
class MovimientoVista {
  MovimientoVista({
    required this.id,
    required this.tipo,
    required this.fecha,
    required this.montoCentavos,
    required this.anulado,
    this.producto,
    this.cuenta,
    this.cantidad,
    this.nota,
  });
  final String id;
  final String tipo; // venta, fiado, consumo_propio, cobro, compra, gasto
  final int? fecha;
  final int montoCentavos;
  final bool anulado;
  final String? producto;
  final String? cuenta;
  final int? cantidad;
  final String? nota;
}

/// Resumen de un período (todo calculado, nada guardado: regla 6).
class Resumen {
  Resumen({
    required this.ventas,
    required this.fiado,
    required this.consumoPropio,
    required this.cobros,
    required this.compras,
    required this.gastos,
  });
  final int ventas, fiado, consumoPropio, cobros, compras, gastos;

  /// Efectivo que entró menos el que salió.
  int get caja => ventas + cobros - compras - gastos;
}

class CuentaVista {
  CuentaVista(this.id, this.nombre, this.propia);
  final String id;
  final String nombre;
  final bool propia;
}

/// Una cuenta con lo que debe hoy (calculado de los movimientos, nunca guardado).
class SaldoCuenta {
  SaldoCuenta(this.cuenta, this.saldoCentavos);
  final CuentaVista cuenta;
  final int saldoCentavos;
}

/// Tipos de venta de un producto: contado, fiado a un cliente o consumo de la abuela.
enum TipoSalida { venta, fiado, consumoPropio }

/// Error de una regla de negocio que se avisa a la persona (no un error de programa).
class ReglaRota implements Exception {
  ReglaRota(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// El libro de cuentas: la única puerta para escribir en la base.
///
/// Todo es "agregar": no hay métodos para modificar ni borrar movimientos o precios.
class Libro {
  Libro(this.db, {int Function()? reloj, Uuid? uuid})
    : _reloj = reloj ?? (() => DateTime.now().millisecondsSinceEpoch),
      _uuid = uuid ?? const Uuid();

  final BaseDatos db;
  final int Function() _reloj;
  final Uuid _uuid;

  String _nuevoId() => _uuid.v4();

  Future<String> crearProducto(
    String nombre, {
    String unidad = 'unidad',
    String? codigoOrigen,
    EstadoProducto estado = EstadoProducto.pendienteVerificar,
  }) async {
    final id = _nuevoId();
    await db.customInsert(
      'INSERT INTO productos (id, codigo_origen, nombre, unidad, estado, creado_en) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable<String>(codigoOrigen),
        Variable.withString(nombre.trim()),
        Variable.withString(unidad),
        Variable.withString(estado.sql),
        Variable.withInt(_reloj()),
      ],
      updates: {db.productos},
    );
    return id;
  }

  Future<String> crearCuenta(String nombre, {bool propia = false}) async {
    final id = _nuevoId();
    await db.customInsert(
      'INSERT INTO cuentas (id, nombre, tipo, creado_en) VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(nombre.trim()),
        Variable.withString(propia ? 'propia' : 'cliente'),
        Variable.withInt(_reloj()),
      ],
      updates: {db.cuentas},
    );
    return id;
  }

  /// Agrega un precio nuevo (nunca pisa el anterior). Solo la abuela o una importación.
  Future<String> nuevoPrecio(
    String productoId, {
    required bool esVenta,
    required int centavos,
    Usuario usuario = Usuario.abuela,
    String? fuente,
    String? confianza,
    int? vigenteDesde,
  }) async {
    final id = _nuevoId();
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO precios (id, producto_id, tipo, centavos, vigente_desde, usuario, '
      'fuente, confianza, creado_en) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(productoId),
        Variable.withString(esVenta ? 'venta' : 'compra'),
        Variable.withInt(centavos),
        Variable.withInt(vigenteDesde ?? ahora),
        Variable.withString(usuario.name),
        Variable<String>(fuente),
        Variable<String>(confianza),
        Variable.withInt(ahora),
      ],
      updates: {db.precios},
    );
    return id;
  }

  Future<int?> precioActual(String productoId, {required bool esVenta}) => db
      .precioActual(productoId, esVenta ? 'venta' : 'compra', _reloj())
      .getSingleOrNull();

  /// Vende [cantidad] de un producto al precio de venta vigente.
  /// Guarda también el costo vigente (o NULL si no se sabe) para calcular la ganancia.
  Future<String> registrarSalida(
    String productoId,
    int cantidad, {
    TipoSalida tipo = TipoSalida.venta,
    String? cuentaId,
    String? grupoId,
  }) => db.transaction(() async {
    final precio = await precioActual(productoId, esVenta: true);
    if (precio == null) {
      throw ReglaRota(
        'Este producto no tiene precio de venta. Ponele precio primero.',
      );
    }
    if (tipo != TipoSalida.venta && cuentaId == null) {
      throw ReglaRota('Falta elegir de quién es la cuenta.');
    }
    if (cuentaId != null && tipo != TipoSalida.venta) {
      final t = await _tipoCuenta(cuentaId);
      if (tipo == TipoSalida.consumoPropio && t != 'propia') {
        throw ReglaRota('El consumo propio va a la cuenta de la abuela.');
      }
      if (tipo == TipoSalida.fiado && t != 'cliente') {
        throw ReglaRota('El fiado va a la cuenta de un cliente.');
      }
    }
    final costo = await precioActual(productoId, esVenta: false);
    return _insertar(
      tipo: switch (tipo) {
        TipoSalida.venta => 'venta',
        TipoSalida.fiado => 'fiado',
        TipoSalida.consumoPropio => 'consumo_propio',
      },
      monto: montoLinea(precio, cantidad),
      productoId: productoId,
      cuentaId: tipo == TipoSalida.venta ? null : cuentaId,
      cantidad: cantidad,
      precioUnitario: precio,
      costoUnitario: costo,
      grupoId: grupoId,
    );
  });

  /// Un cliente (o la abuela) paga parte o todo lo que debe.
  Future<String> registrarCobro(String cuentaId, int montoCentavos) =>
      _insertar(tipo: 'cobro', monto: montoCentavos, cuentaId: cuentaId);

  /// Compra a proveedor: monto total; producto y cantidad si se saben.
  Future<String> registrarCompra(
    int montoCentavos, {
    String? productoId,
    int? cantidad,
    String? nota,
  }) => _insertar(
    tipo: 'compra',
    monto: montoCentavos,
    productoId: productoId,
    cantidad: cantidad,
    nota: nota,
  );

  Future<String> registrarGasto(int montoCentavos, {String? nota}) =>
      _insertar(tipo: 'gasto', monto: montoCentavos, nota: nota);

  /// Corrige un movimiento sin borrarlo: agrega una anulación con motivo, fecha y usuario.
  Future<String> anular(String movimientoId, String motivo) async {
    if (motivo.trim().isEmpty) throw ReglaRota('Escribí por qué se anula.');
    return db.transaction(() => _anular(movimientoId, motivo));
  }

  Future<String> _anular(String movimientoId, String motivo) async {
    final original = await db
        .customSelect(
          'SELECT monto_centavos FROM movimientos WHERE id = ?',
          variables: [Variable.withString(movimientoId)],
        )
        .getSingleOrNull();
    if (original == null) throw ReglaRota('Ese movimiento no existe.');
    return _insertar(
      tipo: 'anulacion',
      monto: original.read<int>('monto_centavos'),
      anulaId: movimientoId,
      motivo: motivo.trim(),
    );
  }

  Future<int> saldoCuenta(String cuentaId) async {
    await _tipoCuenta(cuentaId);
    return db.saldoCuenta(cuentaId).getSingle();
  }

  /// Tipo de una cuenta ('cliente' o 'propia'); avisa si no existe.
  Future<String> _tipoCuenta(String cuentaId) async {
    final f = await db
        .customSelect(
          'SELECT tipo FROM cuentas WHERE id = ?',
          variables: [Variable.withString(cuentaId)],
        )
        .getSingleOrNull();
    if (f == null) throw ReglaRota('Esa cuenta no existe.');
    return f.read<String>('tipo');
  }

  /// Caja entre [desde] (incluido) y [hasta] (excluido), en milisegundos.
  Future<int> cajaEntre(int desde, int hasta) =>
      db.cajaEntre(desde, hasta).getSingle();

  /// Cuántos movimientos tienen fecha dudosa y no entran en la caja hasta revisarlos.
  Future<int> porRevisarFecha() => db.porRevisarFecha().getSingle();

  // ===== Catálogo (etapa 2: F02, F04, F05, F06) =====

  /// Busca productos por nombre (sin importar mayúsculas). Favoritos primero, después por nombre.
  /// Por defecto no muestra los descontinuados.
  Future<List<ProductoVista>> buscarProductos(
    String texto, {
    Set<EstadoProducto>? estados,
  }) async {
    final permitidos =
        (estados ??
                {
                  EstadoProducto.activo,
                  EstadoProducto.pendienteVerificar,
                  EstadoProducto.inactivo,
                })
            .map((e) => e.sql)
            .toList();
    final marcas = List.filled(permitidos.length, '?').join(', ');
    final buscado = normalizar(texto.replaceAll('%', '').replaceAll('_', ''));
    final filas = await db
        .customSelect(
          'SELECT p.id, p.nombre, p.unidad, p.estado, p.favorito, p.codigo_origen, p.foto_ruta, '
          '(SELECT pr.centavos FROM precios pr WHERE pr.producto_id = p.id AND pr.tipo = \'venta\' '
          ' AND pr.vigente_desde <= ? ORDER BY pr.vigente_desde DESC, pr.creado_en DESC LIMIT 1) AS precio '
          'FROM productos p WHERE p.estado IN ($marcas) '
          'ORDER BY p.favorito DESC, lower(p.nombre)',
          variables: [
            Variable.withInt(_reloj()),
            ...permitidos.map(Variable.withString),
          ],
          readsFrom: {db.productos, db.precios},
        )
        .get();
    // El filtro por texto va en Dart: lower() de SQLite no entiende tildes ni la ñ.
    // (Unos cientos de productos: no hace falta índice.)
    return filas
        .where((r) => normalizar(r.read<String>('nombre')).contains(buscado))
        .map(
          (r) => ProductoVista(
            id: r.read<String>('id'),
            nombre: r.read<String>('nombre'),
            unidad: r.read<String>('unidad'),
            estado: EstadoSql.desdeSql(r.read<String>('estado')),
            favorito: r.read<int>('favorito') == 1,
            codigoOrigen: r.read<String?>('codigo_origen'),
            fotoRuta: r.read<String?>('foto_ruta'),
            precioVenta: r.read<int?>('precio'),
          ),
        )
        .toList();
  }

  Future<void> cambiarEstado(String productoId, EstadoProducto estado) =>
      _actualizarProducto(
        productoId,
        'estado',
        Variable.withString(estado.sql),
      );

  Future<void> renombrar(String productoId, String nombre) async {
    if (nombre.trim().isEmpty) {
      throw ReglaRota('El nombre no puede quedar vacío.');
    }
    await _actualizarProducto(
      productoId,
      'nombre',
      Variable.withString(nombre.trim()),
    );
  }

  Future<void> marcarFavorito(String productoId, bool favorito) =>
      _actualizarProducto(
        productoId,
        'favorito',
        Variable.withInt(favorito ? 1 : 0),
      );

  Future<void> ponerFoto(String productoId, String? rutaFoto) =>
      _actualizarProducto(productoId, 'foto_ruta', Variable<String>(rutaFoto));

  Future<void> _actualizarProducto(
    String id,
    String columna,
    Variable valor,
  ) async {
    final n = await db.customUpdate(
      'UPDATE productos SET $columna = ? WHERE id = ?',
      variables: [valor, Variable.withString(id)],
      updates: {db.productos},
      updateKind: UpdateKind.update,
    );
    if (n == 0) throw ReglaRota('Ese producto no existe.');
  }

  /// Historial de precios, del más nuevo al más viejo (nunca se pisa: regla 2).
  Future<List<int>> historialPrecios(
    String productoId, {
    required bool esVenta,
  }) async {
    final filas = await db
        .historialPrecios(productoId, esVenta ? 'venta' : 'compra')
        .get();
    return filas.map((f) => f.centavos).toList();
  }

  /// La abuela contó cuántos hay. A partir de acá el stock se conoce.
  Future<String> registrarConteo(
    String productoId,
    int cantidad, {
    String? nota,
  }) async {
    if (cantidad < 0) {
      throw ReglaRota('La cantidad contada no puede ser negativa.');
    }
    final id = _nuevoId();
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO conteos (id, producto_id, cantidad, fecha, usuario, nota, creado_en) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(productoId),
        Variable.withInt(cantidad),
        Variable.withInt(ahora),
        Variable.withString(Usuario.abuela.name),
        Variable<String>(nota),
        Variable.withInt(ahora),
      ],
      updates: {db.conteos},
    );
    return id;
  }

  /// Stock calculado. NULL = desconocido / pendiente de conteo (regla 4). Nunca 0 inventado.
  Future<int?> stock(String productoId) =>
      db.stockProducto(productoId).getSingle();

  // ===== Lecturas para las pantallas (etapa 3) =====

  /// Resumen entre [desde] (incluido) y [hasta] (excluido), sin anulados.
  Future<Resumen> resumenEntre(int desde, int hasta) async {
    final filas = await db
        .customSelect(
          'SELECT tipo, coalesce(sum(monto_centavos), 0) AS total FROM movimientos_vigentes '
          'WHERE fecha >= ? AND fecha < ? GROUP BY tipo',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos},
        )
        .get();
    final t = {
      for (final f in filas) f.read<String>('tipo'): f.read<int>('total'),
    };
    return Resumen(
      ventas: t['venta'] ?? 0,
      fiado: t['fiado'] ?? 0,
      consumoPropio: t['consumo_propio'] ?? 0,
      cobros: t['cobro'] ?? 0,
      compras: t['compra'] ?? 0,
      gastos: t['gasto'] ?? 0,
    );
  }

  /// Movimientos del período (sin las filas de anulación), del más nuevo al más viejo.
  /// [Movimiento.anulado] dice si ya se anuló.
  Future<List<MovimientoVista>> movimientosEntre(int desde, int hasta) async {
    final filas = await db
        .customSelect(
          'SELECT m.id, m.tipo, m.fecha, m.monto_centavos, m.cantidad, m.nota, '
          'p.nombre AS producto, c.nombre AS cuenta, '
          'EXISTS (SELECT 1 FROM movimientos a WHERE a.anula_id = m.id) AS anulado '
          'FROM movimientos m LEFT JOIN productos p ON p.id = m.producto_id '
          'LEFT JOIN cuentas c ON c.id = m.cuenta_id '
          "WHERE m.tipo <> 'anulacion' AND m.fecha >= ? AND m.fecha < ? "
          'ORDER BY m.fecha DESC, m.creado_en DESC, m.rowid DESC',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos, db.productos, db.cuentas},
        )
        .get();
    return filas
        .map(
          (r) => MovimientoVista(
            id: r.read<String>('id'),
            tipo: r.read<String>('tipo'),
            fecha: r.read<int?>('fecha'),
            montoCentavos: r.read<int>('monto_centavos'),
            anulado: r.read<int>('anulado') == 1,
            producto: r.read<String?>('producto'),
            cuenta: r.read<String?>('cuenta'),
            cantidad: r.read<int?>('cantidad'),
            nota: r.read<String?>('nota'),
          ),
        )
        .toList();
  }

  /// Cuentas de clientes (sin la propia), por nombre.
  Future<List<CuentaVista>> cuentasClientes() async {
    final filas = await db
        .customSelect(
          "SELECT id, nombre FROM cuentas WHERE tipo = 'cliente' ORDER BY lower(nombre)",
          readsFrom: {db.cuentas},
        )
        .get();
    return filas
        .map(
          (r) => CuentaVista(
            r.read<String>('id'),
            r.read<String>('nombre'),
            false,
          ),
        )
        .toList();
  }

  /// Clientes con su saldo, del que más debe al que menos (empate: por nombre).
  Future<List<SaldoCuenta>> saldosClientes() async {
    final clientes = await cuentasClientes();
    final lista = <SaldoCuenta>[
      for (final c in clientes) SaldoCuenta(c, await saldoCuenta(c.id)),
    ];
    // sort de Dart no es estable: el desempate por nombre ya viene en `clientes`,
    // así que se compara también la posición original.
    final orden = {for (var i = 0; i < clientes.length; i++) clientes[i].id: i};
    lista.sort((a, b) {
      final c = b.saldoCentavos.compareTo(a.saldoCentavos);
      return c != 0 ? c : orden[a.cuenta.id]!.compareTo(orden[b.cuenta.id]!);
    });
    return lista;
  }

  /// Movimientos de una cuenta (sin las filas de anulación), del más nuevo al más viejo.
  Future<List<MovimientoVista>> movimientosDeCuenta(String cuentaId) async {
    final filas = await db
        .customSelect(
          'SELECT m.id, m.tipo, m.fecha, m.monto_centavos, m.cantidad, m.nota, '
          'p.nombre AS producto, c.nombre AS cuenta, '
          'EXISTS (SELECT 1 FROM movimientos a WHERE a.anula_id = m.id) AS anulado '
          'FROM movimientos m LEFT JOIN productos p ON p.id = m.producto_id '
          'LEFT JOIN cuentas c ON c.id = m.cuenta_id '
          "WHERE m.tipo <> 'anulacion' AND m.cuenta_id = ? "
          'ORDER BY m.fecha DESC, m.creado_en DESC, m.rowid DESC',
          variables: [Variable.withString(cuentaId)],
          readsFrom: {db.movimientos, db.productos, db.cuentas},
        )
        .get();
    return filas
        .map(
          (r) => MovimientoVista(
            id: r.read<String>('id'),
            tipo: r.read<String>('tipo'),
            fecha: r.read<int?>('fecha'),
            montoCentavos: r.read<int>('monto_centavos'),
            anulado: r.read<int>('anulado') == 1,
            producto: r.read<String?>('producto'),
            cuenta: r.read<String?>('cuenta'),
            cantidad: r.read<int?>('cantidad'),
            nota: r.read<String?>('nota'),
          ),
        )
        .toList();
  }

  /// Lo que la abuela sacó para la casa, o NULL si todavía no sacó nada (no crea la cuenta).
  Future<SaldoCuenta?> saldoPropio() async {
    final r = await db
        .customSelect(
          "SELECT id, nombre FROM cuentas WHERE tipo = 'propia'",
          readsFrom: {db.cuentas},
        )
        .getSingleOrNull();
    if (r == null) return null;
    final id = r.read<String>('id');
    return SaldoCuenta(
      CuentaVista(id, r.read<String>('nombre'), true),
      await saldoCuenta(id),
    );
  }

  /// La cuenta de consumo propio de la abuela; la crea la primera vez.
  Future<String> cuentaPropia() => db.transaction(() async {
    final r = await db
        .customSelect("SELECT id FROM cuentas WHERE tipo = 'propia'")
        .getSingleOrNull();
    if (r != null) return r.read<String>('id');
    return crearCuenta('Para mí', propia: true);
  });

  /// Vende varios productos juntos (un «ticket»): todos con el mismo grupo, todo o nada.
  Future<String> registrarVentaVarios(
    Map<String, int> cantidades, {
    TipoSalida tipo = TipoSalida.venta,
    String? cuentaId,
  }) async {
    if (cantidades.isEmpty) throw ReglaRota('No hay nada para cobrar.');
    final grupo = _nuevoId();
    return await db.transaction(() async {
      for (final e in cantidades.entries) {
        await registrarSalida(
          e.key,
          e.value,
          tipo: tipo,
          cuentaId: cuentaId,
          grupoId: grupo,
        );
      }
      return grupo;
    });
  }

  Future<String> _insertar({
    required String tipo,
    required int monto,
    String? productoId,
    String? cuentaId,
    int? cantidad,
    int? precioUnitario,
    int? costoUnitario,
    String? grupoId,
    String? anulaId,
    String? motivo,
    String? nota,
  }) async {
    if (monto < 0) throw ReglaRota('El monto no puede ser negativo.');
    final id = _nuevoId();
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO movimientos (id, tipo, fecha, usuario, grupo_id, producto_id, cuenta_id, '
      'cantidad, precio_unitario_centavos, costo_unitario_centavos, monto_centavos, '
      'anula_id, motivo, nota, creado_en) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(tipo),
        Variable.withInt(ahora),
        Variable.withString(Usuario.abuela.name),
        Variable<String>(grupoId),
        Variable<String>(productoId),
        Variable<String>(cuentaId),
        Variable<int>(cantidad),
        Variable<int>(precioUnitario),
        Variable<int>(costoUnitario),
        Variable.withInt(monto),
        Variable<String>(anulaId),
        Variable<String>(motivo),
        Variable<String>(nota),
        Variable.withInt(ahora),
      ],
      updates: {db.movimientos},
    );
    return id;
  }
}
