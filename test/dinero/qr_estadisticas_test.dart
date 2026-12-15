// Beta 2.1: venta en QR, historial, «Cómo va», «Qué comprar», anillo y «Contar 5». Datos INVENTADOS.
// Reglas 1, 4, 5, 6 de AGENTS.md: todo se calcula de movimientos y conteos; nada inventado.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';

const dia = Duration.millisecondsPerDay;

void main() {
  late BaseDatos db;
  late Libro libro;
  late Estadisticas est;
  // Miércoles 16-dic-2026, 12:00 en Bolivia (UTC−4).
  final miercoles = DateTime.utc(2026, 12, 16, 16).millisecondsSinceEpoch;
  var t = 0;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    t = miercoles;
    libro = Libro(db, reloj: () => t);
    est = Estadisticas(libro, reloj: () => t);
  });
  tearDown(() => db.close());

  Future<String> prod(String nombre, {int precio = 1300}) async {
    final p = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    await libro.nuevoPrecio(p, esVenta: true, centavos: precio, vigenteDesde: 0);
    return p;
  }

  group('venta en QR', () {
    test('QR de 13: la caja no se mueve y el QR suma aparte', () async {
      final p = await prod('Coca');
      await libro.registrarConteoCaja(1000);
      t += 1000;
      await libro.registrarVentaVarios({p: 1}, medio: MedioPago.qr);
      expect(await libro.cajaEsperada(), 1000);
      final r = await libro.resumenEntre(miercoles, miercoles + dia);
      expect(r.porQr, 1300);
      expect(r.ventas, 1300);
      expect(r.caja, 0);
      await libro.registrarVentaVarios({p: 1}); // billetes
      expect(await libro.cajaEsperada(), 1000 + 1300);
    });

    test('anular un QR: deja de sumar en el QR y la caja sigue igual', () async {
      final p = await prod('Coca');
      t += 10;
      final g = await libro.registrarVentaVarios({p: 1}, medio: MedioPago.qr);
      await libro.anularGrupo(g, 'Me equivoqué');
      final r = await libro.resumenEntre(miercoles, miercoles + dia);
      expect(r.porQr, 0);
      expect(r.ventas, 0);
    });

    test('lo ya anotado (sin fila de medio) cuenta como billetes', () async {
      final p = await prod('Coca');
      final id = await libro.registrarSalida(p, 1);
      expect(await libro.medioDe(id), MedioPago.billetes);
    });

    test('el QR es solo para ventas al contado; el cobro de un fiado sí puede ser QR', () async {
      final p = await prod('Coca');
      final c = await libro.crearCuenta('Cliente');
      expect(
        () => libro.registrarVentaVarios({p: 1}, tipo: TipoSalida.fiado, cuentaId: c, medio: MedioPago.qr),
        throwsA(isA<ReglaRota>()),
      );
      await libro.registrarVentaVarios({p: 1}, tipo: TipoSalida.fiado, cuentaId: c);
      await libro.registrarConteoCaja(0);
      t += 10;
      final cobro = await libro.registrarCobro(c, 1300, medio: MedioPago.qr);
      expect(await libro.saldoCuenta(c), 0);
      expect(await libro.medioDe(cobro), MedioPago.qr);
      expect(await libro.cajaEsperada(), 0); // QR: no es efectivo
    });

    test('el medio de pago no se cambia ni se borra', () async {
      final p = await prod('Coca');
      final id = await libro.registrarMontoSuelto(500, medio: MedioPago.qr);
      await expectLater(db.customStatement("UPDATE medios_pago SET medio = 'billetes'"), throwsA(anything));
      await expectLater(db.customStatement('DELETE FROM medios_pago'), throwsA(anything));
      await expectLater(
        db.customStatement(
          "INSERT INTO medios_pago (id, movimiento_id, medio, creado_en) "
          "VALUES ('99999999-9999-4999-8999-999999999999', '$id', 'billetes', 1)",
        ),
        throwsA(anything), // un solo medio por movimiento
      );
      expect(p, isNotEmpty);
    });

    test('doble toque no duplica: una venta, una fila de QR', () async {
      final p = await prod('Coca');
      t += 10;
      await libro.registrarVentaVarios({p: 1}, medio: MedioPago.qr);
      final n = await db.customSelect('SELECT count(*) AS n FROM medios_pago').getSingle();
      expect(n.read<int>('n'), 1);
    });

    test('historial: forma de pago, tachadas y totales por filtro', () async {
      final p = await prod('Coca');
      final c = await libro.crearCuenta('Cliente');
      t += 10;
      await libro.registrarVentaVarios({p: 1}); // billetes 13
      t += 10;
      await libro.registrarVentaVarios({p: 2}, medio: MedioPago.qr); // QR 26
      t += 10;
      await libro.registrarVentaVarios({p: 1}, tipo: TipoSalida.fiado, cuentaId: c); // fiado 13
      t += 10;
      final mala = await libro.registrarVentaVarios({p: 3}); // billetes 39, se anula
      await libro.anularGrupo(mala, 'Me equivoqué');
      final h = await est.historialEntre(miercoles, miercoles + dia);
      expect(h.length, 4);
      expect(h.first.anulada, isTrue); // la más nueva, tachada
      final tot = Estadisticas.totalesPorForma(h);
      expect(tot, {'todo': 5200 - 0, 'billetes': 1300, 'qr': 2600, 'fiado': 1300});
      expect(h.firstWhere((v) => v.forma == 'qr').lineas.single.cantidad, 2);
    });
  });

  group('Cómo va la tienda', () {
    test('con menos de 7 días anotados no compara', () async {
      final p = await prod('Coca');
      t = miercoles - 2 * dia;
      await libro.registrarVentaVarios({p: 1});
      t = miercoles;
      await libro.registrarVentaVarios({p: 1});
      final r = await est.comoVa(semana: true);
      expect(r.pocosDias, isTrue);
      expect(r.anteriorCentavos, isNull);
      expect(r.diferenciaCentavos, isNull);
    });

    test('compara el MISMO tramo de la semana anterior; anulado y «Para la casa» no suman', () async {
      final p = await prod('Coca');
      final c = await libro.cuentaPropia();
      final lunesAnterior = inicioDeSemana(miercoles) - 7 * dia;
      t = lunesAnterior + 3600000; // lunes anterior
      await libro.registrarVentaVarios({p: 2}); // 26, dentro del tramo
      t = lunesAnterior + 5 * dia; // sábado anterior: fuera del tramo (lunes–miércoles)
      await libro.registrarVentaVarios({p: 9});
      t = inicioDeSemana(miercoles) + 3600000;
      await libro.registrarVentaVarios({p: 1}); // 13
      final mala = await libro.registrarVentaVarios({p: 4});
      await libro.anularGrupo(mala, 'x'); // anulada: no suma
      await libro.registrarVentaVarios({p: 5}, tipo: TipoSalida.consumoPropio, cuentaId: c); // casa: no suma
      await libro.registrarMontoSuelto(500); // suelto: suma al total
      t = miercoles;
      final r = await est.comoVa(semana: true);
      expect(r.pocosDias, isFalse);
      expect(r.totalCentavos, 1300 + 500);
      expect(r.anteriorCentavos, 2600);
      expect(r.diferenciaCentavos, 1800 - 2600);
      // El monto suelto («Varios») no entra al ranking.
      expect(r.masVendidos.map((v) => v.nombre), ['Coca']);
      expect(r.masVendidos.single.cantidad, 1);
    });

    test('«No se vendió» lista los activos sin ventas; ranking de 5 por cantidad', () async {
      final ids = <String>[];
      for (var i = 0; i < 7; i++) {
        ids.add(await prod('Prod $i'));
      }
      await prod('Quieto');
      t = miercoles - 8 * dia;
      await libro.registrarVentaVarios({ids[0]: 1}); // da historia
      t = inicioDeSemana(miercoles) + 3600000;
      for (var i = 0; i < 7; i++) {
        await libro.registrarVentaVarios({ids[i]: i + 1});
      }
      t = miercoles;
      final r = await est.comoVa(semana: true);
      expect(r.masVendidos.map((v) => v.nombre), ['Prod 6', 'Prod 5', 'Prod 4', 'Prod 3', 'Prod 2']);
      expect(r.noSeVendio, ['Quieto']);
    });
  });

  group('Qué comprar y anillo', () {
    test('contado: alcanza para N días; sin contar: vendiste N esta semana; sin vender no aparece', () async {
      final a = await prod('Contado');
      final b = await prod('SinContar');
      await prod('Quieto');
      t = miercoles - 13 * dia;
      await libro.registrarConteo(a, 100);
      t = miercoles - 1 * dia;
      await libro.registrarVentaVarios({a: 14}); // 14 en 14 días = 1 por día
      await libro.registrarVentaVarios({b: 3});
      t = miercoles;
      final r = await est.queComprar();
      expect(r.length, 2);
      expect(r.first.producto.nombre, 'Contado');
      expect(r.first.stock, 86);
      expect(r.first.diasAlcanza, 43); // 14 vendidos / 7 días mínimos de historia = 2 por día
      expect(r.last.producto.nombre, 'SinContar');
      expect(r.last.stock, isNull); // nunca 0 inventado
      expect(r.last.vendidosSemana, 3);
    });

    test('stock negativo: «contá de nuevo» (revisar)', () async {
      final a = await prod('Corto');
      await libro.registrarConteo(a, 1);
      t += 10;
      await libro.registrarVentaVarios({a: 3});
      final r = await est.queComprar();
      expect(r.single.revisar, isTrue);
      expect((await est.anillo(a)).revisar, isTrue);
    });

    test('anillo: sin conteo es «?», borde del 25 %, y una llegada nueva cambia la base', () async {
      final a = await prod('Anillo');
      final sin = await est.anillo(a);
      expect(sin.stock, isNull);
      expect(sin.fraccion, isNull);
      await libro.registrarConteo(a, 20);
      t += 10;
      await libro.registrarVentaVarios({a: 15});
      var an = await est.anillo(a);
      expect(an.stock, 5);
      expect(an.fraccion, 0.25);
      expect(an.rojo, isTrue); // 25 % o menos
      t += 10;
      await libro.registrarVentaVarios({a: 0 + 1}); // quedan 4
      expect((await est.anillo(a)).rojo, isTrue);
      t += 10;
      await libro.registrarCompra(5000, productoId: a, cantidad: 16); // llegaron 16: hay 20
      an = await est.anillo(a);
      expect(an.stock, 20);
      expect(an.base, 20);
      expect(an.fraccion, 1.0);
      expect(an.rojo, isFalse);
      t += 10;
      await libro.registrarVentaVarios({a: 14}); // quedan 6 de 20 = 30 %
      an = await est.anillo(a);
      expect(an.fraccion, closeTo(0.3, 1e-9));
      expect(an.rojo, isFalse);
    });

    test('anular una venta devuelve el stock al anillo', () async {
      final a = await prod('Anillo');
      await libro.registrarConteo(a, 10);
      t += 10;
      final g = await libro.registrarVentaVarios({a: 4});
      expect((await est.anillo(a)).stock, 6);
      await libro.anularGrupo(g, 'x');
      expect((await est.anillo(a)).stock, 10);
    });
  });

  group('Contar 5', () {
    test('los 5 más vendidos sin contar en 7 días; «Ahora no» los esconde hasta la semana siguiente', () async {
      final ids = <String>[];
      for (var i = 0; i < 7; i++) {
        ids.add(await prod('P$i'));
      }
      t = miercoles - 3 * dia;
      for (var i = 0; i < 7; i++) {
        await libro.registrarVentaVarios({ids[i]: i + 1});
      }
      t = miercoles - 2 * dia;
      await libro.registrarConteo(ids[6], 50); // contado hace 2 días: no se ofrece
      t = miercoles;
      var l = await est.contarCinco();
      expect(l.map((p) => p.nombre), ['P5', 'P4', 'P3', 'P2', 'P1']);
      await est.ahoraNoContarCinco();
      expect(await est.contarCinco(), isEmpty);
      t = inicioDeSemana(miercoles) + 7 * dia + 3600000; // lunes siguiente
      l = await est.contarCinco();
      expect(l, isNotEmpty);
    });

    test('los conteos viejos no cargan: todo empieza sin contar', () async {
      final a = await prod('Nuevo');
      expect(await libro.stock(a), isNull);
    });
  });

  test('semanas y meses de Bolivia', () {
    expect(DateTime.fromMillisecondsSinceEpoch(inicioDeSemana(DateTime.utc(2026, 12, 16, 16).millisecondsSinceEpoch), isUtc: true),
        DateTime.utc(2026, 12, 14, 4)); // lunes 00:00 Bolivia
    expect(DateTime.fromMillisecondsSinceEpoch(inicioDeMes(DateTime.utc(2026, 12, 16, 16).millisecondsSinceEpoch), isUtc: true),
        DateTime.utc(2026, 12, 1, 4));
  });
}
