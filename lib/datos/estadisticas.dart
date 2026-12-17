import 'package:drift/drift.dart';

import 'base_datos.dart';
import 'libro.dart';

// Consultas de solo lectura: historial de ventas, «Cómo va la tienda», «Qué comprar», el anillo de
// cantidad y «Contar 5». Todo se calcula de los movimientos y conteos; nada se guarda calculado (regla 6).
// Lo anulado no cuenta. «Para la casa» (consumo propio) no es venta. «Varios» (monto suelto) suma al
// total pero no al ranking de productos.

const _ms = Duration.millisecondsPerDay;

/// Bolivia: UTC−4, sin horario de verano.
const _utcMenos4 = 4 * 3600 * 1000;

/// Medianoche de Bolivia (en ms UTC) del día que contiene [ms].
int inicioDeDia(int ms) => ((ms - _utcMenos4) ~/ _ms) * _ms + _utcMenos4;

/// Lunes a las 00:00 de Bolivia de la semana de [ms].
int inicioDeSemana(int ms) {
  final dia = inicioDeDia(ms);
  final d = DateTime.fromMillisecondsSinceEpoch(dia - _utcMenos4, isUtc: true);
  return dia - (d.weekday - DateTime.monday) * _ms;
}

/// Día 1 del mes de [ms], 00:00 de Bolivia.
int inicioDeMes(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms - _utcMenos4, isUtc: true);
  return DateTime.utc(d.year, d.month, 1).millisecondsSinceEpoch + _utcMenos4;
}

// Las cuentas de acá cortan en la hora del TELÉFONO, igual que «Caja de hoy» (`rangoDeHoy`): si el
// teléfono está en otra zona, las dos pantallas tienen que hablar del mismo día.
DateTime _lunes(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
}

/// Inicio de la semana o del mes de [ms] ([atras] = 0) o del anterior ([atras] = 1).
int _inicio(int ms, {required bool semana, int atras = 0}) {
  final DateTime r;
  if (semana) {
    final l = _lunes(ms);
    r = DateTime(l.year, l.month, l.day - 7 * atras);
  } else {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    r = DateTime(d.year, d.month - atras);
  }
  return r.millisecondsSinceEpoch;
}

/// Lo que se puede vender hoy: lo mismo que muestra «Vender».
const _seVenden = {EstadoProducto.activo, EstadoProducto.pendienteVerificar};

/// Movimientos que cuentan: ni anulados, ni con fecha dudosa (regla 8).
const _ciertos =
    '(SELECT v.* FROM movimientos_vigentes v JOIN movimientos o ON o.id = v.id '
    "WHERE o.revisar_fecha = 0 AND coalesce(o.nota, '') <> '$notaDeudaDeAntes' "
    "AND coalesce(o.nota, '') NOT LIKE '$notaDelCuaderno%')";

class LineaHistorial {
  LineaHistorial(
    this.producto,
    this.cantidad,
    this.montoCentavos, {
    this.anulada = false,
    this.motivoAnulacion,
    this.precioCentavos,
  });
  final String producto;
  final int? cantidad;

  /// Precio de cada uno ese día. NULL en un cobro.
  final int? precioCentavos;
  final int montoCentavos;

  /// Este renglón se anuló (se muestra tachado). Una venta puede tener solo un renglón anulado.
  final bool anulada;
  final String? motivoAnulacion;
}

/// Una venta (o un cobro) del historial, con todos sus renglones juntos.
class VentaHistorial {
  VentaHistorial({
    required this.clave,
    required this.fecha,
    required this.totalCentavos,
    required this.forma,
    required this.anulada,
    required this.esCobro,
    required this.lineas,
    this.cuenta,
    this.motivoAnulacion,
    this.deudaDeAntes = false,
    this.numero,
    this.recibidoCentavos,
  });

  /// «Venta 12»: orden en que se anotaron todas las ventas y fiados. Se calcula y no cambia: nada se borra.
  /// NULL en un cobro o una deuda vieja.
  final int? numero;

  /// Con cuánto pagó. NULL = no se sabe, o fue QR o fiado.
  final int? recibidoCentavos;

  final String clave; // grupo_id, o el id si no tiene grupo
  final int fecha;

  /// Suma solo lo vigente: un renglón anulado no cuenta. Si la venta se anuló entera, es la suma
  /// de lo que era (se muestra tachada).
  final int totalCentavos;

  /// Por qué se anuló (si está anulada entera). Cada renglón anulado trae el suyo.
  final String? motivoAnulacion;

  /// Deuda del cuaderno viejo: no es una venta y no entra en el total «Todo».
  final bool deudaDeAntes;

  /// 'billetes', 'qr' o 'fiado'.
  final String forma;
  final bool anulada; // se muestra tachada; nada se borra
  final bool esCobro; // cobro de un fiado
  final List<LineaHistorial> lineas;
  final String? cuenta;
}

class VendidoVista {
  VendidoVista(this.productoId, this.nombre, this.cantidad);
  final String productoId, nombre;
  final int cantidad;
}

class ComoVa {
  ComoVa({
    required this.totalCentavos,
    required this.anteriorCentavos,
    required this.pocosDias,
    required this.masVendidos,
    required this.noSeVendio,
    this.anteriorIncompleto = false,
  });
  final int totalCentavos;

  /// Mismo tramo del período anterior. NULL si no se compara ([pocosDias] o [anteriorIncompleto]).
  final int? anteriorCentavos;
  final bool pocosDias;

  /// Hay 7 días o más, pero el período anterior empezó antes que la historia: compararlo
  /// diría «más que el mes pasado» de un mes que no se anotó.
  final bool anteriorIncompleto;
  final List<VendidoVista> masVendidos; // 5, por cantidad
  final List<String> noSeVendio; // productos que hoy se venden y no salieron

  int? get diferenciaCentavos =>
      anteriorCentavos == null ? null : totalCentavos - anteriorCentavos!;
}

class CompraSugerida {
  CompraSugerida({
    required this.producto,
    required this.stock,
    required this.diasAlcanza,
    required this.vendidosSemana,
    required this.revisar,
    this.vendidos14 = 0,
    this.recienCargado = false,
  });
  final ProductoVista producto;

  /// Este producto tiene menos de 7 días de historia: «Alcanza para» es aproximado.
  final bool recienCargado;

  /// NULL = sin contar (regla 4).
  final int? stock;

  /// «Alcanza para N días». NULL si no se contó o no se vende.
  final int? diasAlcanza;

  /// De lunes a hoy, igual que en «Cómo va». Con fiado, sin «Para la casa».
  final int vendidosSemana;

  /// Lo mismo, en los últimos 14 días: un lunes temprano todavía no hay nada «esta semana».
  final int vendidos14;

  /// El conteo quedó corto y el stock da negativo: «Contá de nuevo».
  final bool revisar;
}

class AnilloStock {
  AnilloStock({this.stock, this.base, this.fraccion, this.revisar = false});

  /// NULL = sin contar: se dibuja punteado con «?». Nunca 0 inventado.
  final int? stock;
  final int? base; // lo que había en el último conteo o llegada
  final double? fraccion; // 0 a 1; arco del anillo
  final bool revisar; // stock negativo
  bool get rojo => fraccion != null && fraccion! <= 0.25;
}

/// Período de «Qué se vendió»: hoy, esta semana (desde el lunes) o este mes (desde el día 1).
enum Periodo { dia, semana, mes }

/// Un producto que conviene contar ahora («Repasar cantidades»).
class ConsejoConteo {
  ConsejoConteo({
    required this.producto,
    required this.vendidosSemana,
    required this.vendidos30,
    required this.nuncaContado,
    this.stock,
  });
  final ProductoVista producto;

  /// Unidades vendidas en los últimos 7 días.
  final int vendidosSemana;
  final int vendidos30;

  /// Nunca se le hizo un conteo.
  final bool nuncaContado;

  /// NULL = sin contar (regla 4). Negativo = el conteo quedó corto: hay que contar de nuevo.
  final int? stock;
}

/// Lo vendido de un producto en un período. [productoId] y [producto] son NULL en la línea «Varios»
/// (montos sueltos). La suma de [centavos] de todas las líneas es lo mismo que el total de «Cómo va».
class VendidoDetalle {
  VendidoDetalle({
    this.productoId,
    required this.nombre,
    this.producto,
    required this.cantidad,
    required this.centavos,
    required this.billetesCentavos,
    required this.qrCentavos,
    required this.fiadoCentavos,
    required this.primeraFecha,
    required this.ultimaFecha,
  });
  final String? productoId;
  final String nombre;
  final ProductoVista? producto;
  final int cantidad;

  /// Total = [billetesCentavos] + [qrCentavos] + [fiadoCentavos].
  final int centavos;
  final int billetesCentavos;
  final int qrCentavos;
  final int fiadoCentavos;
  final int primeraFecha;
  final int ultimaFecha;
}

class Estadisticas {
  Estadisticas(this.libro, {int Function()? reloj})
    : _reloj = reloj ?? (() => DateTime.now().millisecondsSinceEpoch);

  final Libro libro;
  final int Function() _reloj;
  BaseDatos get db => libro.db;

  // ===== Historial =====

  /// Ventas y cobros entre [desde] (incluido) y [hasta] (excluido), de la más nueva a la más vieja.
  /// Las anuladas vienen marcadas (se ven tachadas). «Para la casa» no entra.
  Future<List<VentaHistorial>> historialEntre(int desde, int hasta) async {
    final filas = await db
        .customSelect(
          'SELECT m.id, m.tipo, m.fecha, m.monto_centavos, m.cantidad, m.grupo_id, m.precio_unitario_centavos AS precio, '
          'p.nombre AS producto, c.nombre AS cuenta, mp.medio AS medio, m.nota AS nota, m.revisar_fecha AS dudosa, '
          'EXISTS (SELECT 1 FROM movimientos a WHERE a.anula_id = m.id) AS anulado, '
          '(SELECT a.motivo FROM movimientos a WHERE a.anula_id = m.id) AS motivo '
          'FROM movimientos m LEFT JOIN productos p ON p.id = m.producto_id '
          'LEFT JOIN cuentas c ON c.id = m.cuenta_id '
          'LEFT JOIN medios_pago mp ON mp.movimiento_id = m.id '
          // «No me acuerdo» (fecha dudosa) no tiene día: no sale en el historial por día (regla 8).
          "WHERE m.tipo IN ('venta', 'fiado', 'cobro') AND m.revisar_fecha = 0 AND m.fecha >= ? AND m.fecha < ? "
          'ORDER BY m.fecha DESC, m.creado_en DESC, m.rowid DESC',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos, db.productos, db.cuentas, db.mediosPago},
        )
        .get();
    final numeros = filas.isEmpty ? const <String, int>{} : await _numeros();
    final pagos = {
      if (filas.isNotEmpty)
        for (final f in await db
            .customSelect(
              'SELECT grupo_id AS g, recibido_centavos AS n FROM pagos_venta ORDER BY rowid',
              readsFrom: {db.pagosVenta},
            )
            .get())
          f.read<String>('g'): f.read<int>('n'), // vale la última
    };
    final grupos = <String, List<QueryRow>>{};
    for (final f in filas) {
      final clave = f.read<String?>('grupo_id') ?? f.read<String>('id');
      grupos.putIfAbsent(clave, () => []).add(f);
    }
    return [
      for (final e in grupos.entries)
        () {
          final primera = e.value.first;
          final tipo = primera.read<String>('tipo');
          final todasAnuladas = e.value.every((f) => f.read<int>('anulado') == 1);
          // Solo suma lo vigente; si se anuló entera, se muestra lo que era.
          final suma = e.value
              .where((f) => todasAnuladas || f.read<int>('anulado') == 0)
              .fold<int>(0, (s, f) => s + f.read<int>('monto_centavos'));
          return VentaHistorial(
            clave: e.key,
            numero: numeros[e.key],
            recibidoCentavos: tipo == 'venta' ? pagos[e.key] : null,
            fecha: primera.read<int>('fecha'),
            totalCentavos: suma,
            forma: tipo == 'fiado'
                ? 'fiado'
                : (primera.read<String?>('medio') == 'qr' ? 'qr' : 'billetes'),
            anulada: todasAnuladas,
            esCobro: tipo == 'cobro',
            cuenta: primera.read<String?>('cuenta'),
            motivoAnulacion: todasAnuladas ? primera.read<String?>('motivo') : null,
            deudaDeAntes: e.value.every(
              (f) =>
                  f.read<String?>('nota') == notaDeudaDeAntes ||
                  (f.read<String?>('nota') ?? '').startsWith(notaDelCuaderno) ||
                  f.read<int>('dudosa') == 1, // «No me acuerdo»: no es una venta de ese día
            ),
            lineas: [
              for (final f in e.value.reversed)
                LineaHistorial(
                  f.read<String?>('producto') ?? 'Cobro',
                  f.read<int?>('cantidad'),
                  f.read<int>('monto_centavos'),
                  anulada: f.read<int>('anulado') == 1,
                  motivoAnulacion: f.read<String?>('motivo'),
                  precioCentavos: f.read<int?>('precio'),
                ),
            ],
          );
        }(),
    ];
  }

  /// Número de cada venta o fiado, por el orden en que se anotaron (las anuladas conservan el suyo).
  Future<Map<String, int>> _numeros() async {
    final filas = await db
        .customSelect(
          'SELECT coalesce(grupo_id, id) AS clave FROM movimientos '
          "WHERE tipo IN ('venta', 'fiado') AND coalesce(nota, '') <> '$notaDeudaDeAntes' "
          "AND coalesce(nota, '') NOT LIKE '$notaDelCuaderno%' "
          'GROUP BY 1 ORDER BY min(creado_en), min(rowid)',
          readsFrom: {db.movimientos},
        )
        .get();
    return {
      for (var i = 0; i < filas.length; i++) filas[i].read<String>('clave'): i + 1,
    };
  }

  /// Total de cada filtro del historial (sin las anuladas): todo, billetes, qr, fiado.
  /// «Todo» es lo VENDIDO: no suma los cobros de fiado (esa plata ya se había contado al fiar) ni la
  /// deuda vieja (del cuaderno): esa no suma en ningún filtro. Los otros filtros muestran lo que entró de cada forma.
  static Map<String, int> totalesPorForma(List<VentaHistorial> ventas) {
    final t = {'todo': 0, 'billetes': 0, 'qr': 0, 'fiado': 0};
    for (final v in ventas.where((v) => !v.anulada)) {
      if (v.deudaDeAntes) continue;
      if (!v.esCobro) t['todo'] = t['todo']! + v.totalCentavos;
      t[v.forma] = t[v.forma]! + v.totalCentavos;
    }
    return t;
  }

  // ===== Cómo va la tienda =====

  Future<int> _primerMovimiento() async {
    final f = await db
        .customSelect(
          "SELECT min(fecha) AS f FROM $_ciertos WHERE tipo IN ('venta', 'fiado', 'consumo_propio')",
          readsFrom: {db.movimientos},
        )
        .getSingle();
    return f.read<int?>('f') ?? _reloj();
  }

  Future<int> _vendido(int desde, int hasta) async {
    final f = await db
        .customSelect(
          "SELECT coalesce(sum(monto_centavos), 0) AS t FROM $_ciertos "
          "WHERE tipo IN ('venta', 'fiado') AND fecha >= ? AND fecha < ?",
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos},
        )
        .getSingle();
    return f.read<int>('t');
  }

  /// Semana (lunes a hoy) o mes (día 1 a hoy), comparado con el MISMO tramo del anterior.
  /// Con menos de 7 días anotados no se compara.
  Future<ComoVa> comoVa({required bool semana}) async {
    final ahora = _reloj();
    final inicio = _inicio(ahora, semana: semana);
    final largo = ahora + 1 - inicio;
    final inicioAnt = _inicio(ahora, semana: semana, atras: 1);
    final finAnt = (inicioAnt + largo).clamp(inicioAnt, inicio);
    final primero = await _primerMovimiento();
    final pocos = ahora - primero < 7 * _ms;
    // El primer día cuenta entero aunque la primera venta haya sido a la tarde.
    final p = DateTime.fromMillisecondsSinceEpoch(primero);
    final incompleto =
        !pocos &&
        DateTime(p.year, p.month, p.day).millisecondsSinceEpoch > inicioAnt;
    final total = await _vendido(inicio, ahora + 1);
    final anterior = pocos || incompleto
        ? null
        : await _vendido(inicioAnt, finAnt);

    final filas = await db
        .customSelect(
          'SELECT m.producto_id AS id, p.nombre, sum(m.cantidad) AS n FROM $_ciertos m '
          'JOIN productos p ON p.id = m.producto_id '
          "WHERE m.tipo IN ('venta', 'fiado') AND m.fecha >= ? AND m.fecha < ? "
          "AND coalesce(p.codigo_origen, '') <> '$codigoVarios' "
          'GROUP BY m.producto_id ORDER BY n DESC, lower(p.nombre)',
          variables: [Variable.withInt(inicio), Variable.withInt(ahora + 1)],
          readsFrom: {db.movimientos, db.productos},
        )
        .get();
    final vendidos = {for (final f in filas) f.read<String>('id')};
    final activos = await libro.buscarProductos('', estados: _seVenden);
    return ComoVa(
      totalCentavos: total,
      anteriorCentavos: anterior,
      pocosDias: pocos,
      anteriorIncompleto: incompleto,
      masVendidos: [
        for (final f in filas.take(5))
          VendidoVista(f.read<String>('id'), f.read<String>('nombre'), f.read<int>('n')),
      ],
      noSeVendio: [
        for (final p in activos)
          if (!vendidos.contains(p.id)) p.nombre,
      ],
    );
  }

  // ===== Qué comprar =====

  /// Unidades que salieron, por producto. [casa] suma también «Para la casa».
  Future<Map<String, int>> _salidas(
    int desde,
    int hasta, {
    bool casa = false,
  }) async {
    final f = await db
        .customSelect(
          'SELECT producto_id AS id, sum(cantidad) AS n FROM $_ciertos '
          "WHERE tipo IN ('venta', 'fiado'${casa ? ", 'consumo_propio'" : ''}) AND producto_id IS NOT NULL "
          'AND fecha >= ? AND fecha < ? GROUP BY producto_id',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos},
        )
        .get();
    return {for (final r in f) r.read<String>('id'): r.read<int>('n')};
  }

  /// Primer día que se sabe algo de cada producto: su primera venta o llegada. El conteo no cuenta:
  /// contar un producto no dice que ya se estaba vendiendo.
  Future<Map<String, int>> _primeraVezPorProducto() async {
    final f = await db
        .customSelect(
          'SELECT producto_id AS id, min(fecha) AS f FROM $_ciertos '
          "WHERE tipo IN ('venta', 'fiado', 'consumo_propio', 'compra') AND producto_id IS NOT NULL "
          'GROUP BY producto_id',
          readsFrom: {db.movimientos},
        )
        .get();
    return {for (final r in f) r.read<String>('id'): r.read<int>('f')};
  }

  /// Productos que alguna vez se vendieron (en cualquier fecha).
  Future<Set<String>> _vendidosAlgunaVez() async {
    final f = await db
        .customSelect(
          'SELECT DISTINCT producto_id AS id FROM $_ciertos '
          "WHERE tipo IN ('venta', 'fiado') AND producto_id IS NOT NULL",
          readsFrom: {db.movimientos},
        )
        .get();
    return {for (final r in f) r.read<String>('id')};
  }

  /// Productos para comprar, ordenados por lo que se acaba antes. Solo aconseja.
  /// Promedio diario = unidades de los últimos 14 días / días con historia DE ESE PRODUCTO
  /// (desde su primera venta o llegada; mínimo 7, máximo 14). Con menos de 7 días, se avisa que es aproximado.
  /// Para «Alcanza para» cuenta también lo consumido en casa, que gasta stock; para «Vendiste», no.
  /// El que está en 0 y alguna vez se vendió sale como «Se acabó» aunque estos 14 días estén en blanco.
  Future<List<CompraSugerida>> queComprar() async {
    final ahora = _reloj();
    final primeras = await _primeraVezPorProducto();
    final vendidoAlgunaVez = await _vendidosAlgunaVez();
    final desde = ahora - 14 * _ms;
    final gastados = await _salidas(desde, ahora + 1, casa: true);
    final vendidos = await _salidas(desde, ahora + 1);
    final deLunes = await _salidas(_inicio(ahora, semana: true), ahora + 1);
    final productos = await libro.buscarProductos('', estados: _seVenden);
    final contados = <CompraSugerida>[];
    final sinContar = <CompraSugerida>[];
    for (final p in productos) {
      final stock = await libro.stock(p.id);
      final semana = deLunes[p.id] ?? 0;
      final vendidos14 = vendidos[p.id] ?? 0;
      final gastado = gastados[p.id] ?? 0;
      final primera = primeras[p.id];
      final diasDeHistoria = primera == null ? 1 : ((ahora - primera) / _ms).ceil().clamp(1, 14);
      final reciente = diasDeHistoria < 7;
      if (stock == null) {
        if (vendidos14 > 0) {
          sinContar.add(CompraSugerida(producto: p, stock: null, diasAlcanza: null, vendidosSemana: semana, vendidos14: vendidos14, revisar: false));
        }
        continue;
      }
      if (stock < 0) {
        contados.add(CompraSugerida(producto: p, stock: stock, diasAlcanza: null, vendidosSemana: semana, vendidos14: vendidos14, revisar: true));
        continue;
      }
      if (gastado == 0) {
        // Está en 0 y alguna vez se vendió: se acabó, aunque estos 14 días no haya salido nada.
        if (stock == 0 && vendidoAlgunaVez.contains(p.id)) {
          contados.add(CompraSugerida(producto: p, stock: 0, diasAlcanza: 0, vendidosSemana: semana, vendidos14: vendidos14, revisar: false));
        }
        continue; // no se vende: no hay nada que aconsejar
      }
      contados.add(CompraSugerida(
        producto: p,
        stock: stock,
        // stock / (gastado / dias) con enteros: con decimales, 9 a 9 por semana daba 6 días y no 7.
        diasAlcanza: stock * diasDeHistoria.clamp(7, 14) ~/ gastado,
        vendidosSemana: semana,
        vendidos14: vendidos14,
        revisar: false,
        recienCargado: reciente,
      ));
    }
    contados.sort((a, b) {
      if (a.revisar != b.revisar) return a.revisar ? -1 : 1;
      return (a.diasAlcanza ?? 0).compareTo(b.diasAlcanza ?? 0);
    });
    sinContar.sort((a, b) {
      final c = b.vendidosSemana.compareTo(a.vendidosSemana);
      return c != 0 ? c : b.vendidos14.compareTo(a.vendidos14);
    });
    return [...contados, ...sinContar];
  }

  // ===== Anillo de cantidad =====

  /// Lo que queda frente a lo que había en el último conteo o llegada (el más nuevo).
  /// Sin conteo: todo NULL (punteado y «?»). Negativo: «Contá de nuevo».
  Future<AnilloStock> anillo(String productoId) async {
    final c = await db
        .customSelect(
          'SELECT cantidad, fecha FROM conteos WHERE producto_id = ? '
          'ORDER BY fecha DESC, creado_en DESC, rowid DESC LIMIT 1',
          variables: [Variable.withString(productoId)],
          readsFrom: {db.conteos},
        )
        .getSingleOrNull();
    if (c == null) return AnilloStock();
    final ev = await db
        .customSelect(
          'SELECT tipo, cantidad, fecha, creado_en, id FROM movimientos_vigentes WHERE producto_id = ? AND cantidad IS NOT NULL '
          "AND tipo IN ('compra', 'venta', 'fiado', 'consumo_propio') AND fecha > ? "
          // La misma regla que `stockProducto`: una salida con fecha dudosa no baja nada hasta revisarla.
          "AND NOT (tipo <> 'compra' AND EXISTS (SELECT 1 FROM movimientos o WHERE o.id = movimientos_vigentes.id AND (o.revisar_fecha = 1 OR coalesce(o.nota, '') LIKE '$notaDelCuaderno%'))) "
          // v9: lo que llegó en una llegada de varios productos juntos.
          "UNION ALL SELECT 'compra', cantidad, fecha, creado_en, id FROM llegadas_vigentes WHERE producto_id = ? AND fecha > ? "
          'ORDER BY fecha, creado_en, id',
          variables: [
            for (var i = 0; i < 2; i++) ...[
              Variable.withString(productoId),
              Variable.withInt(c.read<int>('fecha')),
            ],
          ],
          readsFrom: {db.movimientos, db.llegadas, db.llegadaLineas, db.llegadaAnulaciones},
        )
        .get();
    var corriente = c.read<int>('cantidad');
    var base = corriente;
    for (final e in ev) {
      final n = e.read<int>('cantidad');
      if (e.read<String>('tipo') == 'compra') {
        corriente += n;
        base = corriente; // llegada nueva: la base es lo que había después de llegar
      } else {
        corriente -= n;
      }
    }
    if (corriente < 0) return AnilloStock(stock: corriente, base: base, revisar: true);
    final f = base <= 0 ? 0.0 : (corriente / base).clamp(0.0, 1.0);
    return AnilloStock(stock: corriente, base: base, fraccion: f);
  }

  // ===== Contar 5 =====

  static const _clave = 'contar5_oculto_hasta';

  /// Los 5 más vendidos (últimos 30 días) que no se contaron en 7 días. Vacío si la abuela dijo
  /// «Ahora no» esta semana. Sin notificaciones y sin frenar una venta.
  /// [aunqueOculto]: la pantalla Contar abierta por ella desde «Qué comprar», que no es ofrecer.
  Future<List<ProductoVista>> contarCinco({bool aunqueOculto = false}) async {
    final ahora = _reloj();
    final oculto = await db
        .customSelect(
          'SELECT valor FROM ajustes WHERE clave = ?',
          variables: [Variable.withString(_clave)],
          readsFrom: {db.ajustes},
        )
        .getSingleOrNull();
    if (!aunqueOculto && oculto != null && oculto.read<int>('valor') > ahora) return [];
    final vendidos = await _salidas(ahora - 30 * _ms, ahora + 1);
    final contados = await db
        .customSelect(
          'SELECT DISTINCT producto_id AS id FROM conteos WHERE fecha > ?',
          variables: [Variable.withInt(ahora - 7 * _ms)],
          readsFrom: {db.conteos},
        )
        .get();
    final recientes = {for (final r in contados) r.read<String>('id')};
    final productos = {
      for (final p in await libro.buscarProductos('', estados: _seVenden)) p.id: p,
    };
    final orden = vendidos.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [
      for (final e in orden)
        if (productos[e.key] != null && !recientes.contains(e.key)) productos[e.key]!,
    ].take(5).toList();
  }

  /// «Ahora no»: esconde Contar 5 hasta el lunes que viene.
  Future<void> ahoraNoContarCinco() async {
    final l = _lunes(_reloj());
    final lunes = DateTime(l.year, l.month, l.day + 7).millisecondsSinceEpoch;
    await db.customInsert(
      'INSERT OR REPLACE INTO ajustes (clave, valor) VALUES (?, ?)',
      variables: [Variable.withString(_clave), Variable.withInt(lunes)],
      updates: {db.ajustes},
    );
  }

  // ===== Qué se vendió =====

  /// TODO lo vendido entre [desde] (incluido) y [hasta] (excluido), producto por producto, de más a menos plata.
  /// Cuenta ventas y fiados vigentes; no cuenta «Para la casa», lo anulado, lo de fecha dudosa ni lo pasado del
  /// cuaderno. Los montos sueltos van juntos en una sola línea «Varios». La suma coincide con el total de [comoVa].
  Future<List<VendidoDetalle>> vendidoEntre(int desde, int hasta) async {
    final filas = await db
        .customSelect(
          'SELECT CASE WHEN p.codigo_origen = \'$codigoVarios\' THEN NULL ELSE m.producto_id END AS id, '
          "CASE WHEN p.codigo_origen = '$codigoVarios' THEN 'Varios' ELSE p.nombre END AS nombre, "
          'sum(m.cantidad) AS n, sum(m.monto_centavos) AS total, '
          "sum(CASE WHEN m.tipo = 'venta' AND coalesce(mp.medio, 'billetes') <> 'qr' THEN m.monto_centavos ELSE 0 END) AS billetes, "
          "sum(CASE WHEN m.tipo = 'venta' AND mp.medio = 'qr' THEN m.monto_centavos ELSE 0 END) AS qr, "
          "sum(CASE WHEN m.tipo = 'fiado' THEN m.monto_centavos ELSE 0 END) AS fiado, "
          'min(m.fecha) AS primera, max(m.fecha) AS ultima '
          'FROM $_ciertos m JOIN productos p ON p.id = m.producto_id '
          'LEFT JOIN medios_pago mp ON mp.movimiento_id = m.id '
          "WHERE m.tipo IN ('venta', 'fiado') AND m.fecha >= ? AND m.fecha < ? "
          'GROUP BY 1 ORDER BY total DESC, lower(nombre)',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos, db.productos, db.mediosPago},
        )
        .get();
    final productos = {for (final p in await libro.buscarProductos('')) p.id: p};
    return [
      for (final f in filas)
        VendidoDetalle(
          productoId: f.read<String?>('id'),
          nombre: f.read<String>('nombre'),
          producto: productos[f.read<String?>('id')],
          cantidad: f.read<int>('n'),
          centavos: f.read<int>('total'),
          billetesCentavos: f.read<int>('billetes'),
          qrCentavos: f.read<int>('qr'),
          fiadoCentavos: f.read<int>('fiado'),
          primeraFecha: f.read<int>('primera'),
          ultimaFecha: f.read<int>('ultima'),
        ),
    ];
  }

  /// Lo vendido hoy, esta semana (desde el lunes) o este mes (desde el día 1), hasta ahora: los mismos
  /// tramos que [comoVa].
  Future<List<VendidoDetalle>> vendidoEn(Periodo p) {
    final ahora = _reloj();
    final inicio = switch (p) {
      Periodo.dia => () {
        final d = DateTime.fromMillisecondsSinceEpoch(ahora);
        return DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
      }(),
      Periodo.semana => _inicio(ahora, semana: true),
      Periodo.mes => _inicio(ahora, semana: false),
    };
    return vendidoEntre(inicio, ahora + 1);
  }

  // ===== Repasar cantidades =====

  static const _prefijoDespues = 'conteo_despues_';

  /// Productos que se aconsejan contar, en orden: primero el stock negativo, después los vendidos que no
  /// se contaron en 7 días, del más vendido (esa semana, luego 30 días) al menos. Los que están en «Después»
  /// hasta mañana van al final de [consejosDeConteo] y no salen en [consejoDeConteo].
  Future<List<ConsejoConteo>> _candidatos() async {
    final ahora = _reloj();
    final semana = await _salidas(ahora - 7 * _ms, ahora + 1);
    final mes = await _salidas(ahora - 30 * _ms, ahora + 1);
    final contados7 = {
      for (final r in await db
          .customSelect(
            'SELECT DISTINCT producto_id AS id FROM conteos WHERE fecha > ?',
            variables: [Variable.withInt(ahora - 7 * _ms)],
            readsFrom: {db.conteos},
          )
          .get())
        r.read<String>('id'),
    };
    final algunaVez = {
      for (final r in await db
          .customSelect('SELECT DISTINCT producto_id AS id FROM conteos', readsFrom: {db.conteos})
          .get())
        r.read<String>('id'),
    };
    final negativos = <ConsejoConteo>[], vendidos = <ConsejoConteo>[], otros = <ConsejoConteo>[];
    for (final p in await libro.buscarProductos('', estados: _seVenden)) {
      if (p.codigoOrigen == codigoVarios) continue;
      // Sin ningún conteo el stock es NULL seguro: no se pregunta producto por producto (Inicio abre rápido).
      final stock = algunaVez.contains(p.id) ? await libro.stock(p.id) : null;
      final c = ConsejoConteo(
        producto: p,
        vendidosSemana: semana[p.id] ?? 0,
        vendidos30: mes[p.id] ?? 0,
        nuncaContado: !algunaVez.contains(p.id),
        stock: stock,
      );
      if (stock != null && stock < 0) {
        negativos.add(c);
      } else if (!contados7.contains(p.id)) {
        (c.vendidos30 > 0 ? vendidos : otros).add(c);
      }
    }
    int orden(ConsejoConteo a, ConsejoConteo b) {
      var c = b.vendidosSemana.compareTo(a.vendidosSemana);
      if (c == 0) c = b.vendidos30.compareTo(a.vendidos30);
      return c != 0 ? c : a.producto.nombre.toLowerCase().compareTo(b.producto.nombre.toLowerCase());
    }

    negativos.sort(orden);
    vendidos.sort(orden);
    otros.sort(orden);
    return [...negativos, ...vendidos, ...otros];
  }

  Future<Set<String>> _enDespues() async {
    final ahora = _reloj();
    final f = await db
        .customSelect(
          'SELECT clave FROM ajustes WHERE clave LIKE ? AND valor > ?',
          variables: [Variable.withString('$_prefijoDespues%'), Variable.withInt(ahora)],
          readsFrom: {db.ajustes},
        )
        .get();
    return {for (final r in f) r.read<String>('clave').substring(_prefijoDespues.length)};
  }

  /// El producto que más conviene contar ahora, o NULL si no hay (o todos están en «Después» hasta mañana).
  /// Solo entran los que se vendieron en los últimos 30 días o tienen el stock negativo.
  Future<ConsejoConteo?> consejoDeConteo() async {
    final despues = await _enDespues();
    for (final c in await _candidatos()) {
      if (despues.contains(c.producto.id)) continue;
      if (c.vendidos30 > 0 || (c.stock != null && c.stock! < 0)) return c;
    }
    return null;
  }

  /// La lista completa para abrir «Repasar cantidades» a mano: primero lo aconsejado, al final lo que
  /// quedó en «Después» y lo que casi no se vende. Hasta [limite].
  Future<List<ConsejoConteo>> consejosDeConteo({int limite = 30}) async {
    final despues = await _enDespues();
    final todos = await _candidatos();
    bool aconsejable(ConsejoConteo c) => c.vendidos30 > 0 || (c.stock != null && c.stock! < 0);
    return [
      ...todos.where((c) => !despues.contains(c.producto.id) && aconsejable(c)),
      ...todos.where((c) => despues.contains(c.producto.id) && aconsejable(c)),
      ...todos.where((c) => !aconsejable(c)),
    ].take(limite).toList();
  }

  /// «Después»: no se vuelve a aconsejar ESTE producto hasta mañana a las 00:00 (hora del teléfono).
  /// Se guarda en ajustes (no es historial).
  Future<void> despuesContar(String productoId) async {
    final d = DateTime.fromMillisecondsSinceEpoch(_reloj());
    final manana = DateTime(d.year, d.month, d.day + 1).millisecondsSinceEpoch;
    await db.customInsert(
      'INSERT OR REPLACE INTO ajustes (clave, valor) VALUES (?, ?)',
      variables: [Variable.withString('$_prefijoDespues$productoId'), Variable.withInt(manana)],
      updates: {db.ajustes},
    );
  }
}
