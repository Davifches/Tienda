import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'base_datos.steps.dart';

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
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // v2: conteos de stock, código de origen único, índice por nombre.
      from1To2: (m, schema) async {
        await m.create(schema.productosCodigoOrigen);
        await m.create(schema.productosPorNombre);
        await m.create(schema.conteos);
        await m.create(schema.conteosPorProducto);
        await m.create(schema.conteosSinUpdate);
        await m.create(schema.conteosSinDelete);
        await m.create(schema.conteosSinReemplazo);
      },
      // v3: estante del producto y precios de referencia (solo agregar).
      from2To3: (m, schema) async {
        await m.addColumn(schema.productos, schema.productos.estante);
        await m.create(schema.preciosReferencia);
        await m.create(schema.preciosReferenciaPorProducto);
        await m.create(schema.preciosReferenciaSinUpdate);
        await m.create(schema.preciosReferenciaSinDelete);
        await m.create(schema.preciosReferenciaSinReemplazo);
      },
      // v4: conteos de caja (solo agregar).
      from3To4: (m, schema) async {
        await m.create(schema.conteosCaja);
        await m.create(schema.conteosCajaPorFecha);
        await m.create(schema.conteosCajaSinUpdate);
        await m.create(schema.conteosCajaSinDelete);
        await m.create(schema.conteosCajaSinReemplazo);
      },
      // v5: cómo se pagó cada venta o cobro (billetes o QR). Lo de antes queda sin fila = billetes.
      from4To5: (m, schema) async {
        await m.create(schema.movimientosPorGrupo);
        await m.create(schema.formasPago);
        await m.create(schema.unaFormaPorGrupo);
        await m.create(schema.unaFormaPorMovimiento);
        await m.create(schema.formasPagoSinUpdate);
        await m.create(schema.formasPagoSinDelete);
        await m.create(schema.formasPagoSinReemplazo);
        await m.create(schema.formasPagoValida);
        await m.create(schema.movimientosQr);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Sin esto, INSERT OR REPLACE borra filas sin disparar los triggers de DELETE.
      await customStatement('PRAGMA recursive_triggers = ON');
    },
  );
}
