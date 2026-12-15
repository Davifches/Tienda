// Orden 2: vuelto, caja exacta y anular una venta entera. Datos INVENTADOS. Reglas 1, 4, 5, 6.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/dinero/dinero.dart';

void main() {
  group('vuelto', () {
    test('Coca a 13 pagada con 20 → 7 de vuelto, en billetes y monedas', () {
      expect(vuelto(1300, 2000), 700);
      expect(repartoVuelto(700), {500: 1, 200: 1});
    });
    test('justo: vuelto 0 y reparto vacío', () {
      expect(vuelto(1300, 1300), 0);
      expect(repartoVuelto(0), isEmpty);
    });
    test('pagó de menos: avisa, no devuelve negativo', () {
      expect(() => vuelto(1300, 1000), throwsArgumentError);
    });
    test('reparto usa la menor cantidad y siempre suma el vuelto', () {
      for (var c = 0; c <= 30000; c += 10) {
        final r = repartoVuelto(c)!;
        expect(r.entries.fold<int>(0, (s, e) => s + e.key * e.value), c);
      }
      expect(repartoVuelto(18760), {10000: 1, 5000: 1, 2000: 1, 1000: 1, 500: 1, 200: 1, 50: 1, 10: 1});
    });
    test('si no se puede dar exacto (no hay moneda de 5 centavos) devuelve null', () {
      expect(repartoVuelto(705), isNull);
    });
  });

  group('caja exacta', () {
    late BaseDatos db;
    late Libro libro;
    var t = 1000;
    setUp(() {
      db = BaseDatos(NativeDatabase.memory());
      t = 1000;
      libro = Libro(db, reloj: () => t += 10);
    });
    tearDown(() => db.close());

    Future<String> coca() async {
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 1300);
      return p;
    }

    test('sin conteo la caja es desconocida (null), nunca 0', () async {
      expect(await libro.ultimoConteoCaja(), isNull);
      expect(await libro.cajaEsperada(), isNull);
    });

    test('esperada = conteo + ventas y cobros − gastos y compras posteriores', () async {
      final p = await coca();
      await libro.registrarConteoCaja(5000);
      await libro.registrarVentaVarios({p: 1}); // +13
      await libro.registrarGasto(300); // −3
      expect(await libro.cajaEsperada(), 5000 + 1300 - 300);
      await libro.registrarConteoCaja(6000); // nuevo conteo: el viejo queda en el historial
      expect(await libro.cajaEsperada(), 6000);
      await libro.registrarVentaVarios({p: 2});
      expect(await libro.cajaEsperada(), 6000 + 2600);
    });

    test('lo anterior al conteo no cuenta; un fiado no entra en efectivo', () async {
      final p = await coca();
      final c = await libro.crearCuenta('Cliente');
      await libro.registrarVentaVarios({p: 1}); // antes del conteo
      await libro.registrarConteoCaja(2000);
      await libro.registrarVentaVarios({p: 1}, tipo: TipoSalida.fiado, cuentaId: c);
      expect(await libro.cajaEsperada(), 2000);
      await libro.registrarCobro(c, 500);
      expect(await libro.cajaEsperada(), 2500);
    });

    test('Coca a 13 con billete de 20: a la caja entran 13, vuelto 7', () async {
      final p = await coca();
      await libro.registrarConteoCaja(1000);
      await libro.registrarVentaVarios({p: 1});
      expect(await libro.cajaEsperada(), 1000 + 1300);
      expect(vuelto(1300, 2000), 700);
    });

    test('diferencia: justo, falta, sobra', () {
      expect(diferenciaCaja(contado: 100, esperado: 100), 0);
      expect(diferenciaCaja(contado: 90, esperado: 100), -10);
      expect(diferenciaCaja(contado: 120, esperado: 100), 20);
    });

    test('un conteo negativo se rechaza y los conteos no se pisan ni se borran', () async {
      expect(() => libro.registrarConteoCaja(-1), throwsA(isA<ReglaRota>()));
      await libro.registrarConteoCaja(100);
      await expectLater(db.customStatement('UPDATE conteos_caja SET centavos = 1'), throwsA(anything));
      await expectLater(db.customStatement('DELETE FROM conteos_caja'), throwsA(anything));
    });

    test('anular la venta entera por su grupo: todo anulado, caja vuelve, no se anula dos veces', () async {
      final p = await coca();
      final q = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(q, esVenta: true, centavos: 100);
      await libro.registrarConteoCaja(1000);
      final g = await libro.registrarVentaVarios({p: 1, q: 2}, montosSueltos: [250]);
      expect(await libro.cajaEsperada(), 1000 + 1300 + 200 + 250);
      final ids = await libro.anularGrupo(g, 'Me equivoqué al cobrar');
      expect(ids.length, 3);
      expect(await libro.cajaEsperada(), 1000);
      expect(() => libro.anularGrupo(g, 'otra vez'), throwsA(isA<ReglaRota>()));
      expect(() => libro.anularGrupo(g, ' '), throwsA(isA<ReglaRota>()));
      // El historial sigue: los movimientos originales no se borraron.
      final n = await db.customSelect('SELECT count(*) AS n FROM movimientos').getSingle();
      expect(n.read<int>('n'), 6);
    });

    test('anular algo anterior al último conteo no cambia la caja esperada (D-40: la pantalla pide contar de nuevo)', () async {
      final p = await coca();
      final g = await libro.registrarVentaVarios({p: 1}); // antes del conteo
      await libro.registrarConteoCaja(5000);
      final antes = await libro.cajaEsperada();
      await libro.anularGrupo(g, 'Me equivoqué al cobrar');
      expect(await libro.cajaEsperada(), antes);
      expect(antes, 5000);
    });

    test('el monto suelto se suma a la venta y se anula junto con ella', () async {
      final g = await libro.registrarVentaVarios({}, montosSueltos: [500, 300]);
      await libro.registrarConteoCaja(0);
      expect(await libro.cajaEsperada(), 0);
      await libro.anularGrupo(g, 'Me equivoqué al cobrar');
    });
  });
}
