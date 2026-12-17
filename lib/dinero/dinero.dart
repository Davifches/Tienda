/// Dinero de la tienda: siempre `int` en centavos de boliviano (regla 5, D-02).
///
/// Nunca se usa `double`. El texto que escribe la abuela se convierte una
/// sola vez, acá, con aritmética de texto y enteros.
library;

/// Error de un monto que no se puede leer sin adivinar.
class MontoInvalido implements Exception {
  MontoInvalido(this.texto, this.motivo);
  final String texto;
  final String motivo;
  @override
  String toString() => 'Monto inválido "$texto": $motivo';
}

/// Convierte lo que escribe la persona ("4", "4,5", "4.35", "Bs 12,50") en centavos.
///
/// - Acepta coma o punto como separador decimal (uno solo).
/// - Máximo 2 decimales: "1.234" podría ser mil, así que avisa en vez de adivinar.
/// - No acepta negativos, separadores de miles ni texto raro.
/// Como el dato ya entra exacto en centavos, no hay redondeo (regla 5: a lo sumo una vez, al entrar).
int centavosDesdeTexto(String texto) {
  var s = texto.trim();
  final minus = s.toLowerCase();
  if (minus.startsWith('bs.')) {
    s = s.substring(3).trim();
  } else if (minus.startsWith('bs')) {
    s = s.substring(2).trim();
  }
  if (s.isEmpty) throw MontoInvalido(texto, 'está vacío');
  if (!RegExp(r'^[0-9]+([.,][0-9]*)?$|^[.,][0-9]+$').hasMatch(s)) {
    throw MontoInvalido(texto, 'solo números y una coma o punto');
  }
  final partes = s.split(RegExp('[.,]'));
  final enteros = partes[0].isEmpty ? '0' : partes[0];
  var decimales = partes.length > 1 ? partes[1] : '';
  if (enteros.length > 9) throw MontoInvalido(texto, 'número demasiado grande');

  if (decimales.length > 2) {
    // "1.234" puede ser mil doscientos o uno con veintitrés: no se adivina (regla 10).
    throw MontoInvalido(
      texto,
      'más de 2 decimales: ¿son miles? escribilo sin punto',
    );
  }
  decimales = decimales.padRight(2, '0');
  return int.parse(enteros) * 100 + int.parse(decimales);
}

/// Muestra centavos como "Bs 4,35" (coma decimal, como se escribe en Bolivia).
String textoDesdeCentavos(int centavos) {
  final signo = centavos < 0 ? '-' : '';
  final abs = centavos.abs();
  final bs = abs ~/ 100;
  final cts = (abs % 100).toString().padLeft(2, '0');
  return '${signo}Bs $bs,$cts';
}

/// Monto de una línea: precio unitario por cantidad, en enteros.
int montoLinea(int precioUnitarioCentavos, int cantidad) {
  if (precioUnitarioCentavos < 0) {
    throw ArgumentError.value(
      precioUnitarioCentavos,
      'precio',
      'no puede ser negativo',
    );
  }
  if (cantidad <= 0) {
    throw ArgumentError.value(
      cantidad,
      'cantidad',
      'tiene que ser mayor que cero',
    );
  }
  return precioUnitarioCentavos * cantidad;
}

/// Billetes y monedas de Bolivia para dar vuelto, en centavos, de mayor a menor.
const denominaciones = [
  20000, 10000, 5000, 2000, 1000, 500, 200, 100, 50, 20, 10, //
];

/// Vuelto = lo que pagó menos el total. Si pagó de menos, avisa (nunca devuelve negativo).
int vuelto(int totalCentavos, int pagoCentavos) {
  if (totalCentavos < 0 || pagoCentavos < 0) {
    throw ArgumentError('Los montos no pueden ser negativos.');
  }
  if (pagoCentavos < totalCentavos) {
    throw ArgumentError.value(
      pagoCentavos,
      'pago',
      'es menos que el total (faltan ${totalCentavos - pagoCentavos} centavos)',
    );
  }
  return pagoCentavos - totalCentavos;
}

/// Reparto del vuelto en billetes y monedas (denominación → cantidad), de mayor a menor.
/// NULL si no se puede dar exacto (la moneda más chica es de 0,10): entonces se muestra solo el monto.
Map<int, int>? repartoVuelto(int vueltoCentavos) {
  if (vueltoCentavos < 0) {
    throw ArgumentError.value(vueltoCentavos, 'vuelto', 'no puede ser negativo');
  }
  var resto = vueltoCentavos;
  final reparto = <int, int>{};
  for (final d in denominaciones) {
    final n = resto ~/ d;
    if (n > 0) reparto[d] = n;
    resto -= n * d;
  }
  return resto == 0 ? reparto : null;
}

int _piezas(int centavos) => repartoVuelto(centavos)?.values.fold<int>(0, (s, n) => s + n) ?? 1 << 30;

/// Qué pedirle al cliente para dar un vuelto más fácil. Ej.: cuesta 53 y dio 100 → pedile 3 y dale 50.
/// Solo si el vuelto queda con menos billetes o monedas, pidiendo hasta 3 y menos de lo que cuesta.
/// Devuelve hasta [cuantas], la más fácil primero. Es solo una ayuda: no cambia ningún monto sola.
List<({int pedir, int vuelto})> vueltoMasFacil(int totalCentavos, int pagoCentavos, {int cuantas = 2}) {
  final cambio = vuelto(totalCentavos, pagoCentavos);
  if (cambio == 0) return const [];
  final ideas = <int, ({int pedir, int vuelto})>{};
  for (final redondo in const [100, 500, 1000, 2000, 5000, 10000]) {
    final nuevo = (cambio ~/ redondo + 1) * redondo;
    final pedir = nuevo - cambio;
    if (pedir >= totalCentavos || _piezas(pedir) > 3) continue;
    if (_piezas(nuevo) >= _piezas(cambio)) continue;
    ideas[nuevo] = (pedir: pedir, vuelto: nuevo);
  }
  final lista = ideas.values.toList()
    ..sort((a, b) {
      final c = _piezas(a.vuelto).compareTo(_piezas(b.vuelto));
      return c != 0 ? c : a.pedir.compareTo(b.pedir);
    });
  return lista.take(cuantas).toList();
}

/// Compara la plata contada con la que debería haber: >0 sobra, <0 falta, 0 está justo.
int diferenciaCaja({required int contado, required int esperado}) =>
    contado - esperado;
