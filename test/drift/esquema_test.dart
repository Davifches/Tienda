// La base creada por la app coincide con el esquema guardado en drift_schemas/ (D-10).
// Los tests de migración están en base_datos/migration_test.dart (los genera make-migrations).
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';

void main() {
  test(
    'el esquema actual (v2) coincide con la base creada por la app',
    () async {
      final db = BaseDatos(NativeDatabase.memory());
      addTearDown(db.close);
      await db.validateDatabaseSchema();
    },
  );

  test('las claves foráneas están activas', () async {
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    final r = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(r.data.values.first, 1);
  });
}
