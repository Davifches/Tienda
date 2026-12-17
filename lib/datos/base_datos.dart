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
  int get schemaVersion => 8;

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
      // v5: medios de pago (QR) y ajustes. cajaEntre ya no cuenta lo cobrado por QR.
      from4To5: (m, schema) async {
        await m.create(schema.mediosPago);
        await m.create(schema.unMedioPorMovimiento);
        await m.create(schema.mediosPagoSinUpdate);
        await m.create(schema.mediosPagoSinDelete);
        await m.create(schema.mediosPagoSinReemplazo);
        await m.create(schema.ajustes);
      },
      // v6: qué fiado paga cada cobro (solo agregar, con sus reglas en triggers).
      from5To6: (m, schema) async {
        await m.create(schema.cobroFiados);
        await m.create(schema.cobroFiadosPorCobro);
        await m.create(schema.cobroFiadosPorFiado);
        await m.create(schema.cobroFiadosSinUpdate);
        await m.create(schema.cobroFiadosSinDelete);
        await m.create(schema.cobroFiadosSinReemplazo);
        await m.create(schema.cobroFiadosValido);
      },
      // v7: cuándo se contó la caja (abrir/cerrar) y cuántos billetes de cada tipo (solo agregar).
      from6To7: (m, schema) async {
        await m.addColumn(schema.conteosCaja, schema.conteosCaja.momento);
        await m.create(schema.conteoBilletes);
        await m.create(schema.conteoBilletesUnico);
        await m.create(schema.conteoBilletesSinUpdate);
        await m.create(schema.conteoBilletesSinDelete);
        await m.create(schema.conteoBilletesSinReemplazo);
      },
      // v8: con cuánto pagó el cliente cada venta en billetes (solo agregar).
      from7To8: (m, schema) async {
        await m.create(schema.pagosVenta);
        await m.create(schema.pagosVentaPorGrupo);
        await m.create(schema.pagosVentaSinUpdate);
        await m.create(schema.pagosVentaSinDelete);
        await m.create(schema.pagosVentaSinReemplazo);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Sin esto, INSERT OR REPLACE borra filas sin disparar los triggers de DELETE.
      await customStatement('PRAGMA recursive_triggers = ON');
    },
  );
}
