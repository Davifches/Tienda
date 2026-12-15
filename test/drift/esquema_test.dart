// La base creada por la app coincide con el esquema guardado en drift_schemas/ (D-10).
// Cuando exista la versión 2, `dart run drift_dev make-migrations` agrega acá los tests de migración.
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';

void main() {
  test(
    'el esquema v1 coincide con drift_schemas/base_datos/drift_schema_v1.json',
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
