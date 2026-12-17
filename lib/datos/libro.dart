import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../dinero/cajon.dart';
import '../dinero/dinero.dart';
import 'base_datos.dart';

part 'cajon_libro.dart';
part 'pedidos_libro.dart';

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

/// Deudas viejas pasadas del cuaderno de papel (beta 2.4). Se reconocen por este comienzo de la nota:
/// suman a lo que debe la persona, pero no son una venta de hoy ni bajan el stock.
const notaDelCuaderno = 'Del cuaderno';

/// Billetes y monedas que existen, de mayor a menor, en centavos de boliviano.
const denominacionesCentavos = [20000, 10000, 5000, 2000, 1000, 500, 200, 100, 50, 20, 10];

/// Cuándo se contó la caja: al abrir, al cerrar, u otro momento.
enum MomentoCaja { abrir, cerrar, otro }

/// Un conteo de caja tal como lo ve la pantalla.
class ConteoCajaVista {
  ConteoCajaVista({
    required this.id,
    required this.centavos,
    required this.fecha,
    this.momento,
    this.billetes = const {},
    this.deberiaHaber,
  });
  final String id;
  final int centavos;
  final int fecha;

  /// NULL = conteo viejo (de antes de la beta 2.4) o sin momento.
  final MomentoCaja? momento;

  /// Denominación (centavos) → cuántos. Vacío si no se contó por billetes.
  final Map<int, int> billetes;

  /// Lo que la app esperaba justo ANTES de este conteo (conteo previo + movimientos entre medio).
  /// Se calcula, nunca se guarda. NULL si no había conteo previo.
  final int? deberiaHaber;

  /// Contado − esperado. Positivo = sobra, negativo = falta. NULL si no había con qué comparar.
  int? get diferencia => deberiaHaber == null ? null : centavos - deberiaHaber!;
}

/// Cómo está la caja en un día. Casos:
/// - Se olvidó de abrir: [apertura] NULL y [cierre] NULL → [tocaAbrir]. Si cierra igual, queda
///   [apertura] NULL y [cierre] con valor (cerró sin abrir): el día cuenta como ya cerrado.
/// - Abrió dos veces: [apertura] es la ÚLTIMA del día (la que vale).
/// - Cerró y volvió a abrir: el cierre anterior a la última apertura no vale → [cierre] NULL otra vez.
/// - Un conteo sin momento (viejo) o «otro» no cuenta como apertura ni cierre; solo mueve [anterior] si fue de un día anterior.
class EstadoCaja {
  EstadoCaja({this.apertura, this.cierre, this.anterior, this.afueraDesde});
  final ConteoCajaVista? apertura;
  final ConteoCajaVista? cierre;

  /// Último conteo (de cualquier momento) anterior a este día.
  final ConteoCajaVista? anterior;

  /// Abrió y salió un rato: desde cuándo. NULL = está atendiendo, o no abrió, o ya cerró.
  final int? afueraDesde;

  /// Falta abrir: todavía no hay apertura ni cierre hoy.
  bool get tocaAbrir => apertura == null && cierre == null;

  /// Falta cerrar: abrió y no cerró.
  bool get tocaCerrar => apertura != null && cierre == null;

  /// El día ya tiene cierre.
  bool get cerrada => cierre != null;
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
    this.grupoId,
    this.fechaDudosa = false,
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

  /// La abuela no se acordaba de la fecha: queda marcada para revisar (regla 8).
  final bool fechaDudosa;
}

/// Un fiado (o un renglón de uno) que todavía no se pagó del todo.
class FiadoPendiente {
  FiadoPendiente({
    required this.id,
    required this.grupoId,
    required this.fecha,
    required this.fechaDudosa,
    required this.producto,
    required this.cantidad,
    required this.nota,
    required this.montoCentavos,
    required this.pendienteCentavos,
  });
  final String id;

  /// Renglones de una misma venta comparten grupo.
  final String? grupoId;
  final int? fecha;
  final bool fechaDudosa;
  final String? producto;
  final int? cantidad;
  final String? nota;

  /// Lo que se fió en este renglón.
  final int montoCentavos;

  /// Lo que todavía falta pagar de este renglón.
  final int pendienteCentavos;
}

/// Un pago que ya se aplicó a un fiado (o a varios) que se quiere anular.
class PagoDeFiado {
  PagoDeFiado({
    required this.cobroId,
    required this.aplicadoCentavos,
    required this.cobroCentavos,
    required this.cubreOtros,
  });
  final String cobroId;

  /// Lo que este pago puso en el fiado que se quiere anular.
  final int aplicadoCentavos;

  /// El pago entero.
  final int cobroCentavos;

  /// El pago también cubría otros fiados: no se puede anular entero sin tocar esos.
  final bool cubreOtros;
}

/// Efecto en el cajón de billetes de un movimiento (lo anulado no cuenta): + entra, − sale, 0 no lo toca.
/// Es la misma regla de `cajaEntre`: QR, fiado y «para la casa» no mueven billetes.
int efectoEnBilletes(MovimientoVista m, {required bool qr}) {
  if (m.anulado) return 0;
  return switch (m.tipo) {
    'venta' || 'cobro' => qr ? 0 : m.montoCentavos,
    'compra' || 'gasto' => -m.montoCentavos,
    _ => 0,
  };
}

/// ¿Este movimiento mueve billetes del cajón (aunque esté anulado)?
bool mueveBilletes(MovimientoVista m, {required bool qr}) => switch (m.tipo) {
  'venta' || 'cobro' => !qr,
  'compra' || 'gasto' => true,
  _ => false,
};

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
    this.puso = 0,
    this.saco = 0,
    this.presto = 0,
    this.devolvieron = 0,
  });
  final int ventas, fiado, consumoPropio, cobros, compras, gastos;

  /// Plata de la caja que no es venta ni compra: cambio que trajo, lo que sacó, lo que prestó y le devolvieron.
  final int puso, saco, presto, devolvieron;

  /// Lo cobrado por QR (ventas y cobros). Está dentro de [ventas] y [cobros], pero no es efectivo.
  final int porQr;

  /// Efectivo que entró menos el que salió. Lo cobrado por QR no está en la caja de billetes.
  int get caja =>
      ventas + cobros - porQr - compras - gastos + puso + devolvieron - saco - presto;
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
    int? fecha,
    bool fechaDudosa = false,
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
      fecha: fecha,
      fechaDudosa: fechaDudosa,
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
          'SELECT monto_centavos, tipo, grupo_id FROM movimientos WHERE id = ?',
          variables: [Variable.withString(movimientoId)],
        )
        .getSingleOrNull();
    if (original == null) throw ReglaRota('Ese movimiento no existe.');
    final id = await _insertar(
      tipo: 'anulacion',
      monto: original.read<int>('monto_centavos'),
      anulaId: movimientoId,
      motivo: motivo.trim(),
    );
    // El pago de una llegada de mercadería: lo que llegó deja de sumar stock también.
    final grupo = original.read<String?>('grupo_id');
    if (original.read<String>('tipo') == 'compra' && grupo != null) {
      await _anularLlegadaSola(grupo, motivo);
    }
    return id;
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
  /// [momento] = al abrir, al cerrar u otro. [billetes] = denominación (centavos) → cuántos: la suma
  /// TIENE que dar [centavos] (si no, [ReglaRota]). Todo en una transacción. El QR nunca entra acá.
  Future<String> registrarConteoCaja(
    int centavos, {
    String? nota,
    MomentoCaja? momento,
    Map<int, int>? billetes,
  }) async {
    if (centavos < 0) throw ReglaRota('La plata contada no puede ser negativa.');
    if (billetes != null) {
      var suma = 0;
      for (final e in billetes.entries) {
        if (!denominacionesCentavos.contains(e.key)) {
          throw ReglaRota('Ese billete o moneda no existe.');
        }
        if (e.value < 0) throw ReglaRota('La cantidad de billetes no puede ser negativa.');
        suma += e.key * e.value;
      }
      if (suma != centavos) {
        throw ReglaRota('Los billetes no suman lo que contaste.');
      }
    }
    return db.transaction(() async {
      final id = _nuevoId();
      final ahora = _reloj();
      await db.customInsert(
        'INSERT INTO conteos_caja (id, centavos, fecha, usuario, nota, creado_en, momento) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(id),
          Variable.withInt(centavos),
          Variable.withInt(ahora),
          Variable.withString(Usuario.abuela.name),
          Variable<String>(nota),
          Variable.withInt(ahora),
          Variable<String>(momento?.name),
        ],
        updates: {db.conteosCaja},
      );
      for (final e in (billetes ?? const <int, int>{}).entries) {
        if (e.value == 0) continue;
        await db.customInsert(
          'INSERT INTO conteo_billetes (id, conteo_id, denominacion_centavos, cantidad, creado_en) '
          'VALUES (?, ?, ?, ?, ?)',
          variables: [
            Variable.withString(_nuevoId()),
            Variable.withString(id),
            Variable.withInt(e.key),
            Variable.withInt(e.value),
            Variable.withInt(ahora),
          ],
          updates: {db.conteoBilletes},
        );
      }
      return id;
    });
  }

  ConteoCajaVista _vistaConteo(QueryRow f, Map<int, int> billetes, int? deberia) => ConteoCajaVista(
    id: f.read<String>('id'),
    centavos: f.read<int>('centavos'),
    fecha: f.read<int>('fecha'),
    momento: switch (f.read<String?>('momento')) {
      'abrir' => MomentoCaja.abrir,
      'cerrar' => MomentoCaja.cerrar,
      'otro' => MomentoCaja.otro,
      _ => null,
    },
    billetes: billetes,
    deberiaHaber: deberia,
  );

  static const _colsConteo = 'id, centavos, fecha, momento, creado_en, rowid AS fila';

  /// Arma las vistas de [filas] (ya ordenadas de la más vieja a la más nueva). El «debería haber» de
  /// cada una = el conteo anterior (por orden de fecha, creación y fila) + lo que entró y salió en
  /// efectivo entre medio. Sin conteo anterior es NULL.
  Future<List<ConteoCajaVista>> _vistasConteo(List<QueryRow> filas) async {
    final r = <ConteoCajaVista>[];
    for (final f in filas) {
      final fecha = f.read<int>('fecha'), creado = f.read<int>('creado_en'), fila = f.read<int>('fila');
      final previo = await db
          .customSelect(
            'SELECT centavos, fecha FROM conteos_caja WHERE fecha < ? OR (fecha = ? AND (creado_en < ? '
            'OR (creado_en = ? AND rowid < ?))) ORDER BY fecha DESC, creado_en DESC, rowid DESC LIMIT 1',
            variables: [
              Variable.withInt(fecha),
              Variable.withInt(fecha),
              Variable.withInt(creado),
              Variable.withInt(creado),
              Variable.withInt(fila),
            ],
            readsFrom: {db.conteosCaja},
          )
          .getSingleOrNull();
      int? deberia;
      if (previo != null) {
        deberia = previo.read<int>('centavos') + await cajaEntre(previo.read<int>('fecha') + 1, fecha + 1);
      }
      final bs = await db
          .customSelect(
            'SELECT denominacion_centavos AS d, cantidad AS n FROM conteo_billetes WHERE conteo_id = ?',
            variables: [Variable.withString(f.read<String>('id'))],
            readsFrom: {db.conteoBilletes},
          )
          .get();
      r.add(_vistaConteo(f, {for (final b in bs) b.read<int>('d'): b.read<int>('n')}, deberia));
    }
    return r;
  }

  /// Conteos de caja con fecha entre [desde] (incluido) y [hasta] (excluido), del más viejo al más nuevo.
  Future<List<ConteoCajaVista>> conteosCajaEntre(int desde, int hasta) async {
    final filas = await db
        .customSelect(
          'SELECT $_colsConteo FROM conteos_caja WHERE fecha >= ? AND fecha < ? '
          'ORDER BY fecha, creado_en, rowid',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.conteosCaja},
        )
        .get();
    return _vistasConteo(filas);
  }

  /// Estado de la caja del día [dia] (por defecto hoy; día = hora del teléfono, de 00:00 a 00:00).
  /// Ver [EstadoCaja] para los casos raros (no abrió, cerró sin abrir, abrió de nuevo después de cerrar).
  Future<EstadoCaja> cajaDelDia([DateTime? dia]) async {
    final d = dia ?? DateTime.fromMillisecondsSinceEpoch(_reloj());
    final inicio = DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
    final fin = DateTime(d.year, d.month, d.day + 1).millisecondsSinceEpoch;
    final delDia = await db
        .customSelect(
          'SELECT $_colsConteo FROM conteos_caja WHERE fecha >= ? AND fecha < ? '
          'ORDER BY fecha, creado_en, rowid',
          variables: [Variable.withInt(inicio), Variable.withInt(fin)],
          readsFrom: {db.conteosCaja},
        )
        .get();
    QueryRow? ultimo(String m, {int desdeFila = -1}) {
      QueryRow? r;
      for (var i = desdeFila + 1; i < delDia.length; i++) {
        if (delDia[i].read<String?>('momento') == m) r = delDia[i];
      }
      return r;
    }

    final apertura = ultimo('abrir');
    final iApertura = apertura == null ? -1 : delDia.indexOf(apertura);
    final cierre = ultimo('cerrar', desdeFila: iApertura);
    final previo = await db
        .customSelect(
          'SELECT $_colsConteo FROM conteos_caja WHERE fecha < ? ORDER BY fecha DESC, creado_en DESC, rowid DESC LIMIT 1',
          variables: [Variable.withInt(inicio)],
          readsFrom: {db.conteosCaja},
        )
        .getSingleOrNull();
    final v = await _vistasConteo([
      ?apertura,
      ?cierre,
      ?previo,
    ]);
    var i = 0;
    return EstadoCaja(
      apertura: apertura == null ? null : v[i++],
      cierre: cierre == null ? null : v[i++],
      anterior: previo == null ? null : v[i],
      afueraDesde: apertura == null || cierre != null
          ? null
          : await _afueraDesde(apertura.read<int>('fecha') + 1, fin),
    );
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

  /// Los ids vigentes de un fiado: todos los de su venta ([grupoId]) o solo [movimientoId].
  Future<List<String>> _idsDeFiado(String? grupoId, String? movimientoId) async {
    if (grupoId != null) {
      final f = await db
          .customSelect(
            'SELECT id FROM movimientos_vigentes WHERE grupo_id = ? ORDER BY creado_en',
            variables: [Variable.withString(grupoId)],
            readsFrom: {db.movimientos},
          )
          .get();
      return [for (final r in f) r.read<String>('id')];
    }
    final f = await db
        .customSelect(
          'SELECT id FROM movimientos_vigentes WHERE id = ?',
          variables: [Variable.withString(movimientoId!)],
          readsFrom: {db.movimientos},
        )
        .get();
    return [for (final r in f) r.read<String>('id')];
  }

  /// Pagos vigentes que ya se aplicaron a este fiado (o a esta venta fiada). Vacío si nadie pagó nada
  /// con detalle. Los pagos viejos sin detalle no se pueden atribuir a un fiado: no salen acá.
  Future<List<PagoDeFiado>> pagosDeFiado({String? grupoId, String? movimientoId}) async {
    final ids = await _idsDeFiado(grupoId, movimientoId);
    if (ids.isEmpty) return [];
    final marcas = List.filled(ids.length, '?').join(',');
    final filas = await db
        .customSelect(
          'SELECT l.cobro_id AS cobro, c.monto_centavos AS total, '
          'sum(CASE WHEN l.fiado_id IN ($marcas) THEN l.monto_centavos ELSE 0 END) AS aqui, '
          'sum(CASE WHEN l.fiado_id IN ($marcas) THEN 0 ELSE 1 END) AS otros '
          'FROM cobro_fiados l JOIN movimientos_vigentes c ON c.id = l.cobro_id '
          'WHERE l.cobro_id IN (SELECT cobro_id FROM cobro_fiados WHERE fiado_id IN ($marcas)) '
          'GROUP BY l.cobro_id ORDER BY c.creado_en',
          variables: [
            for (var i = 0; i < 3; i++)
              for (final id in ids) Variable.withString(id),
          ],
          readsFrom: {db.movimientos, db.cobroFiados},
        )
        .get();
    return [
      for (final f in filas)
        PagoDeFiado(
          cobroId: f.read<String>('cobro'),
          aplicadoCentavos: f.read<int>('aqui'),
          cobroCentavos: f.read<int>('total'),
          cubreOtros: f.read<int>('otros') > 0,
        ),
    ];
  }

  /// Anula un fiado (o su venta entera) y, si [devolverPagos], también los pagos que ya tenía,
  /// todo en una misma transacción. Con [devolverPagos] avisa si algún pago cubría también otros fiados:
  /// ese no se anula entero. Sin [devolverPagos] los pagos quedan: la plata queda a favor de la persona.
  Future<List<String>> anularFiado({
    String? grupoId,
    String? movimientoId,
    required String motivo,
    bool devolverPagos = false,
  }) async {
    if (motivo.trim().isEmpty) throw ReglaRota('Escribí por qué se anula.');
    return db.transaction(() async {
      final ids = await _idsDeFiado(grupoId, movimientoId);
      if (ids.isEmpty) throw ReglaRota('Esa venta no existe o ya está anulada.');
      final hechos = <String>[];
      if (devolverPagos) {
        final pagos = await pagosDeFiado(grupoId: grupoId, movimientoId: movimientoId);
        if (pagos.any((p) => p.cubreOtros)) {
          throw ReglaRota('Ese pago también cubría otros fiados: no se puede anular entero.');
        }
        for (final p in pagos) {
          hechos.add(await _anular(p.cobroId, motivo.trim()));
        }
      }
      for (final id in ids) {
        hechos.add(await _anular(id, motivo.trim()));
      }
      return hechos;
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

  /// Productos que se venden (activos o por verificar) y todavía no tienen precio de venta.
  Future<List<ProductoVista>> productosSinPrecio() async => [
    for (final p in await buscarProductos(
      '',
      estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
    ))
      if (p.precioVenta == null) p,
  ];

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
          "AND NOT EXISTS (SELECT 1 FROM movimientos o WHERE o.id = m.id AND coalesce(o.nota, '') LIKE '$notaDelCuaderno%') "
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
    int? fecha,
    bool fechaDudosa = false,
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
        fecha: fecha,
        fechaDudosa: fechaDudosa,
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

  /// Pasa una deuda vieja del cuaderno de papel: productos ([cantidades], al precio de hoy) y/o un
  /// [montoSuelto]. Suma a lo que debe la persona, se paga con [registrarPago] y se anula como cualquier fiado.
  /// NO cuenta como vendido hoy (ni en el resumen, ni en «Cómo va», ni en lo más vendido, ni en «Qué comprar»),
  /// no toca la caja y no baja el stock: lo vigilan esas consultas por la nota que empieza con [notaDelCuaderno].
  /// Devuelve el grupo, como [registrarFiado].
  Future<String> registrarDelCuaderno(
    String cuentaId, {
    Map<String, int> cantidades = const {},
    int? montoSuelto,
    String? nota,
  }) {
    final limpia = (nota ?? '').trim();
    return registrarFiado(
      cuentaId,
      cantidades: cantidades,
      montoSuelto: montoSuelto,
      nota: limpia.isEmpty ? notaDelCuaderno : '$notaDelCuaderno: $limpia',
    );
  }

  // ===== Beta 2.3: anotar fiados del cuaderno y elegir qué fiado paga un pago =====

  /// Clientes cuyo nombre es igual o parecido a [nombre]: sin tildes, mayúsculas ni espacios de más,
  /// con una letra de diferencia, o uno dentro del otro (mínimo 4 letras).
  Future<List<CuentaVista>> clientesParecidos(String nombre) async {
    String limpio(String t) => normalizar(t).split(RegExp(r'\s+')).where((x) => x.isNotEmpty).join(' ');
    final buscado = limpio(nombre);
    if (buscado.isEmpty) return const [];
    bool parecido(String a, String b) {
      if (a == b) return true;
      final corto = a.length < b.length ? a : b, largo = a.length < b.length ? b : a;
      if (corto.length < 4) return false;
      return largo.contains(corto) || _distancia(a, b) <= 1;
    }

    return [
      for (final c in await cuentasClientes())
        if (parecido(buscado, limpio(c.nombre))) c,
    ];
  }

  static int _distancia(String a, String b) {
    if ((a.length - b.length).abs() > 1) return 2;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = <int>[i];
      for (var j = 1; j <= b.length; j++) {
        final costo = a[i - 1] == b[j - 1] ? 0 : 1;
        cur.add([prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + costo].reduce((x, y) => x < y ? x : y));
      }
      prev = cur;
    }
    return prev[b.length];
  }

  /// Anota un fiado de una persona: productos ([cantidades], al precio de hoy) y/o un monto suelto,
  /// todo en una misma venta (mismo grupo). [fecha] = otro día (nunca del futuro); sin [fecha] es ahora.
  /// [fechaDudosa] = «No me acuerdo»: queda marcado para revisar y no cuenta como venta ni baja el stock (regla 8).
  /// Devuelve el grupo.
  Future<String> registrarFiado(
    String cuentaId, {
    Map<String, int> cantidades = const {},
    int? montoSuelto,
    int? fecha,
    bool fechaDudosa = false,
    String? nota,
  }) async {
    if (cantidades.isEmpty && montoSuelto == null) {
      throw ReglaRota('Poné cuánto es o elegí qué se llevó.');
    }
    if (fecha != null && fecha > _reloj()) {
      throw ReglaRota('La fecha no puede ser de mañana.');
    }
    final limpia = (nota ?? '').trim();
    final notaFinal = limpia.isNotEmpty
        ? limpia
        : (fechaDudosa ? notaDeudaDeAntes : null);
    final grupo = _nuevoId();
    return db.transaction(() async {
      if (montoSuelto != null) {
        await registrarMontoSuelto(
          montoSuelto,
          tipo: TipoSalida.fiado,
          cuentaId: cuentaId,
          grupoId: grupo,
          nota: notaFinal,
          fecha: fecha,
          fechaDudosa: fechaDudosa,
        );
      }
      for (final e in cantidades.entries) {
        await registrarSalida(
          e.key,
          e.value,
          tipo: TipoSalida.fiado,
          cuentaId: cuentaId,
          grupoId: grupo,
          nota: notaFinal,
          fecha: fecha,
          fechaDudosa: fechaDudosa,
        );
      }
      return grupo;
    });
  }

  /// Fiados (y consumo de la casa) que todavía no se pagaron del todo, del más viejo al más nuevo.
  /// Lo que ya se pagó con detalle (`cobro_fiados`) se descuenta de cada uno. Los pagos viejos
  /// sin detalle (y la plata de un fiado que se anuló) se reparten acá, al calcular, del más viejo
  /// al más nuevo: no se escribe nada. La suma de lo pendiente es el saldo (si no debe de más).
  Future<List<FiadoPendiente>> fiadosPendientes(String cuentaId) async {
    final filas = await db
        .customSelect(
          'SELECT m.id, m.grupo_id, m.fecha, m.revisar_fecha, m.cantidad, m.nota, m.monto_centavos, '
          'p.nombre AS producto, coalesce((SELECT sum(l.monto_centavos) FROM cobro_fiados l '
          'JOIN movimientos_vigentes c ON c.id = l.cobro_id WHERE l.fiado_id = m.id), 0) AS aplicado '
          'FROM movimientos_vigentes v JOIN movimientos m ON m.id = v.id '
          'LEFT JOIN productos p ON p.id = m.producto_id '
          "WHERE m.cuenta_id = ? AND m.tipo IN ('fiado', 'consumo_propio') "
          // «No me acuerdo» (fecha dudosa) va primero: es lo más viejo que se sabe, no lo de hoy.
          'ORDER BY m.revisar_fecha DESC, m.fecha, m.creado_en, m.rowid',
          variables: [Variable.withString(cuentaId)],
          readsFrom: {db.movimientos, db.productos, db.cobroFiados},
        )
        .get();
    final cobrado = await db
        .customSelect(
          "SELECT coalesce(sum(monto_centavos), 0) AS n FROM movimientos_vigentes WHERE cuenta_id = ? AND tipo = 'cobro'",
          variables: [Variable.withString(cuentaId)],
          readsFrom: {db.movimientos},
        )
        .getSingle();
    final conDetalle = await db
        .customSelect(
          'SELECT coalesce(sum(l.monto_centavos), 0) AS n FROM cobro_fiados l '
          'JOIN movimientos_vigentes c ON c.id = l.cobro_id '
          'JOIN movimientos_vigentes f ON f.id = l.fiado_id WHERE c.cuenta_id = ?',
          variables: [Variable.withString(cuentaId)],
          readsFrom: {db.movimientos, db.cobroFiados},
        )
        .getSingle();
    var libre = cobrado.read<int>('n') - conDetalle.read<int>('n');
    final lista = <FiadoPendiente>[];
    for (final f in filas) {
      var falta = f.read<int>('monto_centavos') - f.read<int>('aplicado');
      final toma = libre < falta ? (libre > 0 ? libre : 0) : falta;
      falta -= toma;
      libre -= toma;
      if (falta <= 0) continue;
      lista.add(
        FiadoPendiente(
          id: f.read<String>('id'),
          grupoId: f.read<String?>('grupo_id'),
          fecha: f.read<int?>('fecha'),
          fechaDudosa: f.read<int>('revisar_fecha') == 1,
          producto: f.read<String?>('producto'),
          cantidad: f.read<int?>('cantidad'),
          nota: f.read<String?>('nota'),
          montoCentavos: f.read<int>('monto_centavos'),
          pendienteCentavos: falta,
        ),
      );
    }
    return lista;
  }

  /// «Me pagó»: anota el pago y a qué fiados va, todo junto (o nada).
  /// [fiadoIds] = los que paga (sin lista: todos los pendientes). [montoCentavos] = pagó una parte
  /// (sin monto: paga todo lo que falta de esos fiados). La plata va del fiado más viejo al más nuevo.
  /// Nunca se paga más de lo que falta.
  Future<String> registrarPago(
    String cuentaId, {
    List<String>? fiadoIds,
    int? montoCentavos,
    MedioPago medio = MedioPago.billetes,
  }) => db.transaction(() async {
    final todos = await fiadosPendientes(cuentaId);
    final elegidos = fiadoIds == null
        ? todos
        : [
            for (final f in todos)
              if (fiadoIds.contains(f.id)) f,
          ];
    if (fiadoIds != null && elegidos.length != fiadoIds.toSet().length) {
      throw ReglaRota('Alguno de esos fiados ya está pagado o no existe.');
    }
    final falta = elegidos.fold<int>(0, (s, f) => s + f.pendienteCentavos);
    if (falta <= 0) throw ReglaRota('No hay nada pendiente para pagar.');
    final paga = montoCentavos ?? falta;
    if (paga <= 0) throw ReglaRota('El pago tiene que ser más de cero.');
    if (paga > falta) {
      throw ReglaRota('Eso es más de lo que falta pagar de lo elegido.');
    }
    final cobro = await _insertar(tipo: 'cobro', monto: paga, cuentaId: cuentaId);
    await _marcarMedio(cobro, medio);
    var resto = paga;
    for (final f in elegidos) {
      if (resto <= 0) break;
      final a = resto < f.pendienteCentavos ? resto : f.pendienteCentavos;
      await db.customInsert(
        'INSERT INTO cobro_fiados (id, cobro_id, fiado_id, monto_centavos, creado_en) VALUES (?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(_nuevoId()),
          Variable.withString(cobro),
          Variable.withString(f.id),
          Variable.withInt(a),
          Variable.withInt(_reloj()),
        ],
        updates: {db.cobroFiados},
      );
      resto -= a;
    }
    return cobro;
  });

  /// ¿Ya se anotó algo con este grupo? Evita anotar dos veces la misma venta.
  Future<bool> existeGrupo(String grupoId) async {
    final r = await db
        .customSelect(
          'SELECT 1 FROM movimientos WHERE grupo_id = ? LIMIT 1',
          variables: [Variable.withString(grupoId)],
          readsFrom: {db.movimientos},
        )
        .get();
    return r.isNotEmpty;
  }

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
          'SELECT v.tipo, coalesce(sum(v.monto_centavos), 0) AS total FROM movimientos_vigentes v '
          'JOIN movimientos m ON m.id = v.id '
          'WHERE m.revisar_fecha = 0 AND coalesce(m.nota, \'\') NOT LIKE \'$notaDelCuaderno%\' '
          'AND v.fecha >= ? AND v.fecha < ? GROUP BY v.tipo',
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
    var puso = 0, saco = 0, presto = 0, devolvieron = 0;
    for (final p in await plataCajonEntre(desde, hasta)) {
      if (p.anulada) continue;
      switch (p.que) {
        case QuePlata.puso:
          puso += p.centavos;
        case QuePlata.saco:
          saco += p.centavos;
        case QuePlata.presto:
          presto += p.centavos;
        case QuePlata.devolvio:
          devolvieron += p.centavos;
      }
    }
    return Resumen(
      puso: puso,
      saco: saco,
      presto: presto,
      devolvieron: devolvieron,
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
          "WHERE m.tipo <> 'anulacion' AND m.revisar_fecha = 0 AND m.fecha >= ? AND m.fecha < ? "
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
          'SELECT m.id, m.tipo, m.fecha, m.monto_centavos, m.cantidad, m.nota, m.grupo_id, m.revisar_fecha, '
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
            fechaDudosa: r.read<int>('revisar_fecha') == 1,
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
  /// A la caja entra el total de la venta. Con cuánto pagaron va aparte, en [registrarPagoVenta].
  Future<String> registrarVentaVarios(
    Map<String, int> cantidades, {
    TipoSalida tipo = TipoSalida.venta,
    String? cuentaId,
    List<int> montosSueltos = const [],
    MedioPago medio = MedioPago.billetes,
    String? grupoId,
  }) async {
    if (cantidades.isEmpty && montosSueltos.isEmpty) {
      throw ReglaRota('No hay nada para cobrar.');
    }
    if (medio == MedioPago.qr && tipo != TipoSalida.venta) {
      throw ReglaRota('El QR es solo para ventas al contado.');
    }
    final grupo = grupoId ?? _nuevoId();
    return await db.transaction(() async {
      if (grupoId != null && await existeGrupo(grupoId)) {
        throw ReglaRota('Esa venta ya está anotada.');
      }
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

  /// Anota con cuánto pagó el cliente una venta en billetes. Si después cambia («me dio 3 más»), se llama
  /// otra vez: agrega una fila y vale la última. No toca la caja: entra el total de la venta, igual que siempre.
  Future<void> registrarPagoVenta(String grupoId, int recibidoCentavos) => db.transaction(() async {
    final f = await db
        .customSelect(
          "SELECT count(*) AS n, coalesce(sum(m.monto_centavos), 0) AS total, "
          "coalesce(sum(EXISTS (SELECT 1 FROM medios_pago mp WHERE mp.movimiento_id = m.id AND mp.medio = 'qr')), 0) AS qr "
          "FROM movimientos m WHERE m.grupo_id = ? AND m.tipo = 'venta'",
          variables: [Variable.withString(grupoId)],
        )
        .getSingle();
    if (f.read<int>('n') == 0) throw ReglaRota('Esa venta no existe.');
    if (f.read<int>('qr') > 0) throw ReglaRota('Esa venta se pagó en QR.');
    if (recibidoCentavos < f.read<int>('total')) throw ReglaRota('Es menos de lo que cuesta.');
    await db.customInsert(
      'INSERT INTO pagos_venta (id, grupo_id, recibido_centavos, creado_en) VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(_nuevoId()),
        Variable.withString(grupoId),
        Variable.withInt(recibidoCentavos),
        Variable.withInt(_reloj()),
      ],
      updates: {db.pagosVenta},
    );
  });

  static const _ultimoPago =
      '(SELECT pv.recibido_centavos FROM pagos_venta pv WHERE pv.grupo_id = m.grupo_id ORDER BY pv.rowid DESC LIMIT 1)';

  /// Con cuánto pagó y cuánto vuelto se le dio (calculado). NULL = no se sabe (ventas viejas, QR o fiado).
  Future<({int recibido, int vuelto})?> pagoDeVenta(String grupoId) async {
    final f = await db
        .customSelect(
          "SELECT sum(m.monto_centavos) AS total, $_ultimoPago AS recibido "
          "FROM movimientos m WHERE m.grupo_id = ? AND m.tipo = 'venta' GROUP BY m.grupo_id",
          variables: [Variable.withString(grupoId)],
          readsFrom: {db.movimientos, db.pagosVenta},
        )
        .getSingleOrNull();
    final recibido = f?.read<int?>('recibido');
    if (f == null || recibido == null) return null;
    return (recibido: recibido, vuelto: recibido - f.read<int>('total'));
  }

  /// Vuelto que salió del cajón entre [desde] (incluido) y [hasta] (excluido), sin las ventas anuladas.
  /// No se resta de la caja: lo vendido ya es lo que quedó después de dar el vuelto.
  Future<int> vueltoEntre(int desde, int hasta) async {
    final f = await db
        .customSelect(
          "SELECT coalesce(sum(recibido - total), 0) AS n FROM ("
          "SELECT sum(m.monto_centavos) AS total, $_ultimoPago AS recibido FROM movimientos m "
          "WHERE m.tipo = 'venta' AND m.grupo_id IS NOT NULL AND m.fecha >= ? AND m.fecha < ? "
          "AND EXISTS (SELECT 1 FROM movimientos_vigentes v WHERE v.grupo_id = m.grupo_id AND v.tipo = 'venta') "
          "GROUP BY m.grupo_id) WHERE recibido IS NOT NULL",
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos, db.pagosVenta},
        )
        .getSingle();
    return f.read<int>('n');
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
    int? fecha,
    bool fechaDudosa = false,
  }) async {
    if (monto < 0) throw ReglaRota('El monto no puede ser negativo.');
    final id = _nuevoId();
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO movimientos (id, tipo, fecha, usuario, grupo_id, producto_id, cuenta_id, '
      'cantidad, precio_unitario_centavos, costo_unitario_centavos, monto_centavos, '
      'anula_id, motivo, nota, creado_en, revisar_fecha) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(id),
        Variable.withString(tipo),
        Variable.withInt(fecha ?? ahora),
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
        Variable.withInt(fechaDudosa ? 1 : 0),
      ],
      updates: {db.movimientos},
    );
    return id;
  }
}
