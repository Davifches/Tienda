import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../dinero/dinero.dart';
import 'base_datos.dart';

/// Quién anota. 'familiar' no existe acá a propósito: el familiar solo lee (regla de roles).
enum Usuario { abuela, importacion }

/// Estados de producto (regla 7).
enum EstadoProducto { activo, inactivo, pendienteVerificar, descontinuado }

extension on EstadoProducto {
  String get sql => switch (this) {
    EstadoProducto.activo => 'activo',
    EstadoProducto.inactivo => 'inactivo',
    EstadoProducto.pendienteVerificar => 'pendiente_verificar',
    EstadoProducto.descontinuado => 'descontinuado',
  };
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

  Future<int> saldoCuenta(String cuentaId) =>
      db.saldoCuenta(cuentaId).getSingle();

  /// Caja entre [desde] (incluido) y [hasta] (excluido), en milisegundos.
  Future<int> cajaEntre(int desde, int hasta) =>
      db.cajaEntre(desde, hasta).getSingle();

  /// Cuántos movimientos tienen fecha dudosa y no entran en la caja hasta revisarlos.
  Future<int> porRevisarFecha() => db.porRevisarFecha().getSingle();

  /// La abuela cuenta cuánto hay de un producto. Es un dato nuevo (nunca pisa otro conteo).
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

  /// Stock estimado: `null` = desconocido (nunca se contó). Nunca devuelve un 0 inventado (regla 4).
  Future<int?> stockEstimado(String productoId) =>
      db.stockEstimado(productoId).getSingleOrNull();

  /// Cambia el estado de un producto (D-22: los productos no se borran).
  Future<void> cambiarEstado(String productoId, EstadoProducto estado) =>
      _actualizarProducto(productoId, 'estado = ?', [
        Variable.withString(estado.sql),
      ]);

  /// Edita nombre, foto o favorito. Lo que no se pasa no se toca.
  /// [quitarFoto] deja la foto en NULL (sin foto).
  Future<void> editarProducto(
    String productoId, {
    String? nombre,
    String? fotoRuta,
    bool quitarFoto = false,
    bool? favorito,
  }) async {
    final sets = <String>[];
    final vars = <Variable>[];
    if (nombre != null) {
      if (nombre.trim().isEmpty) {
        throw ReglaRota('El nombre no puede quedar vacío.');
      }
      sets.add('nombre = ?');
      vars.add(Variable.withString(nombre.trim()));
    }
    if (fotoRuta != null && quitarFoto) {
      throw ArgumentError('No se puede poner y quitar la foto a la vez.');
    }
    if (fotoRuta != null) {
      sets.add('foto_ruta = ?');
      vars.add(Variable.withString(fotoRuta));
    } else if (quitarFoto) {
      sets.add('foto_ruta = NULL');
    }
    if (favorito != null) {
      sets.add('favorito = ?');
      vars.add(Variable.withInt(favorito ? 1 : 0));
    }
    if (sets.isEmpty) return;
    await _actualizarProducto(productoId, sets.join(', '), vars);
  }

  // Único UPDATE de productos: solo columnas que D-22 permite editar.
  Future<void> _actualizarProducto(
    String productoId,
    String sets,
    List<Variable> vars,
  ) async {
    final n = await db.customUpdate(
      'UPDATE productos SET $sets WHERE id = ?',
      variables: [...vars, Variable.withString(productoId)],
      updates: {db.productos},
    );
    if (n == 0) throw ReglaRota('Ese producto no existe.');
  }

  /// Busca por nombre sin importar mayúsculas ni acentos. Favoritos primero, luego por nombre.
  /// Los descontinuados no salen, salvo con [incluirDescontinuados].
  Future<List<Producto>> buscarProductos(
    String texto, {
    bool incluirDescontinuados = false,
  }) async {
    final filas = await db
        .customSelect(
          incluirDescontinuados
              ? 'SELECT * FROM productos'
              : "SELECT * FROM productos WHERE estado <> 'descontinuado'",
          readsFrom: {db.productos},
        )
        .map((r) => db.productos.map(r.data))
        .get();
    final buscado = normalizarTexto(texto);
    final claves = {for (final p in filas) p.id: normalizarTexto(p.nombre)};
    final res = filas.where((p) => claves[p.id]!.contains(buscado)).toList()
      ..sort((a, b) {
        if (a.favorito != b.favorito) return b.favorito - a.favorito;
        final c = claves[a.id]!.compareTo(claves[b.id]!);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    return res;
  }

  /// Puerta de escritura solo para el importador (usuario `importacion`, fechas dudosas).
  /// No existe un equivalente para la abuela: sus métodos siempre usan su usuario y la hora actual.
  EscritorImportacion get importacion => EscritorImportacion._(this);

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
    Usuario usuario = Usuario.abuela,
    int? fecha,
    bool fechaDudosa = false,
  }) async {
    if (monto < 0) throw ReglaRota('El monto no puede ser negativo.');
    final id = _nuevoId();
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO movimientos (id, tipo, fecha, revisar_fecha, usuario, grupo_id, producto_id, cuenta_id, '
      'cantidad, precio_unitario_centavos, costo_unitario_centavos, monto_centavos, '
      'anula_id, motivo, nota, creado_en) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(tipo),
        // Fecha dudosa (solo importación, regla 8): NULL y marcada para revisar a mano.
        fechaDudosa ? Variable<int>(null) : Variable.withInt(fecha ?? ahora),
        Variable.withInt(fechaDudosa ? 1 : 0),
        Variable.withString(usuario.name),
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

/// Minúsculas y sin acentos (también ñ→n), para comparar nombres al buscar.
String normalizarTexto(String t) {
  const de = 'áàäâãéèëêíìïîóòöôõúùüûñç';
  const a = 'aaaaaeeeeiiiiooooouuuunc';
  final b = StringBuffer();
  for (final c in t.trim().toLowerCase().split('')) {
    final i = de.indexOf(c);
    b.write(i >= 0 ? a[i] : c);
  }
  return b.toString();
}

/// Lo único que el importador puede hacer además de lo público: compras con usuario
/// `importacion` y fecha propia (o dudosa). Vive acá para usar `_insertar` sin exponerlo.
class EscritorImportacion {
  EscritorImportacion._(this._libro);
  final Libro _libro;

  /// [fecha] en milisegundos; si es `null` la compra queda con fecha NULL y marcada
  /// para revisar (regla 8), y no entra en la caja.
  Future<String> registrarCompra(
    int montoCentavos, {
    int? fecha,
    String? productoId,
    int? cantidad,
    String? nota,
  }) => _libro._insertar(
    tipo: 'compra',
    monto: montoCentavos,
    productoId: productoId,
    cantidad: cantidad,
    nota: nota,
    usuario: Usuario.importacion,
    fecha: fecha,
    fechaDudosa: fecha == null,
  );
}
