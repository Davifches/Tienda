import 'dart:io';

import 'base_datos.dart';

/// Copia completa de la base a un archivo (F13, parte «exportar»).
///
/// Usa `VACUUM INTO`: SQLite escribe una copia coherente aunque la app esté abierta.
/// El nombre lleva fecha y hora, así nunca se pisa un respaldo anterior.
Future<File> exportarRespaldo(
  BaseDatos db,
  Directory carpeta, {
  DateTime? ahora,
}) async {
  final t = (ahora ?? DateTime.now()).toLocal();
  String dos(int n) => n.toString().padLeft(2, '0');
  final nombre =
      'tienda-respaldo-${t.year}-${dos(t.month)}-${dos(t.day)}_${dos(t.hour)}${dos(t.minute)}${dos(t.second)}.sqlite';
  final destino = File('${carpeta.path}${Platform.pathSeparator}$nombre');
  if (await destino.exists()) {
    throw StateError('Ya existe un respaldo con ese nombre: $nombre');
  }
  // La ruta la arma la app (no viene de la persona); igual se escapan las comillas.
  final ruta = destino.path.replaceAll("'", "''");
  await db.customStatement("VACUUM INTO '$ruta'");
  return destino;
}
