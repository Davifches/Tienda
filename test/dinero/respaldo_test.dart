// F13 (parte exportar): el respaldo es una copia completa; abrirlo da los mismos saldos.
// Protegido por el hook: no se edita para que pase.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';

void main() {
  test('exportar y abrir el respaldo: mismos saldos, caja, precios y historial protegido', () async {
    final carpeta = await Directory.systemTemp.createTemp('respaldo_');
    addTearDown(() => carpeta.delete(recursive: true));
    final db = BaseDatos(NativeDatabase.memory());
    final libro = Libro(db, reloj: () => 5000);
    final p = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
    final c = await libro.crearCuenta('Cliente 1');
    await libro.registrarSalida(p, 4, tipo: TipoSalida.fiado, cuentaId: c);
    await libro.registrarSalida(p, 2);
    await libro.registrarConteo(p, 30);

    final archivo = await exportarRespaldo(
      db,
      carpeta,
      ahora: DateTime(2026, 12, 15, 20, 30, 5),
    );
    expect(archivo.path, endsWith('tienda-respaldo-2026-12-15_203005.sqlite'));
    await db.close();

    final copia = BaseDatos(NativeDatabase(archivo));
    final libro2 = Libro(copia, reloj: () => 6000);
    expect(await libro2.saldoCuenta(c), 200);
    expect(await libro2.cajaEntre(0, 10000), 100);
    expect(await libro2.precioActual(p, esVenta: true), 50);
    expect(await libro2.stock(p), 30);
    await expectLater(
      copia.customStatement('DELETE FROM movimientos'),
      throwsA(isA<SqliteException>()),
    );
    await copia.close();
  });

  test('no pisa un respaldo existente con el mismo nombre', () async {
    final carpeta = await Directory.systemTemp.createTemp('respaldo_');
    addTearDown(() => carpeta.delete(recursive: true));
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    final t = DateTime(2026, 12, 15, 8);
    await exportarRespaldo(db, carpeta, ahora: t);
    await expectLater(
      exportarRespaldo(db, carpeta, ahora: t),
      throwsStateError,
    );
  });
}
