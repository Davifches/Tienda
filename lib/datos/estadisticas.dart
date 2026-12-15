import 'package:drift/drift.dart';

import 'libro.dart';

/// Período de «Cómo va la tienda». La semana empieza el lunes.
enum Periodo { semana, mes }

/// El período que va corriendo y el mismo tramo del anterior, en ms.
/// «Desde» entra y «hasta» no. Todo se corta en hora del teléfono.
class Tramos {
  const Tramos({
    required this.desde,
    required this.hasta,
    required this.antesDesde,
    required this.antesHasta,
  });
  final int desde, hasta, antesDesde, antesHasta;

  /// Mismo tramo = hasta el mismo día y la misma hora: un martes a mediodía se compara con
  /// el martes pasado a mediodía, no con el martes entero.
  /// Si el mes anterior es más corto (31 de marzo), el tramo termina con ese mes.
  factory Tramos.de(Periodo periodo, int ahoraMs) {
    final a = DateTime.fromMillisecondsSinceEpoch(ahoraMs);
    DateTime mismaHora(int mes, int dia) => DateTime(
      a.year,
      mes,
      dia,
      a.hour,
      a.minute,
      a.second,
      a.millisecond,
    );
    final DateTime inicio, antes, corte;
    switch (periodo) {
      case Periodo.semana:
        inicio = lunesDe(ahoraMs);
        antes = DateTime(inicio.year, inicio.month, inicio.day - 7);
        corte = mismaHora(a.month, a.day - 7);
      case Periodo.mes:
        inicio = DateTime(a.year, a.month);
        antes = DateTime(a.year, a.month - 1);
        corte = mismaHora(a.month - 1, a.day);
    }
    final inicioMs = inicio.millisecondsSinceEpoch;
    final corteMs = corte.millisecondsSinceEpoch + 1;
    return Tramos(
      desde: inicioMs,
      hasta: ahoraMs + 1,
      antesDesde: antes.millisecondsSinceEpoch,
      antesHasta: corteMs < inicioMs ? corteMs : inicioMs,
    );
  }
}

/// El lunes de esta semana a las 0:00, hora del teléfono.
DateTime lunesDe(int ahoraMs) {
  final a = DateTime.fromMillisecondsSinceEpoch(ahoraMs);
  return DateTime(a.year, a.month, a.day - (a.weekday - DateTime.monday));
}

/// Las 0:00 de hace [dias] días, hora del teléfono.
int _haceDias(int ahoraMs, int dias) {
  final a = DateTime.fromMillisecondsSinceEpoch(ahoraMs);
  return DateTime(a.year, a.month, a.day - dias).millisecondsSinceEpoch;
}

/// Por qué no se puede comparar con el período anterior.
enum SinComparar { pocosDias, anteriorIncompleto }

class Vendido {
  const Vendido(this.producto, this.cantidad);
  final ProductoVista producto;
  final int cantidad;
}

/// Lo que muestra «Cómo va la tienda». Calculado cada vez, nunca guardado (regla 6).
class ComoVa {
  const ComoVa({
    required this.totalCentavos,
    required this.anteriorCentavos,
    required this.sinComparar,
    required this.masVendidos,
    required this.noVendidos,
  });

  /// Ventas y fiado. Sin «Para la casa» ni lo anulado. El monto suelto sí suma.
  final int totalCentavos;

  /// Lo mismo, en el mismo tramo del período anterior. NULL = no se compara ([sinComparar]).
  final int? anteriorCentavos;
  final SinComparar? sinComparar;

  /// Positivo = se vendió más que antes.
  int? get diferenciaCentavos =>
      anteriorCentavos == null ? null : totalCentavos - anteriorCentavos!;

  /// Los más vendidos por cantidad. «Varios» no entra.
  final List<Vendido> masVendidos;

  /// Productos que hoy se venden y que no salieron en el período.
  final List<ProductoVista> noVendidos;
}

/// Cuánto queda de un producto y cuánto había la última vez que se contó o llegó.
class NivelStock {
  const NivelStock({this.queda, this.habia, this.contadoEn});

  static const sinContar = NivelStock();

  /// NULL = sin contar: se muestra «?», nunca 0 (regla 4).
  /// Negativo = salió más de lo contado: hay que contar de nuevo.
  final int? queda;

  /// Lo que había en el último conteo o llegada, el más nuevo.
  final int? habia;

  /// Fecha del último conteo, en ms.
  final int? contadoEn;

  bool get contarDeNuevo => queda != null && queda! < 0;

  /// Hay un número en el que se puede creer.
  bool get conocido => queda != null && queda! >= 0;

  /// Queda el 25 % o menos.
  bool get poco => conocido && queda! * 4 <= habia!;

  /// Parte del anillo que se pinta, de 0 a 1.
  /// Después de [habia] solo hubo salidas, así que nunca es menos que [queda].
  double get fraccion => conocido && queda! > 0 ? queda! / habia! : 0;
}

/// Un renglón de «Qué comprar». Solo aconseja.
class Consejo {
  const Consejo({
    required this.producto,
    required this.nivel,
    required this.vendidasSemana,
    required this.vendidas14,
    required this.alcanzaDias,
  });
  final ProductoVista producto;
  final NivelStock nivel;

  /// Vendidas (con fiado, sin «Para la casa») de lunes a hoy y en los últimos 14 días.
  final int vendidasSemana, vendidas14;

  /// Días enteros que dura lo que queda. NULL = sin contar o hay que contar de nuevo.
  final int? alcanzaDias;
}

class _Salida {
  const _Salida(this.todas, this.vendidas, this.semana);

  /// [todas] cuenta también lo consumido en casa.
  final int todas, vendidas, semana;
}

/// Preguntas sobre lo vendido y lo que queda. Solo lee: no escribe ni guarda totales.
class Estadisticas {
  Estadisticas(this._libro, {int Function()? reloj})
    : _reloj = reloj ?? (() => DateTime.now().millisecondsSinceEpoch);

  final Libro _libro;
  final int Function() _reloj;

  /// Días de historia que hacen falta para comparar y para calcular un promedio.
  static const diasMinimos = 7;

  /// Días que se miran para aconsejar, contando hoy.
  static const diasDeConsejo = 14;

  static const _vigentes = {EstadoProducto.activo, EstadoProducto.pendienteVerificar};

  // Ventas con fecha segura (regla 8) entre dos momentos. La vista ya deja afuera lo anulado.
  static const _desdeVentas =
      'FROM movimientos_vigentes v JOIN movimientos m ON m.id = v.id '
      'WHERE m.revisar_fecha = 0 ';

  /// Días anotados, del primero con una salida hasta hoy, los dos incluidos. 0 = todavía nada.
  Future<int> diasConHistoria() async => _diasDesde(await _primeraSalida());

  int _diasDesde(int? primera) {
    if (primera == null) return 0;
    final p = DateTime.fromMillisecondsSinceEpoch(primera);
    final h = DateTime.fromMillisecondsSinceEpoch(_reloj());
    // En UTC todos los días duran 24 horas: así un cambio de hora no corre la cuenta.
    final dias =
        DateTime.utc(
          h.year,
          h.month,
          h.day,
        ).difference(DateTime.utc(p.year, p.month, p.day)).inDays +
        1;
    return dias < 0 ? 0 : dias;
  }

  Future<int?> _primeraSalida() async {
    final f = await _libro.db
        .customSelect(
          'SELECT min(v.fecha) AS primera $_desdeVentas'
          "AND v.tipo IN ('venta', 'fiado', 'consumo_propio')",
          readsFrom: {_libro.db.movimientos},
        )
        .getSingle();
    return f.read<int?>('primera');
  }

  Future<int> _vendidoEntre(int desde, int hasta) async {
    final f = await _libro.db
        .customSelect(
          'SELECT coalesce(sum(v.monto_centavos), 0) AS total $_desdeVentas'
          "AND v.tipo IN ('venta', 'fiado') AND v.fecha >= ? AND v.fecha < ?",
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {_libro.db.movimientos},
        )
        .getSingle();
    return f.read<int>('total');
  }

  Future<ComoVa> comoVa(Periodo periodo, {int limite = 5}) async {
    final t = Tramos.de(periodo, _reloj());
    final primera = await _primeraSalida();
    final total = await _vendidoEntre(t.desde, t.hasta);

    // Si el período anterior empezó antes que la historia, compararlo engaña:
    // parecería que se vendió mucho más.
    final sinComparar = _diasDesde(primera) < diasMinimos
        ? SinComparar.pocosDias
        : _haceDias(primera!, 0) > t.antesDesde
        ? SinComparar.anteriorIncompleto
        : null;
    final anterior = sinComparar == null
        ? await _vendidoEntre(t.antesDesde, t.antesHasta)
        : null;

    final filas = await _libro.db
        .customSelect(
          'SELECT v.producto_id AS id, sum(v.cantidad) AS n $_desdeVentas'
          "AND v.tipo IN ('venta', 'fiado') AND v.fecha >= ? AND v.fecha < ? "
          'GROUP BY v.producto_id '
          'ORDER BY n DESC, sum(v.monto_centavos) DESC, v.producto_id',
          variables: [Variable.withInt(t.desde), Variable.withInt(t.hasta)],
          readsFrom: {_libro.db.movimientos},
        )
        .get();
    final cantidades = {
      for (final f in filas) f.read<String>('id'): f.read<int>('n'),
    };
    // Con todos los estados: lo que se vendió, se vendió, aunque hoy ya no se venda.
    // `buscarProductos` nunca trae «Varios».
    final productos = await _libro.buscarProductos(
      '',
      estados: EstadoProducto.values.toSet(),
    );
    final porId = {for (final p in productos) p.id: p};
    return ComoVa(
      totalCentavos: total,
      anteriorCentavos: anterior,
      sinComparar: sinComparar,
      masVendidos: [
        for (final e in cantidades.entries)
          if (porId[e.key] != null) Vendido(porId[e.key]!, e.value),
      ].take(limite).toList(),
      noVendidos: [
        for (final p in productos)
          if (_vigentes.contains(p.estado) && !cantidades.containsKey(p.id)) p,
      ],
    );
  }

  /// Lo que queda de cada producto contado alguna vez. El que no está en el mapa: sin contar.
  /// Da lo mismo que `Libro.stock`, pero de una sola lectura para todos.
  Future<Map<String, NivelStock>> niveles({String? soloProducto}) async {
    final filas = await _libro.db
        .customSelect(
          'WITH ordenados AS ('
          ' SELECT producto_id, cantidad, fecha, row_number() OVER ('
          '  PARTITION BY producto_id ORDER BY fecha DESC, creado_en DESC, rowid DESC) AS puesto'
          ' FROM conteos WHERE ?1 IS NULL OR producto_id = ?1'
          '), ultimo AS (SELECT * FROM ordenados WHERE puesto = 1), '
          // Lo que entró y salió después del conteo (misma fecha = ya estaba contado).
          'despues AS ('
          ' SELECT v.producto_id, v.fecha, v.tipo, '
          "  CASE WHEN v.tipo = 'compra' THEN v.cantidad ELSE -v.cantidad END AS cambio"
          ' FROM movimientos_vigentes v JOIN ultimo u ON u.producto_id = v.producto_id'
          ' WHERE v.cantidad IS NOT NULL AND v.fecha > u.fecha'
          "  AND v.tipo IN ('compra', 'venta', 'fiado', 'consumo_propio')"
          '), llegada AS ('
          " SELECT producto_id, max(fecha) AS fecha FROM despues WHERE tipo = 'compra'"
          ' GROUP BY producto_id'
          ') SELECT u.producto_id AS id, u.fecha AS contado_en, '
          'u.cantidad + coalesce(sum(d.cambio), 0) AS queda, '
          // Sin llegadas, nada cumple la condición y queda la cantidad contada.
          'u.cantidad + coalesce(sum(CASE WHEN d.fecha <= l.fecha THEN d.cambio END), 0) AS habia '
          'FROM ultimo u LEFT JOIN despues d ON d.producto_id = u.producto_id '
          'LEFT JOIN llegada l ON l.producto_id = u.producto_id '
          'GROUP BY u.producto_id, u.cantidad, u.fecha',
          variables: [Variable<String>(soloProducto)],
          readsFrom: {_libro.db.conteos, _libro.db.movimientos},
        )
        .get();
    return {
      for (final f in filas)
        f.read<String>('id'): NivelStock(
          queda: f.read<int>('queda'),
          habia: f.read<int>('habia'),
          contadoEn: f.read<int>('contado_en'),
        ),
    };
  }

  Future<NivelStock> nivel(String productoId) async =>
      (await niveles(soloProducto: productoId))[productoId] ??
      NivelStock.sinContar;

  /// Lo que salió en los últimos 14 días, por producto.
  Future<Map<String, _Salida>> _salidas() async {
    final ahora = _reloj();
    final filas = await _libro.db
        .customSelect(
          'SELECT v.producto_id AS id, sum(v.cantidad) AS todas, '
          "sum(CASE WHEN v.tipo <> 'consumo_propio' THEN v.cantidad ELSE 0 END) AS vendidas, "
          "sum(CASE WHEN v.tipo <> 'consumo_propio' AND v.fecha >= ?1 THEN v.cantidad ELSE 0 END) AS semana "
          '$_desdeVentas'
          "AND v.tipo IN ('venta', 'fiado', 'consumo_propio') "
          'AND v.fecha >= ?2 AND v.fecha <= ?3 GROUP BY v.producto_id',
          variables: [
            Variable.withInt(lunesDe(ahora).millisecondsSinceEpoch),
            Variable.withInt(_haceDias(ahora, diasDeConsejo - 1)),
            Variable.withInt(ahora),
          ],
          readsFrom: {_libro.db.movimientos},
        )
        .get();
    return {
      for (final f in filas)
        f.read<String>('id'): _Salida(
          f.read<int>('todas'),
          f.read<int>('vendidas'),
          f.read<int>('semana'),
        ),
    };
  }

  /// «Qué comprar»: lo que salió en los últimos 14 días, primero lo que se acaba antes.
  ///
  /// De lo que está sin contar no se sabe cuándo se acaba: va después de lo que se acaba en
  /// menos de una semana y antes de lo que alcanza para más, de más a menos vendido.
  Future<List<Consejo>> queComprar() async {
    final salidas = await _salidas();
    if (salidas.isEmpty) return const [];
    final dias = (await diasConHistoria()).clamp(diasMinimos, diasDeConsejo);
    final stock = await niveles();
    final lista = <Consejo>[];
    for (final p in await _libro.buscarProductos('', estados: _vigentes)) {
      final s = salidas[p.id];
      if (s == null) continue;
      final n = stock[p.id] ?? NivelStock.sinContar;
      // Sin contar y solo consumido en casa: no hay nada que aconsejar.
      if (!n.conocido && s.vendidas == 0) continue;
      lista.add(
        Consejo(
          producto: p,
          nivel: n,
          vendidasSemana: s.semana,
          vendidas14: s.vendidas,
          // queda / (salieron / días), en enteros. `todas` nunca es 0: cada salida es de 1 o más.
          alcanzaDias: n.conocido ? n.queda! * dias ~/ s.todas : null,
        ),
      );
    }
    int grupo(Consejo c) => c.alcanzaDias == null
        ? 1
        : c.alcanzaDias! < 7
        ? 0
        : 2;
    final orden = {for (final (i, c) in lista.indexed) c: i};
    lista.sort((a, b) {
      var r = grupo(a).compareTo(grupo(b));
      if (r != 0) return r;
      if (a.alcanzaDias != null) r = a.alcanzaDias!.compareTo(b.alcanzaDias!);
      if (r != 0) return r;
      r = b.vendidas14.compareTo(a.vendidas14);
      return r != 0 ? r : orden[a]!.compareTo(orden[b]!);
    });
    return lista;
  }

  /// Los más vendidos de los últimos 14 días que no se contaron en 7 días.
  Future<List<ProductoVista>> porContar({int limite = 5}) async {
    final salidas = await _salidas();
    final stock = await niveles();
    // Contado el lunes pasado a cualquier hora: este lunes ya toca de nuevo.
    final reciente = _haceDias(_reloj(), diasMinimos - 1);
    final lista = [
      for (final p in await _libro.buscarProductos('', estados: _vigentes))
        if ((salidas[p.id]?.vendidas ?? 0) > 0 &&
            (stock[p.id]?.contadoEn ?? 0) < reciente)
          p,
    ];
    final orden = {for (final (i, p) in lista.indexed) p.id: i};
    lista.sort((a, b) {
      final r = salidas[b.id]!.vendidas.compareTo(salidas[a.id]!.vendidas);
      return r != 0 ? r : orden[a.id]!.compareTo(orden[b.id]!);
    });
    return lista.take(limite).toList();
  }

  /// Los que Inicio ofrece contar. Vacío = no ofrecer.
  /// En los primeros días se espera a tener 5: contar uno solo porque fue la primera venta
  /// no le sirve a nadie.
  Future<List<ProductoVista>> paraOfrecer({int cuantos = 5}) async {
    final lista = await porContar(limite: cuantos);
    if (lista.length == cuantos) return lista;
    return await diasConHistoria() >= diasMinimos ? lista : const [];
  }
}
