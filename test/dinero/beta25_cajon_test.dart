// Beta 2.5: la caja por billetes, el vuelto con lo que hay, plata puesta o prestada, pausas, pedidos y llegadas.
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/dinero/cajon.dart';
import 'package:tienda/dinero/dinero.dart';

/// La cuenta de piezas hecha a lo bruto, para comparar.
int? _minimo(int monto, Map<int, int> hay, [int i = 0]) {
  if (monto == 0) return 0;
  if (i == denominaciones.length) return null;
  final d = denominaciones[i];
  int? mejor;
  for (var n = 0; n <= (hay[d] ?? 0) && n * d <= monto; n++) {
    final r = _minimo(monto - n * d, hay, i + 1);
    if (r != null && (mejor == null || r + n < mejor)) mejor = r + n;
  }
  return mejor;
}

void main() {
  final rota = throwsA(isA<ReglaRota>());

  group('darCon', () {
    test('usa solo lo que hay', () {
      expect(darCon(4700, {2000: 2, 500: 1, 200: 1}), {2000: 2, 500: 1, 200: 1});
      expect(darCon(4700, {5000: 3, 100: 2}), null);
      expect(darCon(0, {}), <int, int>{});
      expect(darCon(5, {10: 3}), null);
    });
    test('el más grande no siempre sirve: 60 con un 50 y tres 20', () {
      expect(darCon(6000, {5000: 1, 2000: 3}), {2000: 3});
    });
    test('igual que probar todas las combinaciones, con la menor cantidad de piezas', () {
      final azar = Random(25);
      for (var i = 0; i < 400; i++) {
        final hay = {
          for (final d in denominaciones)
            if (azar.nextBool()) d: azar.nextInt(4),
        };
        final monto = (azar.nextInt(2000) + 1) * 10;
        final r = darCon(monto, hay);
        final bruto = _minimo(monto, hay);
        expect(r?.values.fold<int>(0, (s, n) => s + n), bruto, reason: '$monto con $hay');
        if (r != null) {
          expect(sumaPiezas(r), monto);
          for (final e in r.entries) {
            expect(e.value, lessThanOrEqualTo(hay[e.key] ?? 0));
          }
        }
      }
    });
  });

  group('vueltoFacilConCaja', () {
    test('53 con 100: pide 3 si en la caja hay un 50', () {
      final r = vueltoFacilConCaja(5300, 10000, {5000: 1, 2000: 2, 500: 1, 200: 1});
      expect(r.first.pedir, 300);
      expect(r.first.vuelto, 5000);
      expect(r.first.piezas, {5000: 1});
    });
    test('sin ningún 50 no lo promete', () {
      for (final i in vueltoFacilConCaja(5300, 10000, {2000: 2, 500: 1, 200: 1})) {
        expect(i.piezas.containsKey(5000), false);
      }
      expect(vueltoFacilConCaja(5300, 10000, {}), isEmpty);
    });
    test('si no puede dar el vuelto justo, ofrece el pedido que lo resuelve', () {
      final hay = {5000: 1};
      expect(darCon(4700, juntar(hay, piezasProbables(10000))), null);
      expect(vueltoFacilConCaja(5300, 10000, hay).single.pedir, 300);
    });
  });

  group('Cajon', () {
    test('rompe un billete grande si no hay justo y la suma no cambia', () {
      final c = Cajon({10000: 1}).sale(3000)!;
      expect(c.total, 7000);
      expect(c.piezas, {5000: 1, 2000: 1});
    });
    test('salir más de lo que hay no inventa nada', () {
      expect(Cajon({1000: 1}).sale(1010), null);
    });
    test('centavos sueltos', () {
      final c = Cajon({1000: 1}).sale(435)!;
      expect(c.total, 565);
      expect(c.entra(435).total, 1000);
      expect(c.entra(435).suelto, 0);
    });
    test('mil entradas y salidas al azar: siempre suma justo y nunca hay piezas negativas', () {
      final azar = Random(7);
      var c = Cajon({2000: 3, 500: 4});
      var suma = c.total;
      for (var i = 0; i < 1000; i++) {
        final m = azar.nextInt(9000) + 1;
        if (azar.nextBool()) {
          c = c.entra(m);
          suma += m;
        } else {
          final n = c.sale(m);
          expect(n == null, m > suma);
          if (n == null) continue;
          c = n;
          suma -= m;
        }
        expect(c.total, suma);
        expect(c.piezas.values.every((n) => n > 0), true);
        expect(c.suelto, inInclusiveRange(0, 9));
      }
    });
  });

  group('libro', () {
    late BaseDatos db;
    late Libro libro;
    late Estadisticas est;
    late int ahora;
    late String pan, coca;

    setUp(() async {
      ahora = DateTime(2026, 12, 17, 8).millisecondsSinceEpoch;
      db = BaseDatos(NativeDatabase.memory());
      libro = Libro(db, reloj: () => ahora++);
      est = Estadisticas(libro, reloj: () => ahora);
      pan = await libro.crearProducto('Pan');
      coca = await libro.crearProducto('Coca-Cola 2 L');
      await libro.nuevoPrecio(pan, esVenta: true, centavos: 5300);
      await libro.nuevoPrecio(coca, esVenta: true, centavos: 1300);
    });
    tearDown(() => db.close());

    Future<void> cuadra() async {
      expect((await libro.cajonEstimado())?.total, await libro.cajaEsperada());
    }

    test('sin conteo, o contando solo el total, no se sabe qué billetes hay', () async {
      expect(await libro.cajonEstimado(), null);
      await libro.registrarConteoCaja(5000);
      expect(await libro.cajonEstimado(), null);
    });

    test('53 con 100 y 3 más: entra el 100 y las monedas, sale el 50', () async {
      await libro.registrarConteoCaja(5700, momento: MomentoCaja.abrir, billetes: {5000: 1, 500: 1, 200: 1});
      final g = await libro.registrarVentaVarios({pan: 1});
      await libro.registrarPagoVenta(g, 10000);
      await libro.registrarPagoVenta(g, 10300);
      final c = (await libro.cajonEstimado())!;
      expect(c.piezas, {10000: 1, 500: 1, 200: 2, 100: 1});
      await cuadra();
    });

    test('venta, QR, gasto, fiado cobrado, plata y anulaciones: siempre suma lo mismo que debería haber', () async {
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir, billetes: {2000: 4, 1000: 2});
      final g = await libro.registrarVentaVarios({pan: 1, coca: 2});
      await libro.registrarPagoVenta(g, 10000);
      await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
      await cuadra();
      final juan = await libro.crearCuenta('Juan');
      await libro.registrarVentaVarios({coca: 1}, tipo: TipoSalida.fiado, cuentaId: juan);
      await libro.registrarCobro(juan, 500);
      await libro.registrarGasto(750);
      await cuadra();
      await libro.registrarPlataCajon(QuePlata.puso, 3000, billetes: {200: 10, 100: 10});
      expect((await libro.cajonEstimado())!.piezas[100], greaterThanOrEqualTo(10));
      final p = await libro.registrarPlataCajon(QuePlata.presto, 5000, cuentaId: juan);
      await cuadra();
      await libro.anularPlataCajon(p, 'me equivoqué');
      await libro.anularGrupo(g, 'me equivoqué');
      await cuadra();
      final r = await libro.resumenEntre(0, ahora);
      expect((r.puso, r.presto, r.saco, r.devolvieron), (3000, 0, 0, 0));
      expect(10000 + r.caja, await libro.cajaEsperada());
    });

    test('préstamo: no es fiado, baja la caja y se devuelve de a poco', () async {
      await libro.registrarConteoCaja(20000, billetes: {20000: 1});
      final ana = await libro.crearCuenta('Ana');
      await libro.registrarPlataCajon(QuePlata.presto, 5000, cuentaId: ana);
      expect(await libro.cajaEsperada(), 15000);
      expect(await libro.saldoCuenta(ana), 0);
      expect(await libro.prestadoA(ana), 5000);
      await libro.registrarPlataCajon(QuePlata.devolvio, 2000, cuentaId: ana);
      expect((await libro.prestamosPendientes()).single.saldoCentavos, 3000);
      expect(await libro.cajaEsperada(), 17000);
      await expectLater(libro.registrarPlataCajon(QuePlata.devolvio, 3001, cuentaId: ana), rota);
      final prestamo = (await libro.plataCajonEntre(0, ahora)).last;
      await expectLater(libro.anularPlataCajon(prestamo.id, 'x'), rota);
    });

    test('reglas: persona, monto, billetes que no suman, doble anulación y nada se borra', () async {
      await expectLater(libro.registrarPlataCajon(QuePlata.presto, 100), rota);
      await expectLater(
        libro.registrarPlataCajon(QuePlata.presto, 100, cuentaId: await libro.cuentaPropia()),
        rota,
      );
      await expectLater(libro.registrarPlataCajon(QuePlata.saco, 0), rota);
      await expectLater(libro.registrarPlataCajon(QuePlata.puso, 100, billetes: {200: 1}), rota);
      final id = await libro.registrarPlataCajon(QuePlata.saco, 100);
      await libro.anularPlataCajon(id, 'mal');
      await expectLater(libro.anularPlataCajon(id, 'mal'), rota);
      for (final t in ['plata_cajon', 'pausas', 'pedidos', 'pedido_lineas', 'llegadas', 'llegada_lineas']) {
        if (t == 'pausas') await libro.registrarPausa(salio: true);
        if (t == 'pedidos') await libro.registrarPedido({coca: 6});
        if (t == 'llegadas') await libro.registrarLlegada({coca: 6});
        await expectLater(db.customStatement('DELETE FROM $t'), throwsA(anything), reason: t);
        await expectLater(db.customStatement('UPDATE $t SET creado_en = 1'), throwsA(anything), reason: t);
        await expectLater(db.customStatement('INSERT OR REPLACE INTO $t SELECT * FROM $t'), throwsA(anything), reason: t);
      }
    });

    test('sale y vuelve varias veces; cerrar de verdad termina la pausa', () async {
      await libro.registrarConteoCaja(0, momento: MomentoCaja.abrir);
      expect((await libro.cajaDelDia()).afueraDesde, null);
      await libro.registrarPausa(salio: true);
      expect((await libro.cajaDelDia()).afueraDesde, isNotNull);
      expect((await libro.cajaDelDia()).tocaCerrar, true);
      await libro.registrarPausa(salio: false);
      expect((await libro.cajaDelDia()).afueraDesde, null);
      await libro.registrarPausa(salio: true);
      await libro.registrarConteoCaja(0, momento: MomentoCaja.cerrar);
      expect((await libro.cajaDelDia()).afueraDesde, null);
      await libro.registrarConteoCaja(0, momento: MomentoCaja.abrir);
      expect((await libro.cajaDelDia()).afueraDesde, null);
      expect([for (final h in await libro.horariosDelDia()) h.abre], [true, false, true, false, false, true]);
    });

    test('un pedido no mueve nada; al llegar suma stock y sale la plata una sola vez', () async {
      await libro.registrarConteoCaja(20000, billetes: {20000: 1});
      await libro.registrarConteo(coca, 2);
      final p = await libro.registrarPedido({coca: 12, pan: null}, proveedor: 'Embol');
      expect(await libro.stock(coca), 2);
      expect(await libro.cajaEsperada(), 20000);
      expect((await libro.pedidos()).single.renglones.map((r) => r.cantidad), [12, null]);
      final l = await libro.registrarLlegada({coca: 10, pan: 5}, pedidoId: p, pagadoCentavos: 9000);
      expect(await libro.pedidos(), isEmpty);
      expect((await libro.pedidos(soloAbiertos: false)).single.llego, true);
      expect(await libro.stock(coca), 12);
      expect(await libro.stock(pan), null); // nunca se contó: sigue sin saberse
      expect(await libro.cajaEsperada(), 11000);
      expect((await est.anillo(coca)).stock, 12);
      expect((await est.anillo(coca)).base, 12);
      await libro.registrarVentaVarios({coca: 3}, medio: MedioPago.qr);
      expect((await est.anillo(coca)).stock, await libro.stock(coca));
      await expectLater(libro.registrarLlegada({coca: 1}, pedidoId: p), rota);
      await expectLater(libro.cancelarPedido(p), rota);
      final vista = (await libro.llegadasEntre(0, ahora)).single;
      expect((vista.proveedor, vista.pagadoCentavos, vista.anulada), ('Embol', 9000, false));

      // Anular el pago desde la caja anula la llegada entera, y al revés.
      await libro.anularGrupo(l, 'mal');
      expect(await libro.stock(coca), -1);
      expect(await libro.cajaEsperada(), 20000);
      expect((await libro.pedidos()).single.id, p);
      final l2 = await libro.registrarLlegada({coca: 10}, pedidoId: p);
      expect(await libro.cajaEsperada(), 20000);
      await libro.anularLlegada(l2, 'mal');
      await expectLater(libro.anularLlegada(l2, 'mal'), rota);
      await libro.cancelarPedido(p);
      expect(await libro.pedidos(), isEmpty);
    });

    test('cada venta tiene su número, precio, hora y vuelto; anular no cambia los números', () async {
      final a = await libro.registrarVentaVarios({pan: 1});
      await libro.registrarPagoVenta(a, 10000);
      final juan = await libro.crearCuenta('Juan');
      await libro.registrarDeudaDeAntes(juan, 100);
      await libro.registrarCobro(juan, 100);
      final b = await libro.registrarVentaVarios({coca: 2});
      await libro.anularGrupo(a, 'mal');
      final h = await est.historialEntre(0, ahora);
      VentaHistorial de(String k) => h.firstWhere((v) => v.clave == k);
      expect((de(a).numero, de(b).numero), (1, 2));
      expect(de(a).recibidoCentavos, 10000);
      expect(de(b).lineas.single.precioCentavos, 1300);
      expect(h.where((v) => v.numero == null).length, 2);
    });
  });
}
