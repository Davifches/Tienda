/// Qué billetes y monedas hay (más o menos) en la caja, y con cuáles dar el vuelto.
///
/// Todo en centavos enteros. No se guarda: se vuelve a calcular desde el último conteo por billetes.
/// Lo que suma la plata es exacto; con QUÉ billete pagaron es lo más probable. Por eso la pantalla
/// dice «más o menos», y contar la caja lo pone al día.
library;

import 'dinero.dart';

/// Debajo de esto, la caja está baja (provisional, D-63).
const cajaBajaCentavos = 5000;

/// Debajo de esto en monedas y billetes de 10, queda poco cambio (provisional, D-63).
const pocoCambioCentavos = 2000;

Map<int, int> _limpio(Map<int, int> m) => {
  for (final d in denominaciones)
    if ((m[d] ?? 0) > 0) d: m[d]!,
};

/// Suma de unos billetes y monedas.
int sumaPiezas(Map<int, int> piezas) =>
    piezas.entries.fold(0, (s, e) => s + e.key * e.value);

/// Junta dos montones.
Map<int, int> juntar(Map<int, int> a, Map<int, int> b) => _limpio({
  for (final d in denominaciones) d: (a[d] ?? 0) + (b[d] ?? 0),
});

/// Lo más probable para un monto: pocos billetes, de mayor a menor. Lo que no llega a 0,10 no entra.
Map<int, int> piezasProbables(int centavos) =>
    repartoVuelto(centavos - centavos % 10) ?? const {};

/// Con qué billetes pagó: lo primero que dio y, si después dio más, eso aparte (100 y 3).
Map<int, int> piezasDelPago(int primero, int ultimo) => ultimo > primero
    ? juntar(piezasProbables(primero), piezasProbables(ultimo - primero))
    : piezasProbables(ultimo);

/// Cómo dar [centavos] justos usando solo lo que [hay], con la menor cantidad de piezas.
/// NULL = con eso no se puede.
Map<int, int>? darCon(int centavos, Map<int, int> hay) {
  if (centavos < 0) {
    throw ArgumentError.value(centavos, 'centavos', 'no puede ser negativo');
  }
  if (centavos == 0) return const {};
  if (centavos % 10 != 0 || sumaPiezas(hay) < centavos) return null;
  final meta = centavos ~/ 10;
  const nunca = 1 << 30;
  final mejor = List.filled(meta + 1, nunca)..[0] = 0;
  final ds = [
    for (final d in denominaciones)
      if (d <= centavos && (hay[d] ?? 0) > 0) d,
  ];
  // usadas[i][v] = cuántas piezas de la denominación i se usaron para llegar a v.
  final usadas = <List<int>>[];
  for (final d in ds) {
    final paso = d ~/ 10, tope = hay[d]!;
    final n = List.filled(meta + 1, 0);
    final antes = List.of(mejor);
    for (var resto = 0; resto < paso && resto <= meta; resto++) {
      // Ventana que se desliza: el mínimo de antes[i] + (j − i), con j − i ≤ tope.
      int valor(int i) => antes[resto + i * paso] - i;
      final cola = <int>[];
      var cabeza = 0;
      for (var j = 0, v = resto; v <= meta; j++, v += paso) {
        if (antes[v] < nunca) {
          while (cola.length > cabeza && valor(cola.last) > valor(j)) {
            cola.removeLast();
          }
          cola.add(j);
        }
        while (cola.length > cabeza && cola[cabeza] < j - tope) {
          cabeza++;
        }
        if (cola.length > cabeza) {
          final i = cola[cabeza];
          mejor[v] = valor(i) + j;
          n[v] = j - i;
        }
      }
    }
    usadas.add(n);
  }
  if (mejor[meta] >= nunca) return null;
  final r = <int, int>{};
  var v = meta;
  for (var i = ds.length - 1; i >= 0; i--) {
    final k = usadas[i][v];
    if (k > 0) r[ds[i]] = k;
    v -= k * (ds[i] ~/ 10);
  }
  return _limpio(r);
}

/// Una forma de resolver el vuelto pidiéndole más al cliente: «pedile 3 y dale 50».
typedef IdeaVuelto = ({int pedir, int vuelto, Map<int, int> piezas});

/// Lo mismo que [vueltoMasFacil], pero solo con lo que la caja puede dar. [hay] = la caja ANTES de que pague.
/// Si el vuelto justo no se puede dar, ofrece cualquier pedido que sí lo resuelva.
List<IdeaVuelto> vueltoFacilConCaja(
  int totalCentavos,
  int pagoCentavos,
  Map<int, int> hay, {
  int cuantas = 2,
}) {
  final cambio = vuelto(totalCentavos, pagoCentavos);
  if (cambio == 0) return const [];
  final con = juntar(hay, piezasProbables(pagoCentavos));
  int cuenta(Map<int, int> m) => m.values.fold(0, (s, n) => s + n);
  final directo = darCon(cambio, con);
  final ideas = <int, IdeaVuelto>{};
  for (final redondo in const [50, 100, 200, 500, 1000, 2000, 5000, 10000]) {
    final nuevo = (cambio ~/ redondo + 1) * redondo;
    final pedir = nuevo - cambio;
    if (pedir >= totalCentavos || pedir % 10 != 0) continue;
    final pedido = piezasProbables(pedir);
    if (cuenta(pedido) > 3) continue;
    final piezas = darCon(nuevo, juntar(con, pedido));
    if (piezas == null) continue;
    if (directo != null && cuenta(piezas) >= cuenta(directo)) continue;
    // No sirve pedirle una moneda para devolverle esa misma.
    if (pedido.keys.any(piezas.containsKey)) continue;
    ideas[nuevo] = (pedir: pedir, vuelto: nuevo, piezas: piezas);
  }
  final lista = ideas.values.toList()
    ..sort((a, b) {
      final c = cuenta(a.piezas).compareTo(cuenta(b.piezas));
      return c != 0 ? c : a.pedir.compareTo(b.pedir);
    });
  return lista.take(cuantas).toList();
}

/// La caja estimada. [piezas] + [suelto] suma siempre lo mismo que «Ahora debería haber».
class Cajon {
  Cajon(Map<int, int> piezas, {this.suelto = 0}) : piezas = _limpio(piezas);

  final Map<int, int> piezas;

  /// Centavos que no llegan a una moneda de 0,10 (precios como 4,35).
  final int suelto;

  int get total => sumaPiezas(piezas) + suelto;

  /// Plata para dar cambio: monedas y billetes de 10.
  int get cambio => piezas.entries
      .where((e) => e.key <= 1000)
      .fold(0, (s, e) => s + e.key * e.value);

  static Cajon _con(Map<int, int> p, int s) => s >= 10
      ? Cajon(juntar(p, piezasProbables(s)), suelto: s % 10)
      : Cajon(p, suelto: s);

  Cajon entra(int centavos, [Map<int, int>? con]) {
    final p = con ?? piezasProbables(centavos);
    return _con(juntar(piezas, p), suelto + centavos - sumaPiezas(p));
  }

  /// Sale [centavos]; [con] = con qué billetes, si se sabe. Si no hay justo, se supone que lo cambió (sale uno
  /// grande y vuelve la diferencia). NULL = salió más de lo que había: ya no se sabe qué queda.
  Cajon? sale(int centavos, [Map<int, int>? con]) {
    if (centavos == 0) return this;
    if (centavos > total) return null;
    final quedan = Map.of(piezas);
    if (con != null) {
      var falta = 0;
      for (final e in con.entries) {
        final n = quedan[e.key] ?? 0;
        final saca = n < e.value ? n : e.value;
        quedan[e.key] = n - saca;
        falta += (e.value - saca) * e.key;
      }
      return Cajon(quedan, suelto: suelto).sale(falta);
    }
    var s = suelto - centavos % 10;
    var m = centavos - centavos % 10;
    if (s < 0) {
      s += 10;
      m += 10;
    }
    final justo = darCon(m, piezas);
    if (justo != null) {
      justo.forEach((d, n) => quedan[d] = quedan[d]! - n);
      return _con(quedan, s);
    }
    var resto = m;
    for (final d in denominaciones) {
      final n = quedan[d] ?? 0;
      final saca = resto ~/ d < n ? resto ~/ d : n;
      if (saca > 0) quedan[d] = n - saca;
      resto -= saca * d;
    }
    // Lo que queda es todo más grande que el resto: se rompe el más chico.
    for (final d in denominaciones.reversed) {
      if ((quedan[d] ?? 0) == 0) continue;
      quedan[d] = quedan[d]! - 1;
      return _con(juntar(quedan, piezasProbables(d - resto)), s);
    }
    return null;
  }
}
