// F13 (parte restaurar): respaldo → seguir anotando → restaurar → vuelven los mismos saldos.
import 'dart:io';

import 'package:drift/drift.dart'
    show QueryExecutor, QueryExecutorUser, OpeningDetails;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';

void main() {
  late Directory carpeta;
  late File base;
  setUp(() async {
    carpeta = await Directory.systemTemp.createTemp('restaurar_');
    base = File('${carpeta.path}${Platform.pathSeparator}tienda.sqlite');
  });
  tearDown(() => carpeta.delete(recursive: true));

  test(
    'restaurar vuelve a los saldos del respaldo y guarda la base de antes',
    () async {
      final db = BaseDatos(NativeDatabase(base));
      final libro = Libro(db, reloj: () => 5000);
      final p = await libro.crearProducto(
        'Arroz 1 kg',
        estado: EstadoProducto.activo,
      );
      await libro.nuevoPrecio(p, esVenta: true, centavos: 1000);
      final c = await libro.crearCuenta('Cliente 1');
      await libro.registrarSalida(p, 3, tipo: TipoSalida.fiado, cuentaId: c);
      await libro.registrarSalida(p, 1);
      final copia = await exportarRespaldo(
        db,
        carpeta,
        ahora: DateTime(2026, 12, 15, 20),
      );

      // Después del respaldo se sigue anotando.
      await libro.registrarCobro(c, 2500);
      await libro.registrarSalida(p, 5);
      expect(await libro.saldoCuenta(c), 500);

      await restaurarRespaldo(db, copia, base);

      final nueva = BaseDatos(NativeDatabase(base));
      addTearDown(nueva.close);
      final libro2 = Libro(nueva, reloj: () => 6000);
      expect(await libro2.saldoCuenta(c), 3000);
      expect(await libro2.cajaEntre(0, 10000), 1000);
      expect(await libro2.precioActual(p, esVenta: true), 1000);
      expect(File('${base.path}.antes').existsSync(), isTrue);
      expect(File('${base.path}.restaurando').existsSync(), isFalse);
      // La base restaurada sigue protegida por sus triggers.
      await expectLater(
        nueva.customStatement('DELETE FROM movimientos'),
        throwsA(isA<Exception>()),
      );
    },
  );

  test('un archivo que no es respaldo no toca la base actual', () async {
    final db = BaseDatos(NativeDatabase(base));
    final libro = Libro(db, reloj: () => 5000);
    final c = await libro.crearCuenta('Cliente 1');
    final basura = File('${carpeta.path}${Platform.pathSeparator}raro.sqlite')
      ..writeAsStringSync('esto no es una base de datos');
    await expectLater(
      restaurarRespaldo(db, basura, base),
      throwsA(isA<RespaldoInvalido>()),
    );
    // La base sigue abierta y con sus datos.
    expect(await libro.saldoCuenta(c), 0);
    expect(File('${base.path}.restaurando').existsSync(), isFalse);
    await db.close();
  });

  test('un archivo sqlite vacío o ajeno tampoco es un respaldo', () async {
    final db = BaseDatos(NativeDatabase(base));
    final libro = Libro(db, reloj: () => 5000);
    final c = await libro.crearCuenta('Cliente 1');
    final ajeno = File('${carpeta.path}${Platform.pathSeparator}ajeno.sqlite');
    final otra = NativeDatabase(ajeno);
    await otra.ensureOpen(_Usuario());
    await otra.runCustom('CREATE TABLE cosas (a INTEGER)');
    await otra.close();
    await expectLater(
      restaurarRespaldo(db, ajeno, base),
      throwsA(isA<RespaldoInvalido>()),
    );
    expect(await libro.saldoCuenta(c), 0);
    await db.close();
  });

  test(
    'listarRespaldos: del más nuevo al más viejo, ignora otros archivos',
    () async {
      for (final n in [
        'tienda-respaldo-2026-12-14_100000.sqlite',
        'tienda-respaldo-2026-12-15_090000.sqlite',
        'tienda.sqlite',
        'foto.jpg',
      ]) {
        File('${carpeta.path}${Platform.pathSeparator}$n')
            .writeAsStringSync('x');
      }
      final l = await listarRespaldos(carpeta);
      expect(l.map((f) => f.uri.pathSegments.last), [
        'tienda-respaldo-2026-12-15_090000.sqlite',
        'tienda-respaldo-2026-12-14_100000.sqlite',
      ]);
    },
  );
}

class _Usuario extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;
  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}
