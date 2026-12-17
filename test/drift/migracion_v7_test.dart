// Migración 6 → 7 (beta 2.4): no se pierde nada. Y una copia de la beta 2.3 (v6) se restaura y migra.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';

import 'base_datos/generated/schema.dart';

const _tablas = [
  'productos', 'conteos', 'cuentas', 'precios', 'precios_referencia', 'movimientos',
  'conteos_caja', 'medios_pago', 'ajustes', 'cobro_fiados',
];

Future<Map<String, List<Map<String, Object?>>>> _volcar(DatabaseConnectionUser db, [List<String> tablas = _tablas]) async {
  final r = <String, List<Map<String, Object?>>>{};
  for (final t in tablas) {
    final filas = await db.customSelect('SELECT * FROM $t ORDER BY rowid').get();
    r[t] = [for (final f in filas) f.data];
  }
  return r;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final verifier = SchemaVerifier(GeneratedHelper());

  test('v6 → v7 conserva todas las filas; los conteos viejos quedan con momento NULL; lo nuevo funciona', () async {
    final schema = await verifier.schemaAt(6);
    final raw = schema.rawDatabase;
    const p = '11111111-1111-4111-8111-111111111111';
    const c = '33333333-3333-4333-8333-333333333333';
    const cc = '55555555-5555-4555-8555-555555555555';
    raw.execute("INSERT INTO productos (id, nombre, creado_en) VALUES ('$p', 'Pan', 1)");
    raw.execute("INSERT INTO cuentas (id, nombre, tipo, creado_en) VALUES ('$c', 'Cliente 1', 'cliente', 1)");
    raw.execute(
      "INSERT INTO movimientos (id, tipo, fecha, usuario, cuenta_id, monto_centavos, creado_en) "
      "VALUES ('44444444-4444-4444-8444-444444444444', 'cobro', 5, 'abuela', '$c', 700, 5)",
    );
    raw.execute("INSERT INTO conteos_caja (id, centavos, fecha, usuario, nota, creado_en) VALUES ('$cc', 12345, 9, 'abuela', 'vieja', 9)");
    final db = BaseDatos(schema.newConnection());
    final antes = await _volcar(db, ['productos', 'cuentas', 'movimientos']);
    await verifier.migrateAndValidate(db, 7);
    final despues = await _volcar(db, ['productos', 'cuentas', 'movimientos']);
    expect(despues, antes);
    final conteo = (await db.customSelect('SELECT * FROM conteos_caja').getSingle()).data;
    expect(conteo['centavos'], 12345);
    expect(conteo['nota'], 'vieja');
    expect(conteo['momento'], isNull);
    // Lo nuevo anda y el viejo sigue protegido.
    final libro = Libro(db, reloj: () => 100);
    await libro.registrarConteoCaja(1500, momento: MomentoCaja.cerrar, billetes: {1000: 1, 500: 1});
    final lista = await libro.conteosCajaEntre(0, 1000);
    expect(lista.map((x) => x.centavos), [12345, 1500]);
    expect(lista[0].momento, isNull);
    expect(lista[1].billetes, {1000: 1, 500: 1});
    expect(lista[1].deberiaHaber, 12345);
    await expectLater(db.customStatement('UPDATE conteos_caja SET centavos = 1'), throwsA(isA<Exception>()));
    await expectLater(db.customStatement('DELETE FROM conteos_caja'), throwsA(isA<Exception>()));
    await db.close();
  });

  test('una copia v6 (de la beta 2.3) se revisa y se restaura: queda en la versión de hoy con los mismos datos', () async {
    final carpeta = await Directory.systemTemp.createTemp('mig_v7_');
    addTearDown(() => carpeta.delete(recursive: true));
    final sep = Platform.pathSeparator;
    final schema = await verifier.schemaAt(6);
    final raw = schema.rawDatabase;
    raw.execute("INSERT INTO productos (id, nombre, creado_en) VALUES ('11111111-1111-4111-8111-111111111111', 'Pan', 1)");
    raw.execute("INSERT INTO conteos_caja (id, centavos, fecha, usuario, creado_en) VALUES ('55555555-5555-4555-8555-555555555555', 500, 9, 'abuela', 9)");
    final copiaV6 = File('${carpeta.path}${sep}copia6.sqlite');
    raw.execute("VACUUM INTO '${copiaV6.path.replaceAll("'", "''")}'");
    var versionCopia = -1;
    final conSql = NativeDatabase(copiaV6, setup: (r) => versionCopia = r.userVersion);
    await conSql.ensureOpen(_Usuario());
    await conSql.close();
    expect(versionCopia, 6);

    final destino = File('${carpeta.path}${sep}tienda.sqlite');
    final actual = BaseDatos(NativeDatabase(destino));
    await actual.customSelect('SELECT 1').get();
    final rev = await revisarCopia(copiaV6, actual, destino);
    expect(rev.anotaciones, isNotNull);
    await restaurarRespaldo(actual, copiaV6, destino);
    final nueva = BaseDatos(NativeDatabase(destino));
    addTearDown(nueva.close);
    expect((await nueva.customSelect('PRAGMA user_version').getSingle()).read<int>('user_version'), 9);
    final c = await Libro(nueva).conteosCajaEntre(0, 1000);
    expect(c.single.centavos, 500);
    expect(c.single.momento, isNull);
    expect((await nueva.customSelect('SELECT count(*) AS n FROM productos').getSingle()).read<int>('n'), 1);
  });
}

class _Usuario extends QueryExecutorUser {
  @override
  int get schemaVersion => 6;
  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}
