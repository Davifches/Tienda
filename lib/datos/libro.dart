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
    this.precioConfirmado = false,
    this.estante,
  });
  final String id;
  final String nombre;
  final String unidad;
  final EstadoProducto estado;
  final bool favorito;
  final String? codigoOrigen;
  final String? fotoRuta;
  final int? precioVenta; // NULL = sin precio todavía

  /// true = el precio vigente lo puso o confirmó la abuela (cartelito amarillo).
  /// false = viene de una importación o falta: «falta confirmar» (cartelito punteado).
  final bool precioConfirmado;
  final String? estante;
}

/// Un precio de referencia: a cuánto lo vende otro lugar. Solo guía (regla 3).
class ReferenciaVista {
  ReferenciaVista({
    required this.centavos,
    required this.lugarTipo,
    this.lugar,
    this.ciudad,
    this.fecha,
    this.link,
  });
  final int centavos;
  final String lugarTipo; // barrio, mercado o supermercado
  final String? lugar, ciudad, link;
  final int? fecha;
}

/// Avance de «Repasar precios»: cuántos precios ya confirmó la abuela.
class AvanceRepaso {
  AvanceRepaso(this.confirmados, this.total);
  final int confirmados, total;
}

/// Código de origen reservado del producto «Varios» (monto suelto). No sale en listas.
const codigoVarios = 'VARIOS';

/// Nota fija de la deuda que la abuela trae del cuaderno. NO es una venta: no entra en
/// «Cómo va», ni en el primer día de historia, ni en el total vendido del historial.
const notaDeudaDeAntes = 'Deuda de antes';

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
    this.grupoId,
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

  /// Venta a la que pertenece (varios renglones juntos). Para anularla entera con `anularGrupo`.
  final String? grupoId;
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
    this.porQr = 0,
  });
  final int ventas, fiado, consumoPropio, cobros, compras, gastos;

  /// Lo cobrado por QR (ventas y cobros). Está dentro de [ventas] y [cobros], pero no es efectivo.
  final int porQr;

  /// Efectivo que entró menos el que salió. Lo cobrado por QR no está en la caja de billetes.
  int get caja => ventas + cobros - porQr - compras - gastos;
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

/// Cómo se pagó una venta o un cobro. Lo ya anotado antes cuenta como billetes.
enum MedioPago { billetes, qr }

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
    int? precioPuesto,
    String? nota,
  }) => db.transaction(() async {
    // [precioPuesto] solo vale para «Varios» (monto suelto): ahí el precio se pone en esa venta.
    if (precioPuesto != null && await _codigoDe(productoId) != codigoVarios) {
      throw ReglaRota('El precio de un producto se cambia desde su ficha.');
    }
    final precio =
        precioPuesto ?? await precioActual(productoId, esVenta: true);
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
    final costo = precioPuesto != null
        ? null
        : await precioActual(productoId, esVenta: false);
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
      nota: nota,
    );
  });

  /// Un cliente (o la abuela) paga parte o todo lo que debe.
  Future<String> registrarCobro(
    String cuentaId,
    int montoCentavos, {
    MedioPago medio = MedioPago.billetes,
  }) => db.transaction(() async {
    final id = await _insertar(
      tipo: 'cobro',
      monto: montoCentavos,
      cuentaId: cuentaId,
    );
    await _marcarMedio(id, medio);
    return id;
  });

  /// Deja anotado cómo se pagó (solo agrega; billetes es lo normal y no necesita fila).
  Future<void> _marcarMedio(String movimientoId, MedioPago medio) async {
    if (medio == MedioPago.billetes) return;
    await db.customInsert(
      'INSERT INTO medios_pago (id, movimiento_id, medio, creado_en) VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(_nuevoId()),
        Variable.withString(movimientoId),
        Variable.withString(medio.name),
        Variable.withInt(_reloj()),
      ],
      updates: {db.mediosPago},
    );
  }

  /// Cómo se pagó un movimiento (billetes si no hay fila).
  Future<MedioPago> medioDe(String movimientoId) async {
    final f = await db
        .customSelect(
          'SELECT medio FROM medios_pago WHERE movimiento_id = ?',
          variables: [Variable.withString(movimientoId)],
          readsFrom: {db.mediosPago},
        )
        .getSingleOrNull();
    return f?.read<String>('medio') == 'qr' ? MedioPago.qr : MedioPago.billetes;
  }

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
    String? estante,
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
          ' AND pr.vigente_desde <= ?1 ORDER BY pr.vigente_desde DESC, pr.creado_en DESC, pr.rowid DESC LIMIT 1) AS precio, '
          '(SELECT pr.usuario FROM precios pr WHERE pr.producto_id = p.id AND pr.tipo = \'venta\' '
          ' AND pr.vigente_desde <= ?1 ORDER BY pr.vigente_desde DESC, pr.creado_en DESC, pr.rowid DESC LIMIT 1) AS precio_usuario, '
          'p.estante '
          'FROM productos p WHERE p.estado IN ($marcas) '
          'AND coalesce(p.codigo_origen, \'\') <> \'$codigoVarios\' '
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
        .where((r) => estante == null || r.read<String?>('estante') == estante)
        .map(_productoVista)
        .toList();
  }

  ProductoVista _productoVista(QueryRow r) => ProductoVista(
    id: r.read<String>('id'),
    nombre: r.read<String>('nombre'),
    unidad: r.read<String>('unidad'),
    estado: EstadoSql.desdeSql(r.read<String>('estado')),
    favorito: r.read<int>('favorito') == 1,
    codigoOrigen: r.read<String?>('codigo_origen'),
    fotoRuta: r.read<String?>('foto_ruta'),
    precioVenta: r.read<int?>('precio'),
    precioConfirmado: r.read<String?>('precio_usuario') == Usuario.abuela.name,
    estante: r.read<String?>('estante'),
  );

  Future<String?> _codigoDe(String productoId) async {
    final f = await db
        .customSelect(
          'SELECT codigo_origen FROM productos WHERE id = ?',
          variables: [Variable.withString(productoId)],
        )
        .getSingleOrNull();
    return f?.read<String?>('codigo_origen');
  }

  // ===== Orden 2: caja exacta y venta completa =====

  /// La abuela contó la plata que hay en la caja. Fila nueva: no se corrige un conteo, se hace otro.
  Future<String> registrarConteoCaja(int centavos, {String? nota}) async {
    if (centavos < 0) throw ReglaRota('La plata contada no puede ser negativa.');
    final id = _nuevoId();
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO conteos_caja (id, centavos, fecha, usuario, nota, creado_en) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withInt(centavos),
        Variable.withInt(ahora),
        Variable.withString(Usuario.abuela.name),
        Variable<String>(nota),
        Variable.withInt(ahora),
      ],
      updates: {db.conteosCaja},
    );
    return id;
  }

  /// Último conteo de caja: (centavos, fecha) o NULL si nunca contó (caja desconocida, no 0).
  Future<({int centavos, int fecha})?> ultimoConteoCaja() async {
    final f = await db
        .customSelect(
          'SELECT centavos, fecha FROM conteos_caja ORDER BY fecha DESC, creado_en DESC, rowid DESC LIMIT 1',
          readsFrom: {db.conteosCaja},
        )
        .getSingleOrNull();
    if (f == null) return null;
    return (centavos: f.read<int>('centavos'), fecha: f.read<int>('fecha'));
  }

  /// Plata que debería haber en la caja: último conteo + lo que entró y salió después.
  /// NULL = nunca se contó. Un movimiento de la misma fecha exacta que el conteo ya está incluido en él.
  Future<int?> cajaEsperada() async {
    final c = await ultimoConteoCaja();
    if (c == null) return null;
    final despues = await cajaEntre(c.fecha + 1, _reloj() + 1);
    return c.centavos + despues;
  }

  /// Anula una venta entera (todos sus productos) por su grupo, con motivo. Todo o nada.
  /// Devuelve los ids de las anulaciones. Lo ya anulado no se anula dos veces.
  Future<List<String>> anularGrupo(String grupoId, String motivo) async {
    if (motivo.trim().isEmpty) throw ReglaRota('Escribí por qué se anula.');
    return db.transaction(() async {
      final filas = await db
          .customSelect(
            'SELECT id FROM movimientos_vigentes WHERE grupo_id = ? ORDER BY creado_en',
            variables: [Variable.withString(grupoId)],
            readsFrom: {db.movimientos},
          )
          .get();
      if (filas.isEmpty) throw ReglaRota('Esa venta no existe o ya está anulada.');
      return [
        for (final f in filas) await _anular(f.read<String>('id'), motivo.trim()),
      ];
    });
  }

  // ===== Beta 2: precio confirmado, repaso, más vendidos, monto suelto =====

  /// La abuela dice «este precio está bien»: se agrega una fila nueva con el mismo
  /// monto y su nombre. No cambia el precio; solo deja constancia (reglas 2 y 3).
  Future<void> confirmarPrecio(String productoId) => db.transaction(() async {
    final actual = await precioActual(productoId, esVenta: true);
    if (actual == null) {
      throw ReglaRota('Este producto no tiene precio para confirmar.');
    }
    await nuevoPrecio(
      productoId,
      esVenta: true,
      centavos: actual,
      fuente: 'confirmado por la abuela',
    );
  });

  /// Productos para «Repasar precios»: los que tienen precio sin confirmar,
  /// primero los de confianza baja y después los más vendidos. «Varios» nunca entra.
  Future<List<ProductoVista>> productosParaRepasar() async {
    final todos = await buscarProductos(
      '',
      estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
    );
    final pendientes = todos.where((p) => !p.precioConfirmado).toList();
    final vendidos = {
      for (final (i, v) in (await masVendidos(limite: 100000)).indexed)
        v.id: i,
    };
    final confianza = await _confianzaBaja();
    int rango(ProductoVista p) => confianza.contains(p.id) ? 0 : 1;
    final orden = {for (final (i, p) in pendientes.indexed) p.id: i};
    pendientes.sort((a, b) {
      final c = rango(a).compareTo(rango(b));
      if (c != 0) return c;
      final va = vendidos[a.id] ?? 1 << 30, vb = vendidos[b.id] ?? 1 << 30;
      final d = va.compareTo(vb);
      return d != 0 ? d : orden[a.id]!.compareTo(orden[b.id]!);
    });
    return pendientes;
  }

  Future<Set<String>> _confianzaBaja() async {
    final f = await db
        .customSelect(
          "SELECT DISTINCT producto_id FROM precios WHERE tipo = 'venta' AND confianza = 'baja'",
          readsFrom: {db.precios},
        )
        .get();
    return {for (final r in f) r.read<String>('producto_id')};
  }

  /// Cuántos precios ya confirmó la abuela, de los productos que se venden o están por verificar.
  Future<AvanceRepaso> avanceRepaso() async {
    final todos = await buscarProductos(
      '',
      estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
    );
    final conPrecio = todos.where((p) => p.precioVenta != null).toList();
    return AvanceRepaso(
      conPrecio.where((p) => p.precioConfirmado).length,
      todos.length,
    );
  }

  /// Los más vendidos (suma de cantidades de ventas, fiados y consumo; sin anulados).
  Future<List<ProductoVista>> masVendidos({int limite = 20}) async {
    final filas = await db
        .customSelect(
          'SELECT m.producto_id AS id, sum(m.cantidad) AS n FROM movimientos_vigentes m '
          "WHERE m.tipo IN ('venta', 'fiado', 'consumo_propio') AND m.producto_id IS NOT NULL "
          'GROUP BY m.producto_id ORDER BY n DESC, m.producto_id',
          readsFrom: {db.movimientos},
        )
        .get();
    final todos = {
      for (final p in await buscarProductos(
        '',
        estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
      ))
        p.id: p,
    };
    return [
      for (final f in filas)
        if (todos[f.read<String>('id')] != null) todos[f.read<String>('id')]!,
    ].take(limite).toList();
  }

  /// Vende (o fía, o consume) un monto suelto sin elegir producto: caramelos, pan,
  /// una deuda vieja del cuaderno. Usa el producto reservado «Varios» con el precio
  /// puesto en esa venta.
  Future<String> registrarMontoSuelto(
    int montoCentavos, {
    TipoSalida tipo = TipoSalida.venta,
    String? cuentaId,
    String? nota,
    String? grupoId,
    MedioPago medio = MedioPago.billetes,
  }) {
    if (montoCentavos <= 0) throw ReglaRota('Poné cuánto es.');
    if (medio == MedioPago.qr && tipo != TipoSalida.venta) {
      throw ReglaRota('El QR es solo para ventas al contado.');
    }
    return db.transaction(() async {
      final varios = await _variosId();
      final id = await registrarSalida(
        varios,
        1,
        tipo: tipo,
        cuentaId: cuentaId,
        grupoId: grupoId,
        precioPuesto: montoCentavos,
        nota: nota,
      );
      await _marcarMedio(id, medio);
      return id;
    });
  }

  Future<String> _variosId() async {
    final f = await db
        .customSelect(
          'SELECT id FROM productos WHERE codigo_origen = ?',
          variables: [Variable.withString(codigoVarios)],
        )
        .getSingleOrNull();
    if (f != null) return f.read<String>('id');
    return crearProducto(
      'Varios',
      codigoOrigen: codigoVarios,
      estado: EstadoProducto.activo,
    );
  }

  /// Suma al saldo de un cliente una deuda del cuaderno viejo: fiado por monto suelto con la nota
  /// «Deuda de antes». Sigue la regla de siempre: nada se borra; si se anota mal, se anula con motivo.
  Future<String> registrarDeudaDeAntes(String cuentaId, int montoCentavos) =>
      registrarMontoSuelto(
        montoCentavos,
        tipo: TipoSalida.fiado,
        cuentaId: cuentaId,
        nota: notaDeudaDeAntes,
      );

  Future<void> ponerEstante(String productoId, String? estante) =>
      _actualizarProducto(productoId, 'estante', Variable<String>(estante));

  /// Precios de referencia de un producto (a cuánto lo venden otros), del más nuevo al más viejo.
  Future<List<ReferenciaVista>> referencias(String productoId) async {
    final f = await db
        .customSelect(
          'SELECT centavos, lugar_tipo, lugar, ciudad, fecha, link FROM precios_referencia '
          'WHERE producto_id = ? ORDER BY fecha DESC, creado_en DESC, rowid DESC',
          variables: [Variable.withString(productoId)],
          readsFrom: {db.preciosReferencia},
        )
        .get();
    return [
      for (final r in f)
        ReferenciaVista(
          centavos: r.read<int>('centavos'),
          lugarTipo: r.read<String>('lugar_tipo'),
          lugar: r.read<String?>('lugar'),
          ciudad: r.read<String?>('ciudad'),
          fecha: r.read<int?>('fecha'),
          link: r.read<String?>('link'),
        ),
    ];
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
    final qr = await db
        .customSelect(
          'SELECT coalesce(sum(v.monto_centavos), 0) AS total FROM movimientos_vigentes v '
          'JOIN medios_pago mp ON mp.movimiento_id = v.id AND mp.medio = \'qr\' '
          'WHERE v.fecha >= ? AND v.fecha < ? AND v.tipo IN (\'venta\', \'cobro\')',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos, db.mediosPago},
        )
        .getSingle();
    return Resumen(
      porQr: qr.read<int>('total'),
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
          'SELECT m.id, m.tipo, m.fecha, m.monto_centavos, m.cantidad, m.nota, m.grupo_id, '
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
            grupoId: r.read<String?>('grupo_id'),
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
          'SELECT m.id, m.tipo, m.fecha, m.monto_centavos, m.cantidad, m.nota, m.grupo_id, '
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
            grupoId: r.read<String?>('grupo_id'),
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
  ///
  /// [montosSueltos] suma montos sin producto (caramelos, pan) a la misma venta.
  /// A la caja entra el total de la venta; el billete con que pagan no se guarda (el vuelto se calcula).
  Future<String> registrarVentaVarios(
    Map<String, int> cantidades, {
    TipoSalida tipo = TipoSalida.venta,
    String? cuentaId,
    List<int> montosSueltos = const [],
    MedioPago medio = MedioPago.billetes,
  }) async {
    if (cantidades.isEmpty && montosSueltos.isEmpty) {
      throw ReglaRota('No hay nada para cobrar.');
    }
    if (medio == MedioPago.qr && tipo != TipoSalida.venta) {
      throw ReglaRota('El QR es solo para ventas al contado.');
    }
    final grupo = _nuevoId();
    return await db.transaction(() async {
      for (final m in montosSueltos) {
        await registrarMontoSuelto(
          m,
          tipo: tipo,
          cuentaId: cuentaId,
          grupoId: grupo,
          medio: medio,
        );
      }
      for (final e in cantidades.entries) {
        final id = await registrarSalida(
          e.key,
          e.value,
          tipo: tipo,
          cuentaId: cuentaId,
          grupoId: grupo,
        );
        await _marcarMedio(id, medio);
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
