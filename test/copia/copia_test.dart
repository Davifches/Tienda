// Copia con fotos, restaurar desde afuera y copia automática.
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';

final _s = Platform.pathSeparator;

void main() {
  late Directory raiz;
  setUp(() async => raiz = await Directory.systemTemp.createTemp('copia_'));
  tearDown(() => raiz.delete(recursive: true));

  Directory dir(String n) => Directory('${raiz.path}$_s$n')..createSync();
  File enDir(Directory d, String n) => File('${d.path}$_s$n');

  /// Un teléfono con un producto con foto propia, un fiado y una venta.
  Future<
    ({BaseDatos db, Libro libro, File base, String producto, String cliente})
  >
  telefono(Directory d, {bool conFoto = true}) async {
    final base = enDir(d, 'tienda.sqlite');
    final db = BaseDatos(NativeDatabase(base));
    final libro = Libro(db, reloj: () => 5000);
    final p = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(p, esVenta: true, centavos: 1000);
    final c = await libro.crearCuenta('Cliente 1');
    await libro.registrarSalida(p, 3, tipo: TipoSalida.fiado, cuentaId: c);
    await libro.registrarSalida(p, 1);
    if (conFoto) {
      final fotos = Directory('${d.path}${_s}fotos')..createSync();
      final f = enDir(fotos, '$p.jpg')..writeAsBytesSync([1, 2, 3, 4]);
      await libro.ponerFoto(p, f.path);
    }
    return (db: db, libro: libro, base: base, producto: p, cliente: c);
  }

  Future<String?> rutaFoto(BaseDatos db, String id) async =>
      (await db
              .customSelect(
                "SELECT foto_ruta AS r FROM productos WHERE id = '$id'",
              )
              .getSingle())
          .read<String?>('r');

  test(
    'la copia lleva las fotos y en otro teléfono la foto se encuentra',
    () async {
      final a = await telefono(dir('viejo'));
      final copia = await exportarCopia(
        a.db,
        dir('salida'),
        ahora: DateTime(2026, 12, 16, 9, 5),
      );
      expect(copia.path, endsWith('tienda-copia-2026-12-16_090500.zip'));
      final z = ZipDecoder().decodeBytes(copia.readAsBytesSync());
      expect(
        z.files.map((f) => f.name),
        containsAll(['tienda.sqlite', 'fotos/${a.producto}.jpg']),
      );
      await a.db.close();
      Directory('${raiz.path}${_s}viejo')
          .deleteSync(recursive: true); // se perdió el celular

      final nuevo = dir('nuevo');
      final b = await telefono(nuevo, conFoto: false);
      await restaurarRespaldo(b.db, copia, b.base);
      final db = BaseDatos(NativeDatabase(b.base));
      addTearDown(db.close);
      final ruta = await rutaFoto(db, a.producto);
      expect(ruta, startsWith('${nuevo.path}${_s}fotos$_s'));
      expect(File(ruta!).readAsBytesSync(), [1, 2, 3, 4]);
      expect(await Libro(db).saldoCuenta(a.cliente), 3000);
    },
  );

  test('una foto que falta no frena la copia', () async {
    final a = await telefono(dir('t'));
    addTearDown(a.db.close);
    await a.libro.ponerFoto(a.producto, '${raiz.path}${_s}no-existe.jpg');
    final copia = await exportarCopia(a.db, dir('salida'));
    expect(copia.existsSync(), isTrue);
    expect(
      dir('salida').listSync(),
      hasLength(1),
      reason: 'sin archivos sueltos',
    );
  });

  test('restaurar no pisa la foto actual y guarda lo que había', () async {
    final a = await telefono(dir('t'));
    final copia = await exportarCopia(a.db, dir('salida'));
    final foto = File((await rutaFoto(a.db, a.producto))!)
      ..writeAsBytesSync([9, 9]);
    await a.libro.registrarSalida(a.producto, 2);

    await restaurarRespaldo(a.db, copia, a.base);

    expect(foto.readAsBytesSync(), [9, 9]);
    final db = BaseDatos(NativeDatabase(a.base));
    addTearDown(db.close);
    expect(File((await rutaFoto(db, a.producto))!).readAsBytesSync(), [
      1,
      2,
      3,
      4,
    ]);
    final antes = (await listarRespaldos(a.base.parent))
        .where((f) => f.path.contains('tienda-antes-'))
        .toList();
    expect(antes, hasLength(1));
    final r = await revisarCopia(antes.single, db, a.base);
    expect(r.anotaciones, 3);
  });

  test(
    'revisar: dice de cuándo es y cuántas anotaciones trae, sin tocar nada',
    () async {
      final a = await telefono(dir('t'));
      addTearDown(a.db.close);
      final copia = await exportarCopia(
        a.db,
        dir('salida'),
        ahora: DateTime(2026, 12, 10, 8, 30),
      );
      await a.libro.registrarSalida(a.producto, 2);
      final r = await revisarCopia(copia, a.db, a.base);
      expect(r.anotaciones, 2);
      expect(r.fecha, DateTime(2026, 12, 10, 8, 30));
      expect(await contarAnotaciones(a.db), 3);
      expect(
        a.base.parent.listSync().where((e) => e.path.contains('revisando')),
        isEmpty,
      );
    },
  );

  test('zip roto, ajeno o malicioso: se avisa, no se toca nada ni se escribe afuera', () async {
    final a = await telefono(dir('t'));
    addTearDown(a.db.close);
    final buena = await exportarCopia(a.db, dir('salida'));
    final bytes = buena.readAsBytesSync();
    final roto = enDir(raiz, 'roto.zip')
      ..writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
    final sinBase = enDir(raiz, 'ajeno.zip')
      ..writeAsBytesSync(
        ZipEncoder().encode(
          Archive()..addFile(ArchiveFile.string('hola.txt', 'x')),
        ),
      );
    final malo = enDir(raiz, 'malo.zip')
      ..writeAsBytesSync(
        ZipEncoder().encode(
          Archive()
            ..addFile(ArchiveFile.string('tienda.sqlite', 'basura'))
            ..addFile(ArchiveFile.string('../escape.txt', 'x'))
            ..addFile(ArchiveFile.string('fotos/../../escape2.txt', 'x')),
        ),
      );
    for (final f in [roto, sinBase, malo]) {
      await expectLater(
        restaurarRespaldo(a.db, f, a.base),
        throwsA(isA<RespaldoInvalido>()),
        reason: f.path,
      );
    }
    expect(await contarAnotaciones(a.db), 2);
    final nombres = raiz.listSync(recursive: true).map((e) => e.path);
    expect(
      nombres.where((n) => n.contains('escape') || n.contains('restaurando')),
      isEmpty,
    );
  });

  test('una ruta de foto tramposa dentro de la base no escribe fuera de la carpeta', () async {
    final a = await telefono(dir('t'), conFoto: false);
    await a.libro.ponerFoto(a.producto, '/x/..');
    final copia = await exportarCopia(a.db, dir('salida'));
    await restaurarRespaldo(a.db, copia, a.base);
    expect(a.base.existsSync(), isTrue);
  });

  test('las copias viejas .sqlite se siguen restaurando', () async {
    final a = await telefono(dir('t'));
    final vieja = await exportarRespaldo(a.db, dir('salida'));
    await a.libro.registrarSalida(a.producto, 2);
    await restaurarRespaldo(a.db, vieja, a.base);
    final db = BaseDatos(NativeDatabase(a.base));
    addTearDown(db.close);
    expect(await contarAnotaciones(db), 2);
    expect(File((await rutaFoto(db, a.producto))!).existsSync(), isTrue);
  });

  test(
    'automática: una por día, quedan 14, las hechas a mano no se borran',
    () async {
      final a = await telefono(dir('t'));
      addTearDown(a.db.close);
      final d = dir('auto');
      final aMano = await exportarCopia(a.db, d, ahora: DateTime(2026, 1, 1));
      final vieja = await exportarRespaldo(
        a.db,
        d,
        ahora: DateTime(2026, 1, 2),
      );
      for (var dia = 1; dia <= 20; dia++) {
        expect(
          await copiaAutomatica(a.db, d, ahora: DateTime(2026, 11, dia, 8)),
          isNotNull,
        );
      }
      expect(
        await copiaAutomatica(a.db, d, ahora: DateTime(2026, 11, 20, 19)),
        isNull,
      );
      final autos =
          d
              .listSync()
              .where((e) => e.path.contains('tienda-auto-'))
              .map((e) => e.path)
              .toList()
            ..sort();
      expect(autos, hasLength(14));
      expect(autos.first, contains('2026-11-07'));
      expect(aMano.existsSync(), isTrue);
      expect(vieja.existsSync(), isTrue);
    },
  );

  test(
    'última copia mandada: se guarda y se cuenta en días de calendario',
    () async {
      final a = await telefono(dir('t'));
      addTearDown(a.db.close);
      expect(await ultimaCopiaMandada(a.db), isNull);
      final t = DateTime(2026, 12, 1, 23, 50).millisecondsSinceEpoch;
      await marcarCopiaMandada(a.db, t);
      expect(await ultimaCopiaMandada(a.db), t);
      expect(
        diasDesde(t, DateTime(2026, 12, 2, 0, 10).millisecondsSinceEpoch),
        1,
      );
      expect(
        diasDesde(t, DateTime(2026, 12, 10, 12).millisecondsSinceEpoch),
        9,
      );
      expect(diasDesde(t, t - 1000), 0);
    },
  );
}
