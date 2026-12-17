final _duda = RegExp(
  r'\s*\((?:[^()]*por confirmar\s*|[^()]*¿[^()]*\?[^()]*)\)',
  caseSensitive: false,
);

/// Nombre para mostrar. Quita los paréntesis de duda («por confirmar», «nombre por confirmar»,
/// «¿…?»), estén al final o en el medio. Los demás, como «(2 L)», se quedan.
/// No escribe en la base: si dos quedan iguales, no se fusionan.
String nombreVisible(String nombre) {
  final s = nombre.replaceAll(_duda, '').trim();
  return s.isEmpty ? nombre.trim() : s;
}
