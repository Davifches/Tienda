import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'base_datos.g.dart';

/// Base local de la tienda (SQLite vía Drift). Tablas y triggers en `tablas.drift`.
///
/// Al cambiar el esquema: subir [schemaVersion], correr
/// `dart run drift_dev make-migrations` y sus tests (D-10).
@DriftDatabase(include: {'tablas.drift'})
class BaseDatos extends _$BaseDatos {
  BaseDatos([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'tienda'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Sin esto, INSERT OR REPLACE borra filas sin disparar los triggers de DELETE.
      await customStatement('PRAGMA recursive_triggers = ON');
    },
  );
}
