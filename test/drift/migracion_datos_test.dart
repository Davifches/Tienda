// La migración v1 -> v2 conserva los datos de v1 y deja los conteos solo-agregar.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:drift_dev/api/migrations_native.dart';

import 'base_datos/generated/schema.dart';

void main() {
  test('v1 con datos -> v2: los datos siguen y los conteos funcionan', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final viejo = await verifier.schemaAt(1);
    const idProducto = '11111111-1111-4111-8111-111111111111';
    viejo.rawDatabase.execute(
      "INSERT INTO productos (id, nombre, creado_en) VALUES ('$idProducto', 'Arroz 1 kg', 1)",
    );
    viejo.rawDatabase.execute(
      "INSERT INTO precios (id, producto_id, tipo, centavos, vigente_desde, usuario, creado_en) "
      "VALUES ('22222222-2222-4222-8222-222222222222', '$idProducto', 'venta', 900, 1, 'abuela', 1)",
    );
    viejo.rawDatabase.execute(
      "INSERT INTO movimientos (id, tipo, fecha, usuario, producto_id, cantidad, "
      "precio_unitario_centavos, monto_centavos, creado_en) VALUES "
      "('33333333-3333-4333-8333-333333333333', 'venta', 5, 'abuela', '$idProducto', 2, 900, 1800, 5)",
    );

    final db = BaseDatos(viejo.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);

    final libro = Libro(db, reloj: () => 10);
    expect(await libro.precioActual(idProducto, esVenta: true), 900);
    expect(await libro.cajaEntre(0, 100), 1800);
    // Antes de cualquier conteo, el stock sigue desconocido.
    expect(await libro.stockEstimado(idProducto), isNull);
    final c = await libro.registrarConteo(idProducto, 7);
    expect(await libro.stockEstimado(idProducto), 7);
    expect(
      db.customStatement('DELETE FROM conteos WHERE id = ?', [c]),
      throwsA(isA<SqliteException>()),
    );
  });
}
