// Beta 2.4: deudas viejas del cuaderno. Suman a lo que debe, pero no son venta de hoy. Datos INVENTADOS.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late Estadisticas est;
  var t = 0;
  final base = DateTime(2026, 12, 10, 12).millisecondsSinceEpoch;
  late String pan, ana;

  setUp(() async {
    db = BaseDatos(NativeDatabase.memory());
    t = base;
    libro = Libro(db, reloj: () => t);
    est = Estadisticas(libro, reloj: () => t);
    pan = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(pan, esVenta: true, centavos: 1000, vigenteDesde: 0);
    ana = await libro.crearCuenta('Cliente 1');
    t += 10;
    await libro.registrarConteo(pan, 10);
    t += 10;
  });
  tearDown(() => db.close());

  test('suma a lo que debe la persona, al precio de hoy, con nota visible', () async {
    final g = await libro.registrarDelCuaderno(ana, cantidades: {pan: 2}, montoSuelto: 500);
    expect(await libro.saldoCuenta(ana), 2500);
    final movs = await libro.movimientosDeCuenta(ana);
    expect(movs.length, 2);
    expect(movs.every((m) => (m.nota ?? '').startsWith(notaDelCuaderno)), isTrue);
    expect(movs.every((m) => m.grupoId == g), isTrue);
  });

  test('la nota que escribe la persona se agrega sin perder la marca', () async {
    await libro.registrarDelCuaderno(ana, montoSuelto: 300, nota: 'página 4');
    final m = (await libro.movimientosDeCuenta(ana)).single;
    expect(m.nota, 'Del cuaderno: página 4');
  });

  test('NO cuenta como vendido: ni resumen, ni comoVa, ni más vendidos, ni qué comprar, ni qué se vendió', () async {
    await libro.registrarDelCuaderno(ana, cantidades: {pan: 3}, montoSuelto: 700);
    final r = await libro.resumenEntre(base - 1000, base + 100000);
    expect(r.fiado, 0);
    expect(r.ventas, 0);
    final c = await est.comoVa(semana: false);
    expect(c.totalCentavos, 0);
    expect(c.masVendidos, isEmpty);
    expect(await libro.masVendidos(), isEmpty);
    expect((await est.queComprar()).where((x) => x.vendidosSemana > 0 || x.vendidos14 > 0), isEmpty);
    expect(await est.vendidoEntre(base - 1000, base + 100000), isEmpty);
    final h = await est.historialEntre(base - 1000, base + 100000);
    expect(Estadisticas.totalesPorForma(h)['todo'], 0);
  });

  test('no toca la caja y no baja el stock', () async {
    await libro.registrarDelCuaderno(ana, cantidades: {pan: 4}, montoSuelto: 900);
    expect(await libro.cajaEntre(base - 1000, base + 100000), 0);
    expect(await libro.stock(pan), 10);
    expect((await est.anillo(pan)).stock, 10);
    // Una venta de verdad sí baja el stock.
    t += 10;
    await libro.registrarSalida(pan, 1);
    expect(await libro.stock(pan), 9);
  });

  test('una venta normal al lado sí cuenta, y el cuaderno no se mezcla', () async {
    await libro.registrarDelCuaderno(ana, cantidades: {pan: 3});
    t += 10;
    await libro.registrarSalida(pan, 2);
    final c = await est.comoVa(semana: false);
    expect(c.totalCentavos, 2000);
    final v = await est.vendidoEntre(base - 1000, base + 100000);
    expect(v.single.cantidad, 2);
    expect(await libro.saldoCuenta(ana), 3000);
  });

  test('se paga con registrarPago como cualquier fiado', () async {
    await libro.registrarDelCuaderno(ana, cantidades: {pan: 2}); // 2000
    t += 10;
    final pend = await libro.fiadosPendientes(ana);
    expect(pend.single.pendienteCentavos, 2000);
    await libro.registrarPago(ana, montoCentavos: 1500);
    expect(await libro.saldoCuenta(ana), 500);
    expect((await libro.fiadosPendientes(ana)).single.pendienteCentavos, 500);
    t += 10;
    await libro.registrarPago(ana);
    expect(await libro.saldoCuenta(ana), 0);
  });

  test('se anula como cualquier fiado y queda el historial', () async {
    final g = await libro.registrarDelCuaderno(ana, cantidades: {pan: 2}, montoSuelto: 500);
    await libro.anularFiado(grupoId: g, motivo: 'estaba repetida');
    expect(await libro.saldoCuenta(ana), 0);
    expect((await libro.movimientosDeCuenta(ana)).where((m) => !m.anulado), isEmpty);
    expect((await db.customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'anulacion'").getSingle()).read<int>('n'), 2);
  });

  test('pide algo y valida la cuenta', () async {
    await expectLater(libro.registrarDelCuaderno(ana), throwsA(isA<ReglaRota>()));
    final propia = await libro.cuentaPropia();
    await expectLater(libro.registrarDelCuaderno(propia, montoSuelto: 100), throwsA(isA<ReglaRota>()));
  });

  test('producto sin precio de venta: avisa y no deja nada a medias', () async {
    final sin = await libro.crearProducto('Sin precio', estado: EstadoProducto.activo);
    await expectLater(libro.registrarDelCuaderno(ana, montoSuelto: 100, cantidades: {sin: 1}), throwsA(isA<ReglaRota>()));
    expect(await libro.saldoCuenta(ana), 0);
  });
}
