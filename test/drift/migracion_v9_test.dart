// Migración 8 → 9 (beta 2.5): plata puesta y prestada, pausas, pedidos y llegadas. Nada de lo viejo cambia.
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';

import 'base_datos/generated/schema.dart';

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('v8 → v9 conserva ventas, pagos, stock y caja', () async {
    final schema = await verifier.schemaAt(8);
    final raw = schema.rawDatabase;
    const p = '11111111-1111-4111-8111-111111111111';
    const g = '22222222-2222-4222-8222-222222222222';
    const c = '55555555-5555-4555-8555-555555555555';
    raw.execute("INSERT INTO productos (id, nombre, creado_en) VALUES ('$p', 'Pan', 1)");
    raw.execute(
      "INSERT INTO conteos (id, producto_id, cantidad, fecha, usuario, creado_en) "
      "VALUES ('66666666-6666-4666-8666-666666666666', '$p', 10, 2, 'abuela', 2)",
    );
    raw.execute(
      "INSERT INTO conteos_caja (id, centavos, fecha, usuario, creado_en, momento) VALUES ('$c', 10000, 2, 'abuela', 2, 'abrir')",
    );
    raw.execute(
      "INSERT INTO conteo_billetes (id, conteo_id, denominacion_centavos, cantidad, creado_en) "
      "VALUES ('77777777-7777-4777-8777-777777777777', '$c', 5000, 2, 2)",
    );
    raw.execute(
      "INSERT INTO movimientos (id, tipo, fecha, usuario, grupo_id, producto_id, cantidad, precio_unitario_centavos, monto_centavos, creado_en) "
      "VALUES ('44444444-4444-4444-8444-444444444444', 'venta', 5, 'abuela', '$g', '$p', 1, 5300, 5300, 5)",
    );
    raw.execute(
      "INSERT INTO pagos_venta (id, grupo_id, recibido_centavos, creado_en) VALUES ('88888888-8888-4888-8888-888888888888', '$g', 10300, 5)",
    );
    final db = BaseDatos(schema.newConnection());
    await verifier.migrateAndValidate(db, 9);
    final libro = Libro(db, reloj: () => 100);
    expect(await libro.cajaEsperada(), 15300);
    expect((await libro.cajonEstimado())!.total, 15300);
    expect(await libro.stock(p), 9);
    expect(await libro.pedidos(), isEmpty);
    await libro.registrarPlataCajon(QuePlata.saco, 300);
    expect(await libro.cajaEsperada(), 15000);
    await db.close();
  });
}
