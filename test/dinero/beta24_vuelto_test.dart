// Con cuánto pagó y qué vuelto se dio (v8). Datos INVENTADOS.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/dinero/dinero.dart';

void main() {
  group('vueltoMasFacil', () {
    test('cuesta 53 y dio 100: pedile 3 y dale 50', () {
      expect(vueltoMasFacil(5300, 10000).first, (pedir: 300, vuelto: 5000));
    });
    test('cuesta 12 y dio 20: pedile 2 y dale 10', () {
      expect(vueltoMasFacil(1200, 2000).first, (pedir: 200, vuelto: 1000));
    });
    test('justo o un solo billete de vuelto: no sugiere nada', () {
      expect(vueltoMasFacil(5300, 5300), isEmpty);
      expect(vueltoMasFacil(5000, 10000), isEmpty);
      expect(vueltoMasFacil(1000, 2000), isEmpty);
    });
    test('siempre cuadra, pide menos de lo que cuesta y deja menos piezas', () {
      int piezas(int c) => repartoVuelto(c)!.values.fold(0, (s, n) => s + n);
      for (var total = 10; total <= 20000; total += 70) {
        for (final pago in [1000, 2000, 5000, 10000, 20000]) {
          if (pago < total) continue;
          for (final i in vueltoMasFacil(total, pago)) {
            expect(pago + i.pedir - total, i.vuelto);
            expect(i.pedir, inExclusiveRange(0, total));
            expect(piezas(i.vuelto), lessThan(piezas(pago - total)));
          }
        }
      }
    });
  });

  group('pagos_venta', () {
    late BaseDatos db;
    late Libro libro;
    late String coca, pan;
    var ahora = DateTime(2026, 12, 17, 9).millisecondsSinceEpoch;

    setUp(() async {
      db = BaseDatos(NativeDatabase.memory());
      ahora = DateTime(2026, 12, 17, 9).millisecondsSinceEpoch;
      libro = Libro(db, reloj: () => ahora++);
      coca = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(coca, esVenta: true, centavos: 5000);
      pan = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(pan, esVenta: true, centavos: 100);
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
    });
    tearDown(() => db.close());

    test('53: dio 100 y después 3 más; vuelto 50; a la caja entran 53', () async {
      final g = await libro.registrarVentaVarios({coca: 1, pan: 3});
      expect(await libro.pagoDeVenta(g), null);
      await libro.registrarPagoVenta(g, 10000);
      expect(await libro.pagoDeVenta(g), (recibido: 10000, vuelto: 4700));
      await libro.registrarPagoVenta(g, 10300);
      expect(await libro.pagoDeVenta(g), (recibido: 10300, vuelto: 5000));
      expect(await libro.cajaEsperada(), 15300);
      expect(await libro.vueltoEntre(0, ahora + 1), 5000); // la última fila, una sola vez
      // Las dos quedan guardadas.
      final n = await db.customSelect('SELECT count(*) AS n FROM pagos_venta').getSingle();
      expect(n.read<int>('n'), 2);
    });

    test('anulada: no cuenta su vuelto y la caja vuelve a como estaba', () async {
      final g = await libro.registrarVentaVarios({coca: 1});
      await libro.registrarPagoVenta(g, 20000);
      await libro.anularGrupo(g, 'Me equivoqué');
      expect(await libro.vueltoEntre(0, ahora + 1), 0);
      expect(await libro.cajaEsperada(), 10000);
    });

    test('no acepta menos de lo que cuesta, ni QR, ni fiado, ni una venta que no existe', () async {
      final g = await libro.registrarVentaVarios({coca: 1});
      await expectLater(libro.registrarPagoVenta(g, 4999), throwsA(isA<ReglaRota>()));
      final qr = await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
      await expectLater(libro.registrarPagoVenta(qr, 5000), throwsA(isA<ReglaRota>()));
      final ana = await libro.crearCuenta('Ana');
      final f = await libro.registrarFiado(ana, cantidades: {coca: 1});
      await expectLater(libro.registrarPagoVenta(f, 5000), throwsA(isA<ReglaRota>()));
      await expectLater(
        libro.registrarPagoVenta('99999999-9999-4999-8999-999999999999', 5000),
        throwsA(isA<ReglaRota>()),
      );
    });

    test('es solo agregar', () async {
      final g = await libro.registrarVentaVarios({coca: 1});
      await libro.registrarPagoVenta(g, 5000);
      for (final sql in [
        'UPDATE pagos_venta SET recibido_centavos = 1',
        'DELETE FROM pagos_venta',
        'INSERT OR REPLACE INTO pagos_venta SELECT id, grupo_id, 9999, 1 FROM pagos_venta',
      ]) {
        await expectLater(db.customStatement(sql), throwsA(anything));
      }
    });
  });
}
