// Beta 2.4: «Qué se vendió», «Repasar cantidades» y productos sin precio. Datos INVENTADOS.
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
  // Jueves 10-dic-2026, mediodía (hora del teléfono).
  final base = DateTime(2026, 12, 10, 12).millisecondsSinceEpoch;
  const dia = Duration.millisecondsPerDay;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    t = base;
    libro = Libro(db, reloj: () => t);
    est = Estadisticas(libro, reloj: () => t);
  });
  tearDown(() => db.close());

  Future<String> prod(String n, int precio, {bool precioYa = true}) async {
    final p = await libro.crearProducto(n, estado: EstadoProducto.activo);
    if (precioYa) await libro.nuevoPrecio(p, esVenta: true, centavos: precio, vigenteDesde: 0);
    return p;
  }

  group('vendidoEntre / vendidoEn', () {
    test('todos los productos, por plata, con billetes/QR/fiado; Varios aparte; coincide con comoVa', () async {
      final pan = await prod('Pan', 100);
      final coca = await prod('Coca', 1300);
      final leche = await prod('Leche', 800);
      final cli = await libro.crearCuenta('Cliente 1');
      t = base - 5 * dia;
      await libro.registrarSalida(pan, 10); // 1000 billetes
      t = base - 2 * dia;
      await libro.registrarSalida(coca, 1); // 1300 billetes
      await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr); // 1300 QR
      await libro.registrarSalida(leche, 2, tipo: TipoSalida.fiado, cuentaId: cli); // 1600 fiado
      await libro.registrarMontoSuelto(450); // Varios billetes
      await libro.registrarMontoSuelto(50, medio: MedioPago.qr); // Varios QR
      // Lo que NO cuenta:
      final propia = await libro.cuentaPropia();
      await libro.registrarSalida(pan, 5, tipo: TipoSalida.consumoPropio, cuentaId: propia);
      final mal = await libro.registrarSalida(leche, 1);
      await libro.anular(mal, 'error');
      await libro.registrarDelCuaderno(cli, montoSuelto: 9999, cantidades: {leche: 1});
      await libro.registrarCobro(cli, 500);
      t = base;

      final v = await est.vendidoEntre(base - 10 * dia, base + 1);
      expect(v.map((x) => x.nombre), ['Coca', 'Leche', 'Pan', 'Varios']);
      // Orden por plata de mayor a menor.
      for (var i = 1; i < v.length; i++) {
        expect(v[i - 1].centavos, greaterThanOrEqualTo(v[i].centavos));
      }
      final porNombre = {for (final x in v) x.nombre: x};
      expect(porNombre['Coca']!.centavos, 2600);
      expect(porNombre['Coca']!.cantidad, 2);
      expect(porNombre['Coca']!.billetesCentavos, 1300);
      expect(porNombre['Coca']!.qrCentavos, 1300);
      expect(porNombre['Coca']!.fiadoCentavos, 0);
      expect(porNombre['Leche']!.centavos, 1600);
      expect(porNombre['Leche']!.fiadoCentavos, 1600);
      expect(porNombre['Pan']!.centavos, 1000);
      expect(porNombre['Pan']!.cantidad, 10);
      expect(porNombre['Pan']!.primeraFecha, base - 5 * dia);
      expect(porNombre['Pan']!.ultimaFecha, base - 5 * dia);
      expect(porNombre['Pan']!.producto!.nombre, 'Pan');
      final varios = porNombre['Varios']!;
      expect(varios.productoId, isNull);
      expect(varios.producto, isNull);
      expect(varios.centavos, 500);
      expect(varios.billetesCentavos, 450);
      expect(varios.qrCentavos, 50);
      for (final x in v) {
        expect(x.billetesCentavos + x.qrCentavos + x.fiadoCentavos, x.centavos);
      }
      expect(v.where((x) => x.nombre == 'Varios').length, 1);
    });

    test('la suma coincide con el total de comoVa (semana y mes) y vendidoEn usa el mismo tramo', () async {
      final pan = await prod('Pan', 100);
      final coca = await prod('Coca', 1300);
      final cli = await libro.crearCuenta('Cliente 1');
      for (var d = 0; d < 40; d++) {
        t = base - d * dia + d * 1000;
        await libro.registrarSalida(pan, 1 + d % 3);
        if (d % 2 == 0) await libro.registrarSalida(coca, 1, tipo: TipoSalida.fiado, cuentaId: cli);
        if (d % 5 == 0) await libro.registrarMontoSuelto(125, medio: MedioPago.qr);
        if (d % 7 == 0) await libro.registrarDelCuaderno(cli, montoSuelto: 777);
      }
      t = base + 60000;
      for (final (p, semana) in [(Periodo.semana, true), (Periodo.mes, false)]) {
        final total = (await est.comoVa(semana: semana)).totalCentavos;
        final suma = (await est.vendidoEn(p)).fold<int>(0, (s, x) => s + x.centavos);
        expect(suma, total, reason: '$p');
        expect(total, greaterThan(0));
      }
      final hoy = await est.vendidoEn(Periodo.dia);
      final inicio = DateTime(2026, 12, 10).millisecondsSinceEpoch;
      final esperado = (await est.vendidoEntre(inicio, base + 60001)).fold<int>(0, (s, x) => s + x.centavos);
      expect(hoy.fold<int>(0, (s, x) => s + x.centavos), esperado);
    });

    test('período vacío: lista vacía', () async {
      expect(await est.vendidoEn(Periodo.dia), isEmpty);
    });
  });

  group('productosSinPrecio', () {
    test('los que se venden y no tienen precio; los inactivos no', () async {
      await prod('Con precio', 100);
      final a = await prod('Sin A', 0, precioYa: false);
      final b = await prod('Sin B', 0, precioYa: false);
      final ina = await libro.crearProducto('Inactivo sin precio', estado: EstadoProducto.inactivo);
      expect((await libro.productosSinPrecio()).map((p) => p.id).toSet(), {a, b});
      expect((await libro.productosSinPrecio()).any((p) => p.id == ina), isFalse);
    });
  });

  group('Repasar cantidades', () {
    test('sin productos vendidos no hay consejo', () async {
      await prod('Pan', 100);
      expect(await est.consejoDeConteo(), isNull);
    });

    test('aconseja el más vendido sin contar en 7 días; primero el stock negativo', () async {
      final pan = await prod('Pan', 100);
      final coca = await prod('Coca', 1300);
      final leche = await prod('Leche', 800);
      t = base - 3 * dia;
      await libro.registrarSalida(pan, 2);
      await libro.registrarSalida(coca, 5);
      await libro.registrarSalida(leche, 1);
      t = base;
      var c = await est.consejoDeConteo();
      expect(c!.producto.id, coca);
      expect(c.vendidosSemana, 5);
      expect(c.vendidos30, 5);
      expect(c.nuncaContado, isTrue);
      expect(c.stock, isNull);
      // Leche con conteo corto → stock negativo → pasa primero.
      t = base - 4 * dia;
      await libro.registrarConteo(leche, 0);
      t = base;
      c = await est.consejoDeConteo();
      expect(c!.producto.id, leche);
      expect(c.stock, -1);
      expect(c.nuncaContado, isFalse);
    });

    test('un producto contado en los últimos 7 días no se aconseja', () async {
      final coca = await prod('Coca', 1300);
      t = base - 2 * dia;
      await libro.registrarSalida(coca, 5);
      await libro.registrarConteo(coca, 20);
      t = base;
      expect(await est.consejoDeConteo(), isNull);
      t = base + 8 * dia; // pasó la semana y la venta quedó a 10 días
      expect((await est.consejoDeConteo())?.producto.id, coca);
    });

    test('«Después»: ese no vuelve hasta mañana 00:00; pasa al siguiente; todos → null', () async {
      final coca = await prod('Coca', 1300);
      final pan = await prod('Pan', 100);
      t = base - dia;
      await libro.registrarSalida(coca, 5);
      await libro.registrarSalida(pan, 2);
      t = base;
      expect((await est.consejoDeConteo())!.producto.id, coca);
      await est.despuesContar(coca);
      expect((await est.consejoDeConteo())!.producto.id, pan);
      await est.despuesContar(pan);
      expect(await est.consejoDeConteo(), isNull);
      // 23:59 del mismo día: sigue escondido. A las 00:00 del día siguiente: vuelve.
      t = DateTime(2026, 12, 10, 23, 59).millisecondsSinceEpoch;
      expect(await est.consejoDeConteo(), isNull);
      t = DateTime(2026, 12, 11, 0, 0).millisecondsSinceEpoch;
      expect((await est.consejoDeConteo())!.producto.id, coca);
    });

    test('consejosDeConteo: lista para abrir siempre; lo postergado va al final; respeta el límite', () async {
      final coca = await prod('Coca', 1300);
      final pan = await prod('Pan', 100);
      final quieto = await prod('Quieto', 100);
      t = base - dia;
      await libro.registrarSalida(coca, 5);
      await libro.registrarSalida(pan, 2);
      t = base;
      await est.despuesContar(coca);
      final l = await est.consejosDeConteo();
      expect(l.map((c) => c.producto.id), [pan, coca, quieto]);
      expect((await est.consejosDeConteo(limite: 2)).length, 2);
      expect(await est.consejoDeConteo().then((c) => c!.producto.id), pan);
    });

    test('«Después» no es historial y no rompe contarCinco / ahoraNoContarCinco', () async {
      final coca = await prod('Coca', 1300);
      t = base - dia;
      await libro.registrarSalida(coca, 5);
      t = base;
      await est.despuesContar(coca);
      expect((await est.contarCinco()).map((p) => p.id), [coca]);
      await est.ahoraNoContarCinco();
      expect(await est.contarCinco(), isEmpty);
      expect((await est.contarCinco(aunqueOculto: true)).map((p) => p.id), [coca]);
      expect(await est.consejoDeConteo(), isNull); // sigue en «Después»
    });
  });
}
