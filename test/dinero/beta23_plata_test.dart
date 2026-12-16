// Beta 2.3, arreglos de plata (hallazgos 1, 2, 5, 8, 9 y 11 de rev-beta23). Datos INVENTADOS.
// Reglas: 1 (solo-agregar: anular es una fila nueva), 4 (stock desconocido = NULL), 6 (todo se calcula), 8 (fecha dudosa).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late Estadisticas est;
  const dia = Duration.millisecondsPerDay;
  var t = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
  late String juan, arroz;

  setUp(() async {
    t = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => t);
    est = Estadisticas(libro, reloj: () => t);
    juan = await libro.crearCuenta('Juan');
    arroz = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
    final antes = t;
    t = DateTime(2025).millisecondsSinceEpoch;
    await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1000);
    t = antes;
  });
  tearDown(() => db.close());

  Future<String> fiarMonto(int c, {int? fecha, bool dudoso = false}) async {
    await libro.registrarFiado(juan, montoSuelto: c, fecha: fecha, fechaDudosa: dudoso);
    final p = await libro.fiadosPendientes(juan);
    return p.firstWhere((f) => f.montoCentavos == c).id;
  }

  group('hallazgo 8 y 9: «No me acuerdo»', () {
    test('va primero al repartir un pago, como lo más viejo', () async {
      final hoy = await fiarMonto(2000);
      final cuaderno = await fiarMonto(5000, dudoso: true);
      final p = await libro.fiadosPendientes(juan);
      expect(p.map((f) => f.id), [cuaderno, hoy]);
      expect(p.first.fechaDudosa, isTrue);
      // Un pago de Bs 20 sin elegir: se come lo del cuaderno, no lo de hoy.
      await libro.registrarPago(juan, montoCentavos: 2000);
      final queda = {for (final f in await libro.fiadosPendientes(juan)) f.id: f.pendienteCentavos};
      expect(queda[hoy], 2000);
      expect(queda[cuaderno], 3000);
    });

    test('no sale en el historial por día (pero sí en la cuenta de la persona)', () async {
      await fiarMonto(2000);
      await fiarMonto(5000, dudoso: true);
      final h = await est.historialEntre(t - dia, t + dia);
      expect(h.length, 1);
      expect(Estadisticas.totalesPorForma(h)['todo'], 2000);
      final cuenta = await libro.movimientosDeCuenta(juan);
      expect(cuenta.length, 2);
      expect(cuenta.where((m) => m.fechaDudosa).length, 1);
      expect(await libro.saldoCuenta(juan), 7000);
    });
  });

  group('hallazgo 5: un solo stock', () {
    test('una salida con fecha dudosa no baja el stock en el anillo ni en stock()', () async {
      await libro.registrarConteo(arroz, 10);
      t += 1000;
      await libro.registrarFiado(juan, cantidades: {arroz: 8}, fechaDudosa: true);
      expect(await libro.stock(arroz), 10);
      expect((await est.anillo(arroz)).stock, 10);
      expect((await est.queComprar()), isEmpty); // no se vendió nada con fecha buena
    });

    test('anillo y stock() dicen lo mismo en cada paso', () async {
      Future<void> igual() async {
        expect((await est.anillo(arroz)).stock, await libro.stock(arroz));
      }

      await igual(); // sin contar: los dos NULL
      await libro.registrarConteo(arroz, 20);
      for (final paso in <Future<void> Function()>[
        () => libro.registrarVentaVarios({arroz: 3}),
        () => libro.registrarFiado(juan, cantidades: {arroz: 2}),
        () => libro.registrarFiado(juan, cantidades: {arroz: 5}, fechaDudosa: true),
        () => libro.registrarCompra(1000, productoId: arroz, cantidad: 4),
        () => libro.registrarFiado(juan, cantidades: {arroz: 30}, fechaDudosa: true),
        () async {
          final g = await libro.registrarVentaVarios({arroz: 1});
          await libro.anularGrupo(g, 'x');
        },
      ]) {
        t += 1000;
        await paso();
        await igual();
      }
      expect(await libro.stock(arroz), 20 - 3 - 2 + 4);
    });
  });

  group('hallazgo 2: anular un fiado que ya tiene pagos', () {
    test('un fiado con pago: se ve el pago y se puede anular los dos juntos', () async {
      final a = await fiarMonto(1000, fecha: t - 5000);
      final b = await fiarMonto(1100, fecha: t - 4000);
      await libro.registrarPago(juan, fiadoIds: [a], montoCentavos: 1000);
      final pagos = await libro.pagosDeFiado(movimientoId: a);
      expect(pagos.single.aplicadoCentavos, 1000);
      expect(pagos.single.cubreOtros, isFalse);
      await libro.anularFiado(movimientoId: a, motivo: 'se lo devolví', devolverPagos: true);
      // El otro fiado sigue debiendo entero: no se le pasó el pago.
      final p = await libro.fiadosPendientes(juan);
      expect(p.single.id, b);
      expect(p.single.pendienteCentavos, 1100);
      expect(await libro.saldoCuenta(juan), 1100);
    });

    test('«queda a su favor»: el pago sigue y el saldo se descuenta', () async {
      final a = await fiarMonto(1000, fecha: t - 5000);
      await libro.registrarPago(juan, fiadoIds: [a]);
      await libro.anularFiado(movimientoId: a, motivo: 'mal anotado');
      expect(await libro.saldoCuenta(juan), -1000);
      expect(await libro.fiadosPendientes(juan), isEmpty);
    });

    test('un pago que cubría otros fiados no se anula entero', () async {
      final a = await fiarMonto(1000, fecha: t - 5000);
      final b = await fiarMonto(1100, fecha: t - 4000);
      await libro.registrarPago(juan, fiadoIds: [a, b], montoCentavos: 1500);
      final pagos = await libro.pagosDeFiado(movimientoId: a);
      expect(pagos.single.cubreOtros, isTrue);
      await expectLater(
        libro.anularFiado(movimientoId: a, motivo: 'x', devolverPagos: true),
        throwsA(isA<ReglaRota>()),
      );
      // Todo o nada: no quedó anulado nada.
      expect((await libro.fiadosPendientes(juan)).single.id, b);
      expect(await libro.saldoCuenta(juan), 600);
    });

    test('una venta fiada de varios renglones se anula entera con su pago', () async {
      final g = await libro.registrarFiado(juan, cantidades: {arroz: 2}, montoSuelto: 500);
      final ids = [for (final f in await libro.fiadosPendientes(juan)) f.id];
      await libro.registrarPago(juan, fiadoIds: ids);
      final pagos = await libro.pagosDeFiado(grupoId: g);
      expect(pagos.single.aplicadoCentavos, 2500);
      await libro.anularFiado(grupoId: g, motivo: 'x', devolverPagos: true);
      expect(await libro.saldoCuenta(juan), 0);
      await expectLater(libro.anularFiado(grupoId: g, motivo: 'x'), throwsA(isA<ReglaRota>()));
    });
  });

  group('hallazgo 1: la caja suma justo lo que se lista', () {
    test('el desglose de billetes suma el número de arriba', () async {
      final base = DateTime(2026, 12, 14, 9).millisecondsSinceEpoch;
      t = base;
      await libro.registrarVentaVarios({arroz: 9}); // antes del conteo: no entra en el tramo
      t = base + 1000;
      await libro.registrarConteoCaja(50000);
      final conteo = (await libro.ultimoConteoCaja())!;
      t = base + dia; // martes 15
      await libro.registrarVentaVarios({arroz: 2}); // billetes +20
      final qr = await libro.registrarVentaVarios({arroz: 1}, medio: MedioPago.qr); // no toca el cajón
      await libro.registrarFiado(juan, cantidades: {arroz: 4}); // no toca el cajón
      await libro.registrarSalida(arroz, 1, tipo: TipoSalida.consumoPropio, cuentaId: await libro.cuentaPropia());
      await libro.registrarCompra(700, productoId: arroz, cantidad: 3); // −7
      await libro.registrarGasto(300); // −3
      await libro.registrarCobro(juan, 1000); // billetes +10
      await libro.registrarCobro(juan, 400, medio: MedioPago.qr); // no toca el cajón
      final anulada = await libro.registrarVentaVarios({arroz: 5});
      await libro.anularGrupo(anulada, 'me equivoqué'); // no cuenta
      t += 1000;

      final esperada = (await libro.cajaEsperada())!;
      expect(esperada, 50000 + 2000 + 1000 - 700 - 300);
      final desde = conteo.fecha + 1;
      final movs = await libro.movimientosEntre(desde, t + 1);
      final enQr = {
        for (final v in await est.historialEntre(desde, t + 1))
          if (v.forma == 'qr') v.clave,
      };
      var suma = conteo.centavos;
      final noMueven = <String>[];
      for (final m in movs) {
        final esQr = enQr.contains(m.grupoId ?? m.id);
        suma += efectoEnBilletes(m, qr: esQr);
        if (!mueveBilletes(m, qr: esQr)) noMueven.add(m.tipo);
      }
      expect(suma, esperada);
      expect(enQr, contains(qr));
      // Lo que no toca el cajón (QR, fiado, casa) queda aparte.
      expect(noMueven.toSet(), {'venta', 'fiado', 'consumo_propio', 'cobro'});
      expect(movs.every((m) => m.fecha! > conteo.fecha), isTrue);
    });
  });

  group('hallazgo 11: «Alcanza para N días» por producto', () {
    test('un producto recién cargado cuenta sus días, no los de la tienda', () async {
      // La tienda tiene más de 14 días de ventas con otro producto.
      final otro = await libro.crearProducto('Otro', estado: EstadoProducto.activo);
      t = DateTime(2026, 11, 1).millisecondsSinceEpoch;
      await libro.nuevoPrecio(otro, esVenta: true, centavos: 100);
      await libro.registrarVentaVarios({otro: 1});
      t = DateTime(2026, 12, 15, 8).millisecondsSinceEpoch;
      await libro.registrarConteo(arroz, 14);
      t += 1000;
      await libro.registrarVentaVarios({arroz: 7}); // quedan 7, vendió 7 hoy
      t = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
      final c = (await est.queComprar()).singleWhere((c) => c.producto.id == arroz);
      expect(c.stock, 7);
      expect(c.diasAlcanza, 7); // 7 en el mínimo de 7 días = 1 por día: no 14, como daba con los días de la tienda
      expect(c.recienCargado, isTrue);
    });

    test('con 7 días o más de historia no es aproximado; el tope es 14', () async {
      t = DateTime(2026, 12, 1, 8).millisecondsSinceEpoch;
      await libro.registrarConteo(arroz, 101);
      t += 1000;
      await libro.registrarVentaVarios({arroz: 1}); // hace más de 14 días
      t = DateTime(2026, 12, 14, 8).millisecondsSinceEpoch;
      await libro.registrarVentaVarios({arroz: 28}); // 28 en 14 días: 2 por día; quedan 72
      t = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
      final c = (await est.queComprar()).single;
      expect(c.recienCargado, isFalse);
      expect(c.diasAlcanza, 72 * 14 ~/ 28);
    });

    test('el que está en 0 y alguna vez se vendió sale primero, aunque no haya ventas en 14 días', () async {
      t = DateTime(2026, 11, 1, 8).millisecondsSinceEpoch;
      await libro.registrarConteo(arroz, 5);
      t += 1000;
      await libro.registrarVentaVarios({arroz: 5});
      final nunca = await libro.crearProducto('Nunca vendido', estado: EstadoProducto.activo);
      await libro.registrarConteo(nunca, 0);
      final lento = await libro.crearProducto('Lento', estado: EstadoProducto.activo);
      t = DateTime(2026, 12, 1, 8).millisecondsSinceEpoch;
      await libro.nuevoPrecio(lento, esVenta: true, centavos: 100);
      await libro.registrarConteo(lento, 500);
      t = DateTime(2026, 12, 10).millisecondsSinceEpoch;
      await libro.registrarVentaVarios({lento: 5});
      t = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
      final r = await est.queComprar();
      expect(r.first.producto.id, arroz);
      expect((r.first.stock, r.first.diasAlcanza), (0, 0));
      expect(r.any((c) => c.producto.id == nunca), isFalse);
    });
  });
}
