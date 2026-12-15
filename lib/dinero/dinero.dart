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
