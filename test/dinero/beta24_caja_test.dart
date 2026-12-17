// Beta 2.4: conteo de caja con momento y billetes, «debería haber» calculado, estado del día. Datos INVENTADOS.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var t = 0;
  final hoy = DateTime(2026, 12, 10, 8).millisecondsSinceEpoch;
  int hora(int h, [int m = 0, int dias = 0]) => DateTime(2026, 12, 10 + dias, h, m).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    t = hoy;
    libro = Libro(db, reloj: () => t);
  });
  tearDown(() => db.close());

  Future<int> filas(String tabla) async => (await db.customSelect('SELECT count(*) AS n FROM $tabla').getSingle()).read<int>('n');

  group('registrarConteoCaja', () {
    test('sigue funcionando como antes (sin momento ni billetes)', () async {
      await libro.registrarConteoCaja(5000, nota: 'a mano');
      final c = (await libro.conteosCajaEntre(0, hoy + 1000)).single;
      expect(c.centavos, 5000);
      expect(c.momento, isNull);
      expect(c.billetes, isEmpty);
      expect(c.deberiaHaber, isNull);
      expect(c.diferencia, isNull);
      expect(await libro.cajaEsperada(), 5000);
    });

    test('guarda momento y billetes; la suma tiene que dar', () async {
      await libro.registrarConteoCaja(
        17250,
        momento: MomentoCaja.abrir,
        billetes: {10000: 1, 5000: 1, 2000: 1, 200: 1, 50: 1, 0 + 10: 0},
      );
      final c = (await libro.conteosCajaEntre(0, hoy + 1000)).single;
      expect(c.momento, MomentoCaja.abrir);
      expect(c.billetes, {10000: 1, 5000: 1, 2000: 1, 200: 1, 50: 1});
      expect(await filas('conteo_billetes'), 5); // la cantidad 0 no se guarda
    });

    test('billetes que no suman → ReglaRota y no queda NADA guardado', () async {
      await expectLater(
        libro.registrarConteoCaja(1000, billetes: {500: 1}),
        throwsA(isA<ReglaRota>()),
      );
      expect(await filas('conteos_caja'), 0);
      expect(await filas('conteo_billetes'), 0);
    });

    test('denominación inexistente o cantidad negativa → ReglaRota', () async {
      await expectLater(libro.registrarConteoCaja(300, billetes: {300: 1}), throwsA(isA<ReglaRota>()));
      await expectLater(libro.registrarConteoCaja(0, billetes: {100: -1}), throwsA(isA<ReglaRota>()));
      expect(await filas('conteos_caja'), 0);
    });

    test('billetes vacío con 0 centavos es válido; con plata no', () async {
      await libro.registrarConteoCaja(0, billetes: {});
      await expectLater(libro.registrarConteoCaja(100, billetes: {}), throwsA(isA<ReglaRota>()));
    });

    test('la base protege: sin editar, sin borrar, sin momento inventado, sin duplicar billete', () async {
      final id = await libro.registrarConteoCaja(1000, momento: MomentoCaja.cerrar, billetes: {1000: 1});
      await expectLater(db.customStatement("UPDATE conteo_billetes SET cantidad = 9"), throwsA(isA<Exception>()));
      await expectLater(db.customStatement("DELETE FROM conteo_billetes"), throwsA(isA<Exception>()));
      await expectLater(db.customStatement("UPDATE conteos_caja SET momento = 'abrir'"), throwsA(isA<Exception>()));
      await expectLater(db.customStatement("DELETE FROM conteos_caja"), throwsA(isA<Exception>()));
      await expectLater(
        db.customStatement(
          "INSERT INTO conteos_caja (id, centavos, fecha, usuario, creado_en, momento) "
          "VALUES ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 1, 1, 'abuela', 1, 'mañana')",
        ),
        throwsA(isA<Exception>()),
      );
      await expectLater(
        db.customStatement(
          "INSERT INTO conteo_billetes (id, conteo_id, denominacion_centavos, cantidad, creado_en) "
          "VALUES ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', '$id', 1000, 1, 1)",
        ),
        throwsA(isA<Exception>()), // ya hay un billete de 10 para ese conteo
      );
      await expectLater(
        db.customStatement(
          "INSERT INTO conteo_billetes (id, conteo_id, denominacion_centavos, cantidad, creado_en) "
          "VALUES ('cccccccc-cccc-4ccc-8ccc-cccccccccccc', '$id', 300, 1, 1)",
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('debería haber (calculado, nunca guardado)', () {
    test('conteo previo + efectivo entre medio; el QR no suma; diferencia con signo', () async {
      final p = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 100);
      t = hora(8);
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir, billetes: {10000: 1});
      t = hora(10);
      await libro.registrarMontoSuelto(1500); // efectivo
      t = hora(11);
      await libro.registrarMontoSuelto(700, medio: MedioPago.qr); // QR: no es efectivo
      t = hora(12);
      await libro.registrarGasto(300);
      t = hora(18);
      await libro.registrarConteoCaja(11000, momento: MomentoCaja.cerrar);
      final v = await libro.conteosCajaEntre(hora(0), hora(0, 0, 1));
      expect(v.map((c) => c.momento), [MomentoCaja.abrir, MomentoCaja.cerrar]);
      expect(v[0].deberiaHaber, isNull);
      expect(v[1].deberiaHaber, 10000 + 1500 - 300);
      expect(v[1].diferencia, 11000 - 11200); // faltan 2
      // Nada del «debería haber» está guardado.
      final cols = await db.customSelect("SELECT name FROM pragma_table_info('conteos_caja')").get();
      expect(cols.map((c) => c.read<String>('name')), isNot(contains('debería_haber')));
      expect(cols.length, 7);
    });

    test('un movimiento anulado no cuenta', () async {
      t = hora(8);
      await libro.registrarConteoCaja(1000);
      t = hora(9);
      final id = await libro.registrarMontoSuelto(500);
      t = hora(10);
      await libro.anular(id, 'me equivoqué');
      t = hora(11);
      await libro.registrarConteoCaja(1000);
      final v = await libro.conteosCajaEntre(hora(0), hora(0, 0, 1));
      expect(v.last.deberiaHaber, 1000);
      expect(v.last.diferencia, 0);
    });

    test('cajaEsperada sigue igual: último conteo + lo posterior', () async {
      t = hora(8);
      await libro.registrarConteoCaja(2000);
      t = hora(9);
      await libro.registrarMontoSuelto(300);
      t = hora(10);
      expect(await libro.cajaEsperada(), 2300);
    });
  });

  group('cajaDelDia', () {
    Future<void> contar(int h, MomentoCaja? m, int c, {int m_ = 0, int dias = 0}) async {
      t = hora(h, m_, dias);
      await libro.registrarConteoCaja(c, momento: m);
    }

    test('día sin conteos: toca abrir', () async {
      final e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.tocaAbrir, isTrue);
      expect(e.tocaCerrar, isFalse);
      expect(e.apertura, isNull);
      expect(e.anterior, isNull);
    });

    test('abrió: toca cerrar; cerró: ya no toca nada', () async {
      await contar(8, MomentoCaja.abrir, 5000);
      var e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.tocaAbrir, isFalse);
      expect(e.tocaCerrar, isTrue);
      await contar(19, MomentoCaja.cerrar, 6000);
      e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.cerrada, isTrue);
      expect(e.tocaCerrar, isFalse);
      expect(e.apertura!.centavos, 5000);
      expect(e.cierre!.centavos, 6000);
    });

    test('abrió dos veces: vale la última', () async {
      await contar(8, MomentoCaja.abrir, 5000);
      await contar(9, MomentoCaja.abrir, 5500);
      final e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.apertura!.centavos, 5500);
    });

    test('se olvidó de abrir y cerró: cerró sin abrir, el día queda cerrado', () async {
      await contar(19, MomentoCaja.cerrar, 6000);
      final e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.apertura, isNull);
      expect(e.cierre!.centavos, 6000);
      expect(e.tocaAbrir, isFalse);
      expect(e.tocaCerrar, isFalse);
    });

    test('cerró y volvió a abrir: ese cierre ya no vale, toca cerrar de nuevo', () async {
      await contar(8, MomentoCaja.abrir, 5000);
      await contar(14, MomentoCaja.cerrar, 6000);
      await contar(16, MomentoCaja.abrir, 6100);
      var e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.apertura!.centavos, 6100);
      expect(e.cierre, isNull);
      expect(e.tocaCerrar, isTrue);
      await contar(20, MomentoCaja.cerrar, 7000);
      e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.cierre!.centavos, 7000);
    });

    test('«anterior» es el último conteo de días anteriores, y el «debería haber» sale de él', () async {
      await contar(19, MomentoCaja.cerrar, 6000, dias: -1);
      t = hora(21, 0, -1);
      await libro.registrarMontoSuelto(400); // después de cerrar ayer
      await contar(8, MomentoCaja.abrir, 6400);
      final e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.anterior!.centavos, 6000);
      expect(e.anterior!.momento, MomentoCaja.cerrar);
      expect(e.apertura!.deberiaHaber, 6400);
      expect(e.apertura!.diferencia, 0);
      // Y los conteos de ayer no cuentan como de hoy.
      expect((await libro.cajaDelDia(DateTime(2026, 12, 9))).cierre!.centavos, 6000);
      expect((await libro.cajaDelDia(DateTime(2026, 12, 9))).anterior, isNull);
    });

    test('un conteo sin momento no abre ni cierra', () async {
      await contar(8, null, 5000);
      await contar(9, MomentoCaja.otro, 5100);
      final e = await libro.cajaDelDia(DateTime(2026, 12, 10));
      expect(e.tocaAbrir, isTrue);
    });

    test('sin parámetro usa el día del reloj', () async {
      await contar(8, MomentoCaja.abrir, 5000);
      t = hora(12);
      expect((await libro.cajaDelDia()).apertura!.centavos, 5000);
    });
  });
}
