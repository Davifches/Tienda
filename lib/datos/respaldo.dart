import 'dart:io';

import 'package:drift/native.dart';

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

/// El archivo elegido no es un respaldo de la tienda (o está dañado).
class RespaldoInvalido implements Exception {
  RespaldoInvalido(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// Respaldos que hay en [carpeta] (los que hace [exportarRespaldo]), del más nuevo al más viejo.
Future<List<File>> listarRespaldos(Directory carpeta) async {
  // Lectura corta y sincrónica: unos pocos archivos.
  if (!carpeta.existsSync()) return [];
  final nombres = <File>[];
  for (final e in carpeta.listSync()) {
    if (e is! File) continue;
    final n = e.uri.pathSegments.last;
    if (n.startsWith('tienda-respaldo-') && n.endsWith('.sqlite')) {
      nombres.add(e);
    }
  }
  // El nombre lleva fecha y hora ordenables: de más nuevo a más viejo.
  nombres.sort(
    (a, b) => b.uri.pathSegments.last.compareTo(a.uri.pathSegments.last),
  );
  return nombres;
}

/// Reemplaza la base local ([destino]) por la copia [respaldo] (F13, parte «restaurar»).
///
/// - Primero revisa una copia de trabajo: tiene que ser una base de la tienda sana.
///   Si no lo es, no se toca nada y se avisa con [RespaldoInvalido].
/// - Después cierra [actual] (nadie más debe usarla) y pone la copia en su lugar.
///   La base de antes queda guardada como `<destino>.antes`, por si hubo un error.
/// - Quien llama tiene que volver a abrir la base (en la app: `ref.invalidate(baseDatosProvider)`).
Future<void> restaurarRespaldo(
  BaseDatos actual,
  File respaldo,
  File destino,
) async {
  if (!await respaldo.exists()) {
    throw RespaldoInvalido('No encuentro ese archivo de respaldo.');
  }
  final trabajo = File('${destino.path}.restaurando');
  if (await trabajo.exists()) await trabajo.delete();
  await respaldo.copy(trabajo.path);

  final versionBuscada = actual.schemaVersion;
  final prueba = BaseDatos(
    NativeDatabase(
      trabajo,
      setup: (raw) {
        // Se mira antes de que Drift cree o migre nada: un archivo vacío no es un respaldo.
        final v = raw.userVersion;
        if (v < 1 || v > versionBuscada) {
          throw RespaldoInvalido(
            'Este archivo no es un respaldo de la tienda.',
          );
        }
      },
    ),
  );
  try {
    final r = await prueba.customSelect('PRAGMA integrity_check').get();
    if (r.length != 1 || r.first.read<String>('integrity_check') != 'ok') {
      throw RespaldoInvalido('El respaldo está dañado.');
    }
    for (final tabla in [
      'movimientos',
      'cuentas',
      'productos',
      'precios',
      'formas_pago',
    ]) {
      await prueba.customSelect('SELECT count(*) FROM $tabla').get();
    }
  } on RespaldoInvalido {
    await _cerrarYBorrar(prueba, trabajo);
    rethrow;
  } catch (_) {
    await _cerrarYBorrar(prueba, trabajo);
    throw RespaldoInvalido('Este archivo no es un respaldo de la tienda.');
  }
  await prueba.close();

  await actual.close();
  for (final sufijo in ['-wal', '-shm']) {
    final f = File('${destino.path}$sufijo');
    if (await f.exists()) await f.delete();
  }
  final antes = File('${destino.path}.antes');
  if (await destino.exists()) {
    if (await antes.exists()) await antes.delete();
    await destino.rename(antes.path);
  }
  await trabajo.rename(destino.path);
}

Future<void> _cerrarYBorrar(BaseDatos db, File f) async {
  try {
    await db.close();
  } catch (_) {}
  for (final s in ['', '-wal', '-shm']) {
    final x = File('${f.path}$s');
    if (await x.exists()) await x.delete();
  }
}
