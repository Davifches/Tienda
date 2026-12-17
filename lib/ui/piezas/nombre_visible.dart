/// Nombre para mostrar. Quita solo los paréntesis del final que dicen
/// «por confirmar» o traen una pregunta «¿…?». «(2 L)» se queda.
/// No escribe en la base: si dos quedan iguales, no se fusionan.
String nombreVisible(String nombre) {
  var s = nombre.trimRight();
  final cierre = RegExp(r'\s*\(([^()]*)\)\s*$');
  while (true) {
    final m = cierre.firstMatch(s);
    if (m == null) break;
    final dentro = m.group(1)!;
    final frase = dentro.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final confirmar = frase == 'por confirmar';
    final pregunta = dentro.contains('¿') && dentro.contains('?');
    if (!confirmar && !pregunta) break;
    s = s.substring(0, m.start).trimRight();
  }
  return s;
}
