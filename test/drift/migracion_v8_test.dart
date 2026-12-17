// Migración 7 → 8 (beta 2.4): con cuánto pagó cada venta. No se pierde nada y la caja no cambia.
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';

import 'base_datos/generated/schema.dart';

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('v7 → v8 conserva ventas y conteos; las ventas viejas no inventan con cuánto pagaron', () async {
    final schema = await verifier.schemaAt(7);
    final raw = schema.rawDatabase;
    const p = '11111111-1111-4111-8111-111111111111';
    const g = '22222222-2222-4222-8222-222222222222';
    raw.execute("INSERT INTO productos (id, nombre, creado_en) VALUES ('$p', 'Pan', 1)");
    raw.execute(
      "INSERT INTO conteos_caja (id, centavos, fecha, usuario, creado_en, momento) "
      "VALUES ('55555555-5555-4555-8555-555555555555', 10000, 2, 'abuela', 2, 'abrir')",
    );
    raw.execute(
      "INSERT INTO movimientos (id, tipo, fecha, usuario, grupo_id, producto_id, cantidad, precio_unitario_centavos, monto_centavos, creado_en) "
      "VALUES ('44444444-4444-4444-8444-444444444444', 'venta', 5, 'abuela', '$g', '$p', 1, 5300, 5300, 5)",
    );
    final db = BaseDatos(schema.newConnection());
    await verifier.migrateAndValidate(db, 8);
    final libro = Libro(db, reloj: () => 100);
    expect(await libro.cajaEsperada(), 15300);
    expect(await libro.pagoDeVenta(g), null);
    expect(await libro.vueltoEntre(0, 1000), 0);
    await libro.registrarPagoVenta(g, 10300);
    expect(await libro.pagoDeVenta(g), (recibido: 10300, vuelto: 5000));
    expect(await libro.cajaEsperada(), 15300);
    await db.close();
  });
}
