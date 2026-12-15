// Tests de migración (D-10). Generados por `make-migrations` y completados a mano.
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('migraciones sin datos: el esquema final es el esperado', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('desde v$fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('a v$toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = BaseDatos(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('el JSON de la última versión coincide con el código (si falla: volver a generar el dump)', () async {
    final ultima = GeneratedHelper.versions.last;
    final schema = await verifier.schemaAt(ultima);
    final db = BaseDatos(schema.newConnection());
    await verifier.migrateAndValidate(db, ultima);
    await db.close();
  });

  test('v1 → v2 conserva productos, precios, cuentas y movimientos, y siguen protegidos', () async {
    final schema = await verifier.schemaAt(1);
    const p = '11111111-1111-4111-8111-111111111111';
    const pr = '22222222-2222-4222-8222-222222222222';
    const c = '33333333-3333-4333-8333-333333333333';
    const m = '44444444-4444-4444-8444-444444444444';
    final raw = schema.rawDatabase;
    raw.execute(
      "INSERT INTO productos (id, codigo_origen, nombre, creado_en) VALUES ('$p', 'P-0001', 'Pan', 1)",
    );
    raw.execute(
      "INSERT INTO precios (id, producto_id, tipo, centavos, vigente_desde, usuario, creado_en) "
      "VALUES ('$pr', '$p', 'venta', 50, 1, 'abuela', 1)",
    );
    raw.execute(
      "INSERT INTO cuentas (id, nombre, tipo, creado_en) VALUES ('$c', 'Cliente 1', 'cliente', 1)",
    );
    raw.execute(
      "INSERT INTO movimientos (id, tipo, fecha, usuario, producto_id, cuenta_id, cantidad, "
      "precio_unitario_centavos, monto_centavos, creado_en) "
      "VALUES ('$m', 'fiado', 2, 'abuela', '$p', '$c', 3, 50, 150, 2)",
    );

    final db = BaseDatos(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);

    expect(await db.saldoCuenta(c).getSingle(), 150);
    expect(await db.precioActual(p, 'venta', 10).getSingle(), 50);
    // Sin conteo, el stock es desconocido (regla 4).
    expect(await db.stockProducto(p).getSingle(), isNull);
    // Los triggers siguen activos después de migrar.
    await expectLater(
      db.customStatement('DELETE FROM movimientos'),
      throwsA(anything),
    );
    await expectLater(
      db.customStatement('UPDATE precios SET centavos = 1'),
      throwsA(anything),
    );
    await db.close();
  });

  test('v2 → v3 conserva todo, agrega estante (NULL) y precios_referencia protegida', () async {
    final schema = await verifier.schemaAt(2);
    const p = '11111111-1111-4111-8111-111111111111';
    const pr = '22222222-2222-4222-8222-222222222222';
    final raw = schema.rawDatabase;
    raw.execute(
      "INSERT INTO productos (id, codigo_origen, nombre, creado_en) VALUES ('$p', 'T-001', 'Pan', 1)",
    );
    raw.execute(
      "INSERT INTO precios (id, producto_id, tipo, centavos, vigente_desde, usuario, creado_en) "
      "VALUES ('$pr', '$p', 'venta', 50, 1, 'abuela', 1)",
    );
    final db = BaseDatos(schema.newConnection());
    await verifier.migrateAndValidate(db, 3);

    expect(await db.precioActual(p, 'venta', 10).getSingle(), 50);
    final f = await db.customSelect('SELECT estante FROM productos').getSingle();
    expect(f.read<String?>('estante'), isNull); // sin estante, no inventado
    // La tabla nueva existe, acepta datos válidos y no se pisa ni se borra.
    const r = '55555555-5555-4555-8555-555555555555';
    await db.customStatement(
      "INSERT INTO precios_referencia (id, producto_id, centavos, lugar_tipo, creado_en) "
      "VALUES ('$r', '$p', 700, 'mercado', 1)",
    );
    await expectLater(
      db.customStatement('UPDATE precios_referencia SET centavos = 1'),
      throwsA(anything),
    );
    await expectLater(
      db.customStatement('DELETE FROM precios_referencia'),
      throwsA(anything),
    );
    await expectLater(
      db.customStatement(
        "INSERT INTO precios_referencia (id, producto_id, centavos, lugar_tipo, creado_en) "
        "VALUES ('66666666-6666-4666-8666-666666666666', '$p', 0, 'mercado', 1)",
      ),
      throwsA(anything),
    );
    await db.close();
  });

  test('v3 → v4 conserva todo y agrega conteos_caja protegida', () async {
    final schema = await verifier.schemaAt(3);
    const p = '11111111-1111-4111-8111-111111111111';
    schema.rawDatabase.execute(
      "INSERT INTO productos (id, codigo_origen, nombre, creado_en) VALUES ('$p', 'T-001', 'Pan', 1)",
    );
    final db = BaseDatos(schema.newConnection());
    await verifier.migrateAndValidate(db, 4);
    final n = await db.customSelect('SELECT count(*) AS n FROM productos').getSingle();
    expect(n.read<int>('n'), 1);
    const c = '77777777-7777-4777-8777-777777777777';
    await db.customStatement(
      "INSERT INTO conteos_caja (id, centavos, fecha, usuario, creado_en) VALUES ('$c', 0, 1, 'abuela', 1)",
    );
    await expectLater(db.customStatement('UPDATE conteos_caja SET centavos = 5'), throwsA(anything));
    await expectLater(db.customStatement('DELETE FROM conteos_caja'), throwsA(anything));
    await expectLater(
      db.customStatement(
        "INSERT INTO conteos_caja (id, centavos, fecha, usuario, creado_en) "
        "VALUES ('88888888-8888-4888-8888-888888888888', -1, 1, 'abuela', 1)",
      ),
      throwsA(anything),
    );
    await db.close();
  });

  test('v4 → v5: lo ya anotado cuenta como billetes, la caja no cambia y formas_pago queda protegida', () async {
    final schema = await verifier.schemaAt(4);
    const p = '11111111-1111-4111-8111-111111111111';
    const c = '33333333-3333-4333-8333-333333333333';
    String id(int n) => '44444444-4444-4444-8444-44444444444$n';
    final raw = schema.rawDatabase;
    raw.execute("INSERT INTO productos (id, nombre, creado_en) VALUES ('$p', 'Pan', 1)");
    raw.execute("INSERT INTO cuentas (id, nombre, tipo, creado_en) VALUES ('$c', 'Cliente 1', 'cliente', 1)");
    raw.execute(
      "INSERT INTO conteos_caja (id, centavos, fecha, usuario, creado_en) "
      "VALUES ('77777777-7777-4777-8777-777777777777', 1000, 1, 'abuela', 1)",
    );
    void mov(int n, String tipo, int monto, {String? grupo, String? cuenta, bool producto = false}) => raw.execute(
      "INSERT INTO movimientos (id, tipo, fecha, usuario, grupo_id, producto_id, cuenta_id, cantidad, "
      "precio_unitario_centavos, monto_centavos, creado_en) VALUES (?, ?, ?, 'abuela', ?, ?, ?, ?, ?, ?, ?)",
      [id(n), tipo, n + 1, grupo, producto ? p : null, cuenta, producto ? 1 : null, producto ? monto : null, monto, n],
    );
    mov(1, 'venta', 50, grupo: 'g1', producto: true);
    mov(2, 'venta', 70, grupo: 'g1', producto: true);
    mov(3, 'venta', 30, producto: true); // vieja, sin grupo
    mov(4, 'fiado', 500, grupo: 'g2', cuenta: c, producto: true);
    mov(5, 'cobro', 200, cuenta: c);
    mov(6, 'gasto', 20);
    raw.execute(
      "INSERT INTO movimientos (id, tipo, fecha, usuario, monto_centavos, anula_id, motivo, creado_en) "
      "VALUES ('${id(7)}', 'anulacion', 8, 'abuela', 70, '${id(2)}', 'x', 8)",
    );

    final db = BaseDatos(schema.newConnection());
    await verifier.migrateAndValidate(db, 5);

    Future<int> n(String sql) async => (await db.customSelect('SELECT $sql AS n').getSingle()).read<int>('n');
    expect(await n('(SELECT count(*) FROM movimientos)'), 7);
    expect(await n('(SELECT count(*) FROM conteos_caja)'), 1);
    expect(await n('(SELECT count(*) FROM formas_pago)'), 0); // no se inventa nada
    expect(await n('(SELECT count(*) FROM movimientos_qr)'), 0);
    expect(await db.cajaEntre(0, 100).getSingle(), 50 + 30 + 200 - 20);
    expect(await db.saldoCuenta(c).getSingle(), 300);

    const f = '99999999-9999-4999-8999-999999999999';
    await db.customStatement(
      "INSERT INTO formas_pago (id, grupo_id, medio, usuario, creado_en) VALUES ('$f', 'g1', 'qr', 'abuela', 9)",
    );
    expect(await db.cajaEntre(0, 100).getSingle(), 30 + 200 - 20);
    await expectLater(db.customStatement("UPDATE formas_pago SET medio = 'billetes'"), throwsA(anything));
    await expectLater(db.customStatement('DELETE FROM formas_pago'), throwsA(anything));
    await expectLater(
      db.customStatement(
        "INSERT OR REPLACE INTO formas_pago (id, grupo_id, medio, usuario, creado_en) "
        "VALUES ('88888888-8888-4888-8888-888888888888', 'g1', 'billetes', 'abuela', 9)",
      ),
      throwsA(anything),
    );
    await db.close();
  });
}
