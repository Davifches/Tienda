// v5: el medio de pago (QR) no se pisa ni se pierde. Datos INVENTADOS. Regla 1: historial solo-agregar.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';

void main() {
  test('INSERT OR REPLACE con otro id y el mismo movimiento no pisa el medio de pago', () async {
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    final libro = Libro(db, reloj: () => 5000);
    final id = await libro.registrarMontoSuelto(500, medio: MedioPago.qr);
    for (final sql in [
      "INSERT OR REPLACE INTO medios_pago (id, movimiento_id, medio, creado_en) "
          "VALUES ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '$id', 'billetes', 1)",
      "REPLACE INTO medios_pago (id, movimiento_id, medio, creado_en) "
          "VALUES ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '$id', 'billetes', 1)",
      "INSERT INTO medios_pago (id, movimiento_id, medio, creado_en) "
          "VALUES ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', '$id', 'billetes', 1) "
          "ON CONFLICT (movimiento_id) DO UPDATE SET medio = 'billetes'",
    ]) {
      await expectLater(db.customStatement(sql), throwsA(anything), reason: sql);
    }
    // Sigue siendo QR: no se pisó nada.
    expect(await libro.medioDe(id), MedioPago.qr);
    final n = await db.customSelect('SELECT count(*) AS n FROM medios_pago').getSingle();
    expect(n.read<int>('n'), 1);
  });

  test('respaldar y restaurar conserva el medio de pago (QR) y la caja sigue cuadrando', () async {
    final carpeta = await Directory.systemTemp.createTemp('medios_');
    addTearDown(() => carpeta.delete(recursive: true));
    final base = File('${carpeta.path}${Platform.pathSeparator}tienda.sqlite');
    final db = BaseDatos(NativeDatabase(base));
    final libro = Libro(db, reloj: () => 5000);
    final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(p, esVenta: true, centavos: 1300);
    final g = await libro.registrarVentaVarios({p: 1}, medio: MedioPago.qr);
    await libro.registrarVentaVarios({p: 2}); // billetes
    final copia = await exportarRespaldo(db, carpeta, ahora: DateTime(2026, 12, 15, 20));
    // Después del respaldo se anota otra venta QR; al restaurar tiene que desaparecer.
    await libro.registrarVentaVarios({p: 1}, medio: MedioPago.qr);

    await restaurarRespaldo(db, copia, base);

    final nueva = BaseDatos(NativeDatabase(base));
    addTearDown(nueva.close);
    final l2 = Libro(nueva, reloj: () => 6000);
    final r = await l2.resumenEntre(0, 10000);
    expect(r.porQr, 1300); // el QR del respaldo, con su medio
    expect(r.ventas, 1300 + 2600);
    expect(r.caja, 2600); // el QR no está en la caja de billetes
    expect(await l2.cajaEntre(0, 10000), 2600);
    // Sigue protegida y se puede anular la venta QR entera.
    await expectLater(nueva.customStatement('DELETE FROM medios_pago'), throwsA(anything));
    await l2.anularGrupo(g, 'Me equivoqué');
    expect((await l2.resumenEntre(0, 10000)).porQr, 0);
  });

  test('con recursive_triggers APAGADO el REPLACE tampoco pisa el medio de pago', () async {
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    final libro = Libro(db, reloj: () => 5000);
    final id = await libro.registrarMontoSuelto(500, medio: MedioPago.qr);
    await db.customStatement('PRAGMA recursive_triggers = OFF');
    await expectLater(
      db.customStatement(
        "INSERT OR REPLACE INTO medios_pago (id, movimiento_id, medio, creado_en) "
        "VALUES ('dddddddd-dddd-4ddd-8ddd-dddddddddddd', '$id', 'billetes', 1)",
      ),
      throwsA(anything),
    );
    expect(await libro.medioDe(id), MedioPago.qr);
  });
}
