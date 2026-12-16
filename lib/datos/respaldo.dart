import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' show min;

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';

import 'base_datos.dart';

// La «copia» de la tienda (F13). En el código quedan los nombres viejos («respaldo»);
// en pantalla siempre se dice «copia».
//
// Archivos de una copia, según quién la hizo:
// - tienda-copia-*.zip     a mano: base + fotos que sacó la abuela. Es la que se manda afuera.
// - tienda-auto-*.sqlite   automática, una por día (solo la base; las fotos ya están acá).
// - tienda-antes-*.sqlite  lo que había justo antes de restaurar.
// - tienda-respaldo-*.sqlite  las copias viejas, que se siguen pudiendo restaurar.

const _baseEnZip = 'tienda.sqlite';
const _fechaEnZip = 'copia.json';
const _fotosEnZip = 'fotos/';
const automaticasQueSeGuardan = 14;

// Topes para que un archivo roto o armado a propósito no llene el teléfono.
const _maxBase = 500 * 1024 * 1024;
const _maxFoto = 30 * 1024 * 1024;
const _maxFotos = 1024 * 1024 * 1024;
const _maxEntradas = 20000;

String _dos(int n) => n.toString().padLeft(2, '0');

String _sello(DateTime t) =>
    '${t.year}-${_dos(t.month)}-${_dos(t.day)}_${_dos(t.hour)}${_dos(t.minute)}${_dos(t.second)}';

File _en(Directory d, String nombre) =>
    File('${d.path}${Platform.pathSeparator}$nombre');

String _nombreDe(String ruta) => ruta.split(RegExp(r'[/\\]')).last;

/// Un nombre de archivo suelto, sin nada que pueda salir de la carpeta.
bool _nombreSeguro(String n) =>
    n.isNotEmpty && n != '.' && n != '..' && !RegExp(r'[/\\:\x00]').hasMatch(n);

/// No se pudo hacer la copia. El mensaje es para mostrarlo tal cual.
class CopiaFallo implements Exception {
  CopiaFallo(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

/// El archivo elegido no es una copia de la tienda (o está dañado).
class RespaldoInvalido implements Exception {
  RespaldoInvalido(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}

bool _sinEspacio(Object e) =>
    (e is FileSystemException &&
        (e.osError?.errorCode == 28 || e.osError?.errorCode == 112)) ||
    e.toString().contains('database or disk is full') ||
    e.toString().contains('No space left');

CopiaFallo _fallo(Object e) => CopiaFallo(
  _sinEspacio(e)
      ? 'No hay espacio en el teléfono. Borrá fotos o videos y probá de nuevo.'
      : 'No se pudo hacer la copia. Probá de nuevo.',
);

Future<void> _borrar(File f) async {
  try {
    if (await f.exists()) await f.delete();
  } catch (_) {}
}

/// `VACUUM INTO`: SQLite escribe una copia coherente aunque la app esté abierta.
/// Se escribe en `.parcial` y recién al final toma su nombre: nunca queda una copia a medias.
Future<File> _copiarBase(BaseDatos db, File destino) async {
  final parcial = File('${destino.path}.parcial');
  try {
    await _borrar(parcial);
    // La ruta la arma la app (no viene de la persona); igual se escapan las comillas.
    final ruta = parcial.path.replaceAll("'", "''");
    await db.customStatement("VACUUM INTO '$ruta'");
    return await parcial.rename(destino.path);
  } catch (e) {
    await _borrar(parcial);
    throw _fallo(e);
  }
}

/// Copia de la base sola a un archivo (F13, parte «exportar»).
/// El nombre lleva fecha y hora, así nunca se pisa una copia anterior.
Future<File> exportarRespaldo(
  BaseDatos db,
  Directory carpeta, {
  DateTime? ahora,
}) async {
  final t = (ahora ?? DateTime.now()).toLocal();
  final nombre = 'tienda-respaldo-${_sello(t)}.sqlite';
  final destino = _en(carpeta, nombre);
  if (await destino.exists()) {
    throw StateError('Ya existe un respaldo con ese nombre: $nombre');
  }
  return _copiarBase(db, destino);
}

/// Copia completa: un solo zip con la base y las fotos propias. Es la que se manda afuera.
/// Las fotos del catálogo no van (vienen dentro de la app). Una foto que falta no frena nada.
Future<File> exportarCopia(
  BaseDatos db,
  Directory carpeta, {
  DateTime? ahora,
}) async {
  final t = (ahora ?? DateTime.now()).toLocal();
  var destino = _en(carpeta, 'tienda-copia-${_sello(t)}.zip');
  // Dos toques en el mismo segundo: se rehace el mismo archivo.
  final base = _en(carpeta, '.copiando-base.sqlite');
  final parcial = File('${destino.path}.parcial');
  try {
    await _borrar(base);
    await _copiarBase(db, base);
    final filas = await db
        .customSelect(
          'SELECT id, foto_ruta FROM productos WHERE foto_ruta IS NOT NULL ORDER BY id',
        )
        .get();
    final fotos = <String, String>{}; // nombre dentro del zip → archivo
    final carpetaFotos = '${carpeta.path}${Platform.pathSeparator}fotos';
    for (final f in filas) {
      final ruta = f.read<String>('foto_ruta');
      final nombre = _nombreDe(ruta);
      if (!_nombreSeguro(nombre)) continue;
      var archivo = File(ruta);
      if (!await archivo.exists()) {
        archivo = File('$carpetaFotos${Platform.pathSeparator}$nombre');
      }
      if (!await archivo.exists()) continue;
      var enZip = '$_fotosEnZip$nombre';
      if (fotos[enZip] != null && fotos[enZip] != archivo.path) {
        enZip = '$_fotosEnZip${f.read<String>('id')}_$nombre';
      }
      fotos[enZip] = archivo.path;
    }
    await _armarZip(parcial.path, base.path, fotos, t.millisecondsSinceEpoch);
    destino = await parcial.rename(destino.path);
    return destino;
  } on CopiaFallo {
    rethrow;
  } catch (e) {
    throw _fallo(e);
  } finally {
    await _borrar(base);
    await _borrar(parcial);
  }
}

/// En otro hilo, para que la pantalla no se trabe con muchas fotos.
Future<void> _armarZip(
  String destino,
  String base,
  Map<String, String> fotos,
  int creada,
) => Isolate.run(() async {
  final zip = ZipFileEncoder()..create(destino);
  try {
    zip.addArchiveFile(
      ArchiveFile.string(_fechaEnZip, jsonEncode({'creada': creada})),
    );
    await zip.addFile(File(base), _baseEnZip);
    for (final e in fotos.entries) {
      try {
        // Las fotos ya vienen comprimidas: se guardan tal cual.
        final bytes = await File(e.value).readAsBytes();
        zip.addArchiveFile(ArchiveFile.noCompress(e.key, bytes.length, bytes));
      } on PathNotFoundException {
        // Se borró recién: la copia sigue sin ella.
      }
    }
  } finally {
    await zip.close();
  }
});

final _nombreDeCopia = RegExp(
  r'^tienda-(?:respaldo|auto|antes)-.*\.sqlite$|^tienda-copia-.*\.zip$',
);
final _fechaEnNombre = RegExp(r'(\d{4})-(\d{2})-(\d{2})_(\d{2})(\d{2})(\d{2})');

/// Fecha y hora que dice el nombre del archivo, o NULL.
DateTime? fechaDeNombre(File f) {
  final m = _fechaEnNombre.firstMatch(_nombreDe(f.path));
  if (m == null) return null;
  int n(int i) => int.parse(m[i]!);
  return DateTime(n(1), n(2), n(3), n(4), n(5), n(6));
}

/// Copias que hay en [carpeta], de la más nueva a la más vieja.
Future<List<File>> listarRespaldos(Directory carpeta) async {
  // Lectura corta y sincrónica: unos pocos archivos.
  if (!carpeta.existsSync()) return [];
  final copias = [
    for (final e in carpeta.listSync())
      if (e is File && _nombreDeCopia.hasMatch(_nombreDe(e.path))) e,
  ];
  String clave(File f) =>
      '${_fechaEnNombre.firstMatch(_nombreDe(f.path))?[0] ?? ''}${_nombreDe(f.path)}';
  copias.sort((a, b) => clave(b).compareTo(clave(a)));
  return copias;
}

/// La copia automática de hoy. NULL si ya estaba hecha. Deja las últimas [automaticasQueSeGuardan].
/// Solo borra automáticas: las que ella hizo a mano no se tocan.
Future<File?> copiaAutomatica(
  BaseDatos db,
  Directory carpeta, {
  DateTime? ahora,
}) async {
  final t = (ahora ?? DateTime.now()).toLocal();
  Future<List<File>> autos() async => [
    for (final f in await listarRespaldos(carpeta))
      if (_nombreDe(f.path).startsWith('tienda-auto-')) f,
  ];
  final hoy = 'tienda-auto-${_sello(t).substring(0, 10)}';
  if ((await autos()).any((f) => _nombreDe(f.path).startsWith(hoy))) {
    return null;
  }
  final nueva = await _copiarBase(
    db,
    _en(carpeta, 'tienda-auto-${_sello(t)}.sqlite'),
  );
  for (final vieja in (await autos()).skip(automaticasQueSeGuardan)) {
    await _borrar(vieja);
  }
  return nueva;
}

const _claveMandada = 'copia_mandada';

/// Cuándo se mandó la última copia afuera (ms), o NULL si nunca.
Future<int?> ultimaCopiaMandada(BaseDatos db) async {
  final f = await db
      .customSelect(
        'SELECT valor FROM ajustes WHERE clave = ?',
        variables: [Variable.withString(_claveMandada)],
      )
      .getSingleOrNull();
  return f?.read<int>('valor');
}

Future<void> marcarCopiaMandada(BaseDatos db, int ahoraMs) => db.customInsert(
  'INSERT OR REPLACE INTO ajustes (clave, valor) VALUES (?, ?)',
  variables: [Variable.withString(_claveMandada), Variable.withInt(ahoraMs)],
  updates: {db.ajustes},
);

/// Días de calendario entre [desde] y [hasta] (nunca negativo).
int diasDesde(int desde, int hasta) {
  int dia(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }

  final n = dia(hasta) - dia(desde);
  return n < 0 ? 0 : n;
}

Future<int> contarAnotaciones(BaseDatos db) async =>
    (await db.customSelect('SELECT count(*) AS n FROM movimientos').getSingle())
        .read<int>('n');

/// Lo que se le muestra antes de reemplazar.
class CopiaRevisada {
  CopiaRevisada({required this.fecha, required this.anotaciones});
  final DateTime? fecha;
  final int anotaciones;
}

/// Una copia abierta y comprobada, sobre un archivo de trabajo.
class _Abierta {
  _Abierta(this.db, this.trabajo, this.zip, this.entrada);
  final BaseDatos db;
  final File trabajo;
  final Map<String, ArchiveFile> zip; // vacío en las copias .sqlite
  final InputFileStream? entrada;
  DateTime? fecha;

  Future<void> cerrar() async {
    try {
      await db.close();
    } catch (_) {}
    try {
      await entrada?.close();
    } catch (_) {}
  }

  Future<void> descartar() async {
    await cerrar();
    for (final s in ['', '-wal', '-shm', '-journal']) {
      await _borrar(File('${trabajo.path}$s'));
    }
  }
}

/// Saca el contenido de una entrada del zip, comprobando tamaño y suma de control.
List<int> _leer(ArchiveFile f, int tope) {
  if (f.size > tope) throw RespaldoInvalido('La copia está dañada.');
  final bytes = f.content;
  if (bytes.length > tope || (f.crc32 != null && getCrc32(bytes) != f.crc32)) {
    throw RespaldoInvalido('La copia está dañada.');
  }
  return bytes;
}

/// Deja la base de [copia] en [trabajo] y comprueba que es una base de la tienda sana.
/// Del zip solo se leen nombres exactos: ninguna ruta del archivo se usa para escribir.
Future<_Abierta> _abrir(File copia, File trabajo, int version) async {
  if (!await copia.exists()) {
    throw RespaldoInvalido('No encuentro ese archivo de copia.');
  }
  InputFileStream? entrada;
  final zip = <String, ArchiveFile>{};
  _Abierta? abierta;
  try {
    for (final s in ['', '-wal', '-shm', '-journal']) {
      await _borrar(File('${trabajo.path}$s'));
    }
    final largo = await copia.length();
    final inicio = await copia
        .openRead(0, min(4, largo))
        .expand((b) => b)
        .toList();
    DateTime? fecha = fechaDeNombre(copia);
    if (inicio.length == 4 && inicio[0] == 0x50 && inicio[1] == 0x4b) {
      entrada = InputFileStream(copia.path);
      final archivo = ZipDecoder().decodeStream(entrada);
      if (archivo.files.length > _maxEntradas) {
        throw RespaldoInvalido('La copia está dañada.');
      }
      var total = 0;
      for (final f in archivo.files) {
        if (!f.isFile) continue;
        zip[f.name] = f;
        if (f.name.startsWith(_fotosEnZip)) total += f.size;
      }
      final base = zip[_baseEnZip];
      if (base == null || total > _maxFotos) {
        throw RespaldoInvalido('Este archivo no es una copia de la tienda.');
      }
      await trabajo.writeAsBytes(_leer(base, _maxBase), flush: true);
      final dato = zip[_fechaEnZip];
      if (dato != null) {
        final j = jsonDecode(utf8.decode(_leer(dato, 4096)));
        if (j is Map && j['creada'] is int) {
          fecha = DateTime.fromMillisecondsSinceEpoch(j['creada'] as int);
        }
      }
    } else {
      await copia.copy(trabajo.path);
    }

    final db = BaseDatos(
      NativeDatabase(
        trabajo,
        setup: (raw) {
          // Se mira antes de que Drift cree o migre nada: un archivo vacío no es una copia.
          final v = raw.userVersion;
          if (v < 1 || v > version) {
            throw RespaldoInvalido(
              'Este archivo no es una copia de la tienda.',
            );
          }
        },
      ),
    );
    abierta = _Abierta(db, trabajo, zip, entrada);
    final r = await db.customSelect('PRAGMA integrity_check').get();
    if (r.length != 1 || r.first.read<String>('integrity_check') != 'ok') {
      throw RespaldoInvalido('La copia está dañada.');
    }
    for (final tabla in ['movimientos', 'cuentas', 'productos', 'precios']) {
      await db.customSelect('SELECT count(*) FROM $tabla').get();
    }
    if (fecha == null) {
      final u = await db
          .customSelect('SELECT max(creado_en) AS f FROM movimientos')
          .getSingle();
      final ms = u.read<int?>('f');
      if (ms != null) fecha = DateTime.fromMillisecondsSinceEpoch(ms);
    }
    abierta.fecha = fecha;
    return abierta;
  } catch (e) {
    if (abierta != null) {
      await abierta.descartar();
    } else {
      try {
        await entrada?.close();
      } catch (_) {}
      await _borrar(trabajo);
    }
    if (e is RespaldoInvalido) rethrow;
    if (_sinEspacio(e)) throw _fallo(e);
    throw RespaldoInvalido('Este archivo no es una copia de la tienda.');
  }
}

/// Comprueba una copia y dice qué trae. No cambia nada.
Future<CopiaRevisada> revisarCopia(
  File copia,
  BaseDatos actual,
  File destino,
) async {
  final a = await _abrir(
    copia,
    File('${destino.path}.revisando'),
    actual.schemaVersion,
  );
  try {
    return CopiaRevisada(
      fecha: a.fecha,
      anotaciones: await contarAnotaciones(a.db),
    );
  } finally {
    await a.descartar();
  }
}

/// Reemplaza la base local ([destino]) por la copia [respaldo] (F13, parte «restaurar»).
///
/// - Primero revisa una copia de trabajo: tiene que ser una base de la tienda sana.
///   Si no lo es, no se toca nada y se avisa con [RespaldoInvalido].
/// - Las fotos van a [carpetaFotos] sin pisar ninguna, y las rutas se corrigen en la copia.
/// - Lo actual queda como `tienda-antes-*.sqlite` (aparece en la lista) y `<destino>.antes`.
/// - Después cierra [actual] (nadie más debe usarla) y pone la copia en su lugar.
/// - Quien llama tiene que volver a abrir la base (en la app: `ref.invalidate(baseDatosProvider)`),
///   también si falla: puede haber quedado cerrada.
Future<void> restaurarRespaldo(
  BaseDatos actual,
  File respaldo,
  File destino, {
  Directory? carpetaFotos,
  DateTime? ahora,
}) async {
  final t = (ahora ?? DateTime.now()).toLocal();
  final fotos =
      carpetaFotos ??
      Directory('${destino.parent.path}${Platform.pathSeparator}fotos');
  final trabajo = File('${destino.path}.restaurando');
  final a = await _abrir(respaldo, trabajo, actual.schemaVersion);
  final nuevas = <File>[]; // fotos escritas ahora: se quitan si algo falla
  var listo = false;
  try {
    await _ponerFotos(a, fotos, _sello(t), nuevas);
    await a.cerrar();

    try {
      var antes = _en(destino.parent, 'tienda-antes-${_sello(t)}.sqlite');
      for (var i = 2; await antes.exists(); i++) {
        antes = _en(destino.parent, 'tienda-antes-${_sello(t)}-$i.sqlite');
      }
      await _copiarBase(actual, antes);
    } on CopiaFallo catch (e) {
      // Sin espacio se frena. Si lo actual está dañado, igual hay que poder restaurar:
      // el archivo tal cual queda en `<destino>.antes`.
      if (e.mensaje.startsWith('No hay espacio')) rethrow;
    }

    await actual.close();
    for (final sufijo in ['-wal', '-shm']) {
      await _borrar(File('${destino.path}$sufijo'));
    }
    final antes = File('${destino.path}.antes');
    final habia = await destino.exists();
    if (habia) {
      if (await antes.exists()) await antes.delete();
      await destino.rename(antes.path);
    }
    try {
      await trabajo.rename(destino.path);
    } catch (_) {
      if (habia) await antes.rename(destino.path);
      rethrow;
    }
    listo = true;
  } on RespaldoInvalido {
    rethrow;
  } on CopiaFallo {
    rethrow;
  } catch (e) {
    throw CopiaFallo(
      _sinEspacio(e)
          ? _fallo(e).mensaje
          : 'No se pudo restaurar. Tus cuentas quedaron como estaban.',
    );
  } finally {
    if (!listo) {
      await a.descartar();
      for (final f in nuevas) {
        await _borrar(f);
      }
    }
  }
}

/// Copia las fotos que la base de la copia usa y deja sus rutas apuntando a este teléfono.
Future<void> _ponerFotos(
  _Abierta a,
  Directory carpeta,
  String sello,
  List<File> nuevas,
) async {
  final filas = await a.db
      .customSelect(
        'SELECT id, foto_ruta FROM productos WHERE foto_ruta IS NOT NULL',
      )
      .get();
  for (final f in filas) {
    final id = f.read<String>('id');
    final vieja = f.read<String>('foto_ruta');
    final nombre = _nombreDe(vieja);
    if (!_nombreSeguro(nombre)) continue;
    final entrada =
        a.zip['$_fotosEnZip${id}_$nombre'] ?? a.zip['$_fotosEnZip$nombre'];
    var destino = _en(carpeta, nombre);
    if (entrada != null) {
      final List<int> bytes;
      try {
        bytes = _leer(entrada, _maxFoto);
      } catch (_) {
        continue; // una foto rota no frena la restauración de las cuentas
      }
      await carpeta.create(recursive: true);
      // Nunca se pisa una foto distinta: la de ahora la usa la copia «de antes».
      for (
        var i = 1;
        await destino.exists() && !_iguales(await destino.readAsBytes(), bytes);
        i++
      ) {
        destino = _en(carpeta, 'r$sello-$i-$nombre');
      }
      if (!await destino.exists()) {
        nuevas.add(destino);
        await destino.writeAsBytes(bytes, flush: true);
      }
    } else if (await File(vieja).exists() || !await destino.exists()) {
      continue; // la ruta sirve, o no hay de dónde sacarla
    }
    if (destino.path != vieja) {
      await a.db.customStatement(
        'UPDATE productos SET foto_ruta = ? WHERE id = ?',
        [destino.path, id],
      );
    }
  }
}

bool _iguales(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
