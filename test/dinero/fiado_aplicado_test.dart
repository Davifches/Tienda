// Beta 2.3: qué fiado paga cada pago (v6, tabla cobro_fiados). Datos INVENTADOS.
// Reglas: 1 (solo-agregar), 5 (centavos), 6 (el saldo se calcula de los movimientos), 8 (fecha dudosa).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var reloj = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
  late String cuenta, otra, arroz;

  setUp(() async {
    reloj = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => reloj);
    cuenta = await libro.crearCuenta('Juana Pérez');
    otra = await libro.crearCuenta('Otra Persona');
    arroz = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1000);
  });
  tearDown(() => db.close());

  Future<String> fiarMonto(int c, {int? fecha, String? cta}) async {
    await libro.registrarFiado(cta ?? cuenta, montoSuelto: c, fecha: fecha);
    final p = await libro.fiadosPendientes(cta ?? cuenta);
    return p.firstWhere((f) => f.montoCentavos == c).id;
  }

  Future<void> insertarUnion(String cobro, String fiado, int monto) =>
      db.customStatement(
        "INSERT INTO cobro_fiados (id, cobro_id, fiado_id, monto_centavos, creado_en) "
        "VALUES ('${'a' * 8}-aaaa-4aaa-8aaa-${'0' * 8}${monto.toString().padLeft(4, '0')}', '$cobro', '$fiado', $monto, 1)",
      );

  test('el pago elegido baja solo ese fiado y el saldo sigue siendo la suma de movimientos', () async {
    final a = await fiarMonto(1000, fecha: reloj - 5000);
    final b = await fiarMonto(2000, fecha: reloj - 4000);
    await libro.registrarPago(cuenta, fiadoIds: [b]);
    final p = await libro.fiadosPendientes(cuenta);
    expect(p.map((f) => f.id), [a]);
    expect(p.single.pendienteCentavos, 1000);
    expect(await libro.saldoCuenta(cuenta), 1000);
  });

  test('pagar una parte: la plata se reparte del fiado más viejo al más nuevo', () async {
    final a = await fiarMonto(1000, fecha: reloj - 5000);
    final b = await fiarMonto(2000, fecha: reloj - 4000);
    await libro.registrarPago(cuenta, fiadoIds: [a, b], montoCentavos: 1500);
    final p = {for (final f in await libro.fiadosPendientes(cuenta)) f.id: f.pendienteCentavos};
    expect(p.containsKey(a), isFalse);
    expect(p[b], 1500);
    expect(await libro.saldoCuenta(cuenta), 1500);
  });

  test('no se paga más de lo que falta, y un pago rechazado no deja nada escrito', () async {
    final a = await fiarMonto(1000);
    await expectLater(
      libro.registrarPago(cuenta, fiadoIds: [a], montoCentavos: 1001),
      throwsA(isA<ReglaRota>()),
    );
    final n = await db.customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'cobro'").getSingle();
    expect(n.read<int>('n'), 0);
    expect(await libro.saldoCuenta(cuenta), 1000);
  });

  test('la base rechaza aplicar a un fiado más de lo que falta', () async {
    final a = await fiarMonto(1000);
    final b = await fiarMonto(5000);
    final cobro = await libro.registrarCobro(cuenta, 3000);
    await insertarUnion(cobro, a, 600);
    await expectLater(insertarUnion(cobro, a, 500), throwsA(anything)); // 600 + 500 > 1000
    await insertarUnion(cobro, a, 400); // justo
    await insertarUnion(cobro, b, 2000); // 600+400+2000 = 3000 = lo que entró
  });

  test('la base rechaza que lo aplicado supere el pago', () async {
    final b = await fiarMonto(5000);
    final cobro = await libro.registrarCobro(cuenta, 3000);
    await insertarUnion(cobro, b, 2500);
    await expectLater(insertarUnion(cobro, b, 501), throwsA(anything));
  });

  test('la base rechaza unir un pago con un fiado de otra persona', () async {
    final deOtra = await fiarMonto(1000, cta: otra);
    final cobro = await libro.registrarCobro(cuenta, 1000);
    await expectLater(insertarUnion(cobro, deOtra, 1000), throwsA(anything));
  });

  test('la tabla es solo-agregar: ni UPDATE ni DELETE ni REPLACE', () async {
    final a = await fiarMonto(1000);
    await libro.registrarPago(cuenta, fiadoIds: [a]);
    for (final sql in [
      'UPDATE cobro_fiados SET monto_centavos = 1',
      'DELETE FROM cobro_fiados',
      "INSERT OR REPLACE INTO cobro_fiados (id, cobro_id, fiado_id, monto_centavos, creado_en) "
          "SELECT id, cobro_id, fiado_id, 1, 1 FROM cobro_fiados",
    ]) {
      await expectLater(db.customStatement(sql), throwsA(anything), reason: sql);
    }
    final n = await db.customSelect('SELECT sum(monto_centavos) AS s FROM cobro_fiados').getSingle();
    expect(n.read<int>('s'), 1000);
  });

  test('anular un pago deja pendientes otra vez sus fiados', () async {
    final a = await fiarMonto(1000, fecha: reloj - 5000);
    final cobro = await libro.registrarPago(cuenta, fiadoIds: [a]);
    expect(await libro.fiadosPendientes(cuenta), isEmpty);
    await libro.anular(cobro, 'me equivoqué');
    final p = await libro.fiadosPendientes(cuenta);
    expect(p.single.pendienteCentavos, 1000);
    expect(await libro.saldoCuenta(cuenta), 1000);
    // y se puede volver a pagar
    await libro.registrarPago(cuenta, fiadoIds: [a]);
    expect(await libro.saldoCuenta(cuenta), 0);
  });

  test('anular un fiado que ya tenía pago no pierde ni inventa plata', () async {
    final a = await fiarMonto(1000, fecha: reloj - 5000);
    final b = await fiarMonto(2000, fecha: reloj - 4000);
    await libro.registrarPago(cuenta, fiadoIds: [a]);
    expect(await libro.saldoCuenta(cuenta), 2000);
    await libro.anular(a, 'era de otra persona');
    // El saldo es la suma de lo vigente: 2000 de fiado − 1000 cobrado = 1000 (el pago sigue valiendo).
    expect(await libro.saldoCuenta(cuenta), 1000);
    // Lo pendiente nunca supera el saldo ni se inventa: la plata ya cobrada se aplica al fiado que queda.
    final p = await libro.fiadosPendientes(cuenta);
    expect(p.map((f) => f.id), [b]);
    expect(p.single.pendienteCentavos, 1000);
    expect(p.fold<int>(0, (s, f) => s + f.pendienteCentavos), await libro.saldoCuenta(cuenta));
  });

  test('pagos viejos sin detalle se reparten al calcular, sin escribir nada', () async {
    final a = await fiarMonto(1000, fecha: reloj - 5000);
    final b = await fiarMonto(2000, fecha: reloj - 4000);
    await libro.registrarCobro(cuenta, 1500); // como en la 2.2: sin saber qué paga
    final p = {for (final f in await libro.fiadosPendientes(cuenta)) f.id: f.pendienteCentavos};
    expect(p.containsKey(a), isFalse);
    expect(p[b], 1500);
    final n = await db.customSelect('SELECT count(*) AS n FROM cobro_fiados').getSingle();
    expect(n.read<int>('n'), 0);
    expect(await libro.saldoCuenta(cuenta), 1500);
  });

  test('fiado de varios productos: queda con su grupo y se anula entero', () async {
    final g = await libro.registrarFiado(cuenta, cantidades: {arroz: 2}, montoSuelto: 500);
    final p = await libro.fiadosPendientes(cuenta);
    expect(p.length, 2);
    expect(p.map((f) => f.grupoId).toSet(), {g});
    await libro.anularGrupo(g, 'mal anotado');
    expect(await libro.fiadosPendientes(cuenta), isEmpty);
    expect(await libro.saldoCuenta(cuenta), 0);
  });

  group('fiado viejo del cuaderno', () {
    test('con otro día queda en ese día, no en el de hoy', () async {
      final ayer = reloj - 3 * 86400000;
      await libro.registrarFiado(cuenta, montoSuelto: 700, fecha: ayer);
      final r = await libro.resumenEntre(reloj - 3600000, reloj + 3600000);
      expect(r.fiado, 0);
      final m = (await libro.movimientosDeCuenta(cuenta)).single;
      expect(m.fecha, ayer);
      expect(m.fechaDudosa, isFalse);
    });

    test('«No me acuerdo»: la fecha queda marcada para revisar, no entra en la caja ni en la cuenta de hoy', () async {
      await libro.registrarFiado(cuenta, montoSuelto: 700, fechaDudosa: true);
      final m = (await libro.movimientosDeCuenta(cuenta)).single;
      expect(m.fechaDudosa, isTrue);
      expect(await libro.porRevisarFecha(), 1);
      final r = await libro.resumenEntre(reloj - 3600000, reloj + 3600000);
      expect(r.fiado, 0);
      expect(await libro.saldoCuenta(cuenta), 700); // pero la deuda sí cuenta
    });

    test('un fiado viejo con producto no baja el stock contado después', () async {
      await libro.registrarConteo(arroz, 10);
      reloj += 1000; // pasa el tiempo después de contar
      await libro.registrarFiado(cuenta, cantidades: {arroz: 3}, fecha: reloj - 3 * 86400000);
      expect(await libro.stock(arroz), 10);
      await libro.registrarFiado(cuenta, cantidades: {arroz: 1}, fechaDudosa: true);
      expect(await libro.stock(arroz), 10);
      await libro.registrarFiado(cuenta, cantidades: {arroz: 2}); // hoy: sí baja
      expect(await libro.stock(arroz), 8);
    });

    test('no se anota un fiado con fecha del futuro', () async {
      await expectLater(
        libro.registrarFiado(cuenta, montoSuelto: 700, fecha: reloj + 3 * 86400000),
        throwsA(isA<ReglaRota>()),
      );
    });
  });

  group('nombres parecidos', () {
    test('sin tildes, mayúsculas ni espacios de más', () async {
      for (final n in ['juana perez', '  JUANA   Pérez ', 'Juana Perez']) {
        final r = await libro.clientesParecidos(n);
        expect(r.map((c) => c.nombre), ['Juana Pérez'], reason: n);
      }
    });
    test('una letra de diferencia o un nombre dentro del otro', () async {
      expect((await libro.clientesParecidos('Juana Peres')).length, 1);
      expect((await libro.clientesParecidos('Juana')).length, 1);
    });
    test('uno distinto no avisa', () async {
      expect(await libro.clientesParecidos('Pedro Gómez'), isEmpty);
    });
  });
}
