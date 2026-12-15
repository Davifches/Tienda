// Bordes de «Cómo va», «Qué comprar», el anillo y «Contar 5» (mensaje 022). Datos INVENTADOS.
// Los casos básicos están en qr_estadisticas_test.dart.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late Estadisticas est;
  late DateTime ahora;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 15, 12); // martes
    libro = Libro(db, reloj: () => ahora.millisecondsSinceEpoch);
    est = Estadisticas(libro, reloj: () => ahora.millisecondsSinceEpoch);
  });
  tearDown(() => db.close());

  Future<T> en<T>(DateTime cuando, Future<T> Function() hacer) async {
    final antes = ahora;
    ahora = cuando;
    try {
      return await hacer();
    } finally {
      ahora = antes;
    }
  }

  Future<String> producto(
    String nombre, {
    int precio = 100,
    EstadoProducto estado = EstadoProducto.activo,
  }) async {
    final id = await libro.crearProducto(nombre, estado: estado);
    await en(
      DateTime(2025),
      () => libro.nuevoPrecio(id, esVenta: true, centavos: precio),
    );
    return id;
  }

  Future<String> vender(
    String id,
    int cantidad,
    DateTime cuando, {
    TipoSalida tipo = TipoSalida.venta,
  }) => en(cuando, () async {
    final cuenta = switch (tipo) {
      TipoSalida.venta => null,
      TipoSalida.fiado => await libro.crearCuenta('Cliente'),
      TipoSalida.consumoPropio => await libro.cuentaPropia(),
    };
    return libro.registrarSalida(id, cantidad, tipo: tipo, cuentaId: cuenta);
  });

  Future<String> paraLaCasa(String id, int cantidad, DateTime cuando) =>
      vender(id, cantidad, cuando, tipo: TipoSalida.consumoPropio);

  Future<void> contar(String id, int n, DateTime cuando) =>
      en(cuando, () => libro.registrarConteo(id, n));

  Future<String> llegan(String id, int n, DateTime cuando) =>
      en(cuando, () => libro.registrarCompra(100, productoId: id, cantidad: n));

  group('cómo va', () {
    test('primer día y base vacía: todo en cero, sin comparar', () async {
      for (final semana in [true, false]) {
        final v = await est.comoVa(semana: semana);
        expect(v.totalCentavos, 0);
        expect(v.anteriorCentavos, isNull);
        expect(v.diferenciaCentavos, isNull);
        expect(v.pocosDias, isTrue);
        expect(v.masVendidos, isEmpty);
        expect(v.noSeVendio, isEmpty);
      }
    });

    test('suma QR, fiado y suelto; no casa, anulado, cobro ni gasto', () async {
      final pan = await producto('Pan', precio: 50);
      final hoy = DateTime(2026, 12, 15, 9);
      await vender(pan, 10, hoy); // 5,00
      await vender(pan, 4, hoy, tipo: TipoSalida.fiado); // 2,00
      await paraLaCasa(pan, 7, hoy);
      await libro.anular(await vender(pan, 100, hoy), 'me equivoqué');
      await en(hoy, () async {
        await libro.registrarMontoSuelto(350); // 3,50
        await libro.registrarVentaVarios({pan: 2}, medio: MedioPago.qr); // 1,00
      });
      await libro.registrarCobro(await libro.crearCuenta('Otro'), 900);
      await libro.registrarGasto(700);

      final v = await est.comoVa(semana: true);
      expect(v.totalCentavos, 500 + 200 + 350 + 100);
      expect(v.masVendidos.single.nombre, 'Pan'); // «Varios» no entra
      expect(v.masVendidos.single.cantidad, 16);
      expect(v.noSeVendio, isEmpty);
    });

    test('anular hoy algo de la semana pasada lo saca de esa semana', () async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 12, 1, 8));
      final vieja = await vender(pan, 5, DateTime(2026, 12, 8, 8));
      await vender(pan, 2, DateTime(2026, 12, 14, 8));
      expect((await est.comoVa(semana: true)).anteriorCentavos, 500);
      await libro.anular(vieja, 'estaba repetida');
      final v = await est.comoVa(semana: true);
      expect(v.anteriorCentavos, 0);
      expect(v.diferenciaCentavos, 200);
    });

    test('mismo tramo al minuto, y el lunes empieza a las 0:00', () async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 11, 30, 8));
      await vender(pan, 3, DateTime(2026, 12, 7)); // lunes pasado 0:00: entra
      await vender(pan, 4, DateTime(2026, 12, 8, 12)); // a esta hora: entra
      await vender(pan, 50, DateTime(2026, 12, 8, 12, 1)); // un minuto más: no
      await vender(pan, 60, DateTime(2026, 12, 13, 23, 59)); // domingo: no
      await vender(pan, 2, DateTime(2026, 12, 14)); // lunes 0:00: esta semana
      final v = await est.comoVa(semana: true);
      expect(v.totalCentavos, 200);
      expect(v.anteriorCentavos, 700);
      expect(v.diferenciaCentavos, -500);
    });

    test('semana que cruza el año', () async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 12, 1, 8));
      await vender(pan, 2, DateTime(2026, 12, 22, 8)); // semana pasada
      await vender(pan, 3, DateTime(2026, 12, 28)); // lunes
      ahora = DateTime(2027, 1, 2, 10); // sábado
      final v = await est.comoVa(semana: true);
      expect((v.totalCentavos, v.anteriorCentavos), (300, 200));
    });

    test('inicio de mes: lo de ayer es del mes pasado', () async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 11, 1, 7));
      await vender(pan, 9, DateTime(2026, 11, 30, 23, 59));
      ahora = DateTime(2026, 12, 1, 8);
      await vender(pan, 2, DateTime(2026, 12, 1));
      final v = await est.comoVa(semana: false);
      expect(v.totalCentavos, 200);
      expect(v.anteriorCentavos, 100); // solo el 1 de noviembre hasta las 8
    });

    test('enero mira diciembre; el 30 de marzo, febrero entero', () async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2025, 12, 1, 7));
      await vender(pan, 5, DateTime(2025, 12, 20, 7));
      await vender(pan, 2, DateTime(2026, 1, 3, 7));
      await vender(pan, 7, DateTime(2026, 2, 28, 23, 59));
      await vender(pan, 4, DateTime(2026, 3, 1));
      ahora = DateTime(2026, 1, 10, 9);
      expect((await est.comoVa(semana: false)).anteriorCentavos, 100);
      ahora = DateTime(2026, 3, 30, 9);
      final marzo = await est.comoVa(semana: false);
      expect((marzo.totalCentavos, marzo.anteriorCentavos), (400, 700));
    });

    test('con 3 días y con 6 no compara', () async {
      final pan = await producto('Pan');
      for (final dia in [13, 10]) {
        await vender(pan, 1, DateTime(2026, 12, dia, 8));
        final v = await est.comoVa(semana: true);
        expect(v.pocosDias, isTrue);
        expect(v.anteriorCentavos, isNull);
      }
    });

    test(
      'si el período anterior es previo a la historia, no compara',
      () async {
        // Con 8 días anotados, «más que el mes pasado» sería mentira: ese mes no se anotó.
        final pan = await producto('Pan');
        await vender(
          pan,
          1,
          DateTime(2026, 12, 8, 8),
        ); // martes: faltó el lunes 7
        for (final semana in [true, false]) {
          final v = await est.comoVa(semana: semana);
          expect(v.pocosDias, isFalse);
          expect(v.anteriorCentavos, isNull);
          expect(v.diferenciaCentavos, isNull);
        }
        await vender(pan, 1, DateTime(2026, 12, 7, 20));
        expect((await est.comoVa(semana: true)).anteriorCentavos, 200);
        expect((await est.comoVa(semana: false)).anteriorCentavos, isNull);
      },
    );

    test('una prueba anulada no cuenta como primer día', () async {
      final pan = await producto('Pan');
      final prueba = await vender(pan, 1, DateTime(2026, 11, 1, 8));
      await libro.anular(prueba, 'era una prueba');
      await vender(pan, 1, DateTime(2026, 12, 15, 8));
      expect((await est.comoVa(semana: true)).pocosDias, isTrue);
    });

    test('«No se vendió» trae también lo que está por verificar', () async {
      await vender(await producto('Pan'), 1, DateTime(2026, 12, 15, 8));
      await producto('Nadie lo pidió');
      await producto('Dudoso', estado: EstadoProducto.pendienteVerificar);
      await producto('Apagado', estado: EstadoProducto.inactivo);
      await producto('Viejo', estado: EstadoProducto.descontinuado);
      expect((await est.comoVa(semana: true)).noSeVendio, [
        'Dudoso',
        'Nadie lo pidió',
      ]);
    });

    test('descontinuado: sigue en el ranking, pero no se aconseja', () async {
      final id = await producto('Gaseosa vieja');
      await vender(id, 3, DateTime(2026, 12, 14, 8));
      await libro.cambiarEstado(id, EstadoProducto.descontinuado);
      final v = await est.comoVa(semana: true);
      expect(v.masVendidos.single.nombre, 'Gaseosa vieja');
      expect(await est.queComprar(), isEmpty);
      expect(await est.contarCinco(), isEmpty);
    });

    test('una fecha dudosa no entra en ninguna cuenta (regla 8)', () async {
      final id = await producto('Pan');
      await db.customInsert(
        'INSERT INTO movimientos (id, tipo, fecha, revisar_fecha, usuario, producto_id, cantidad, '
        "precio_unitario_centavos, monto_centavos, creado_en) VALUES (?, 'venta', ?, 1, "
        "'importacion', ?, 4, 100, 400, 1)",
        variables: [
          Variable.withString('00000000-0000-4000-8000-000000000001'),
          Variable.withInt(DateTime(2026, 12, 15, 8).millisecondsSinceEpoch),
          Variable.withString(id),
        ],
      );
      final v = await est.comoVa(semana: true);
      expect(v.totalCentavos, 0);
      expect(v.masVendidos, isEmpty);
      expect(await est.queComprar(), isEmpty);
    });
  });

  group('anillo', () {
    test('sin conteo no hay número, aunque hayan llegado', () async {
      final id = await producto('Pan');
      await llegan(id, 20, DateTime(2026, 12, 14));
      final a = await est.anillo(id);
      expect((a.stock, a.base, a.fraccion), (null, null, null));
      expect((a.rojo, a.revisar), (false, false));
    });

    test('borde del 25 %: 25 de 100 es rojo, 26 no', () async {
      final id = await producto('Pan');
      await contar(id, 100, DateTime(2026, 12, 14));
      expect((await est.anillo(id)).fraccion, 1);
      await vender(id, 74, DateTime(2026, 12, 14, 8));
      var a = await est.anillo(id);
      expect((a.stock, a.rojo), (26, false));
      await vender(id, 1, DateTime(2026, 12, 14, 9));
      a = await est.anillo(id);
      expect((a.stock, a.rojo, a.fraccion), (25, true, 0.25));
    });

    test('manda lo más nuevo, conteo o llegada; lo anulado no', () async {
      final id = await producto('Pan');
      await contar(id, 10, DateTime(2026, 12, 10));
      await vender(id, 8, DateTime(2026, 12, 11)); // quedan 2
      await llegan(id, 22, DateTime(2026, 12, 12)); // quedan 24
      await vender(id, 6, DateTime(2026, 12, 13)); // quedan 18
      var a = await est.anillo(id);
      expect((a.stock, a.base), (18, 24));
      await contar(id, 15, DateTime(2026, 12, 14));
      a = await est.anillo(id);
      expect((a.stock, a.base), (15, 15));
      await libro.anular(
        await llegan(id, 100, DateTime(2026, 12, 15)),
        'era de otro',
      );
      a = await est.anillo(id);
      expect((a.stock, a.base), (15, 15));
    });

    test('contó 0: es un 0 de verdad, y va en rojo', () async {
      final id = await producto('Pan');
      await contar(id, 0, DateTime(2026, 12, 14));
      final a = await est.anillo(id);
      expect((a.stock, a.fraccion, a.rojo, a.revisar), (0, 0, true, false));
    });

    test('coincide con Libro.stock; casa y fiado descuentan', () async {
      final id = await producto('Pan');
      await contar(id, 4, DateTime(2026, 12, 10));
      await vender(id, 3, DateTime(2026, 12, 10)); // misma fecha: ya contado
      await vender(id, 1, DateTime(2026, 12, 11), tipo: TipoSalida.fiado);
      await paraLaCasa(id, 1, DateTime(2026, 12, 11));
      expect((await est.anillo(id)).stock, 2);
      expect(await libro.stock(id), 2);
      await vender(id, 5, DateTime(2026, 12, 12));
      final a = await est.anillo(id);
      expect((a.stock, a.revisar, a.rojo), (-3, true, false));
      expect(await libro.stock(id), -3);
    });
  });

  group('qué comprar', () {
    test('mínimo 7 días; lo de la casa gasta stock, no es venta', () async {
      final id = await producto('Leche');
      await contar(id, 28, DateTime(2026, 12, 14));
      await vender(id, 10, DateTime(2026, 12, 14, 8));
      await paraLaCasa(id, 4, DateTime(2026, 12, 15, 8));
      // 2 días de historia → se divide por 7: 14 / 7 = 2 por día. Quedan 14 → 7 días.
      final c = (await est.queComprar()).single;
      expect(c.stock, 14);
      expect(c.diasAlcanza, 7);
      expect(c.vendidosSemana, 10);
    });

    test('sin contar y solo consumido en casa: no hay consejo', () async {
      final id = await producto('Té');
      await paraLaCasa(id, 3, DateTime(2026, 12, 15, 8));
      expect(await est.queComprar(), isEmpty);
      expect(await est.contarCinco(), isEmpty);
    });

    test('los días que alcanza son exactos, sin error de decimales', () async {
      final id = await producto('Pan');
      await contar(id, 18, DateTime(2026, 12, 15, 7));
      await vender(id, 9, DateTime(2026, 12, 15, 8)); // 9 en 7 días; quedan 9
      expect((await est.queComprar()).single.diasAlcanza, 7);
    });

    test('no mira más allá de 14 días', () async {
      final id = await producto('Leche');
      await vender(id, 500, DateTime(2026, 12, 1, 11, 59));
      await vender(id, 28, DateTime(2026, 12, 2, 13));
      await contar(id, 5, DateTime(2026, 12, 14));
      expect((await est.queComprar()).single.diasAlcanza, 2); // 5 a 2 por día
    });

    test('«esta semana» es la de «Cómo va»: de lunes a hoy', () async {
      final id = await producto('Pan');
      await vender(id, 6, DateTime(2026, 12, 12, 9)); // sábado
      ahora = DateTime(2026, 12, 14, 7); // lunes temprano
      expect((await est.comoVa(semana: true)).masVendidos, isEmpty);
      var c = (await est.queComprar()).single; // sigue en la lista
      expect(c.vendidosSemana, 0);
      await vender(id, 2, DateTime(2026, 12, 14, 6));
      c = (await est.queComprar()).single;
      expect(c.vendidosSemana, 2);
    });

    test('orden: mal contado, lo que se acaba antes y lo sin contar', () async {
      Future<String> caso(String nombre, int vende, int? queda) async {
        final id = await producto(nombre);
        if (queda != null) {
          await contar(id, queda + vende, DateTime(2026, 12, 15, 8));
        }
        await vender(id, vende, DateTime(2026, 12, 15, 9));
        return id;
      }

      await caso('Alcanza mucho', 7, 70);
      await caso('Una semana', 7, 7);
      await caso('Sin contar poco', 3, null);
      await caso('Sin contar mucho', 30, null);
      await caso('Mal contado', 9, -2);
      await caso('Un día', 7, 1);
      await caso('Se acabó', 7, 0);
      await libro.cambiarEstado(
        await caso('Ya no', 50, 1),
        EstadoProducto.inactivo,
      );
      await libro.registrarMontoSuelto(500);

      final lista = await est.queComprar();
      expect(
        {for (final c in lista) c.producto.nombre: c.diasAlcanza}.toString(),
        '{Mal contado: null, Se acabó: 0, Un día: 1, Una semana: 7, '
        'Alcanza mucho: 70, Sin contar mucho: null, Sin contar poco: null}',
      );
    });

    test('lo por verificar se vende: se aconseja y se cuenta', () async {
      final id = await producto(
        'Dudoso',
        estado: EstadoProducto.pendienteVerificar,
      );
      await vender(id, 3, DateTime(2026, 12, 15, 8));
      expect([for (final c in await est.queComprar()) c.producto.id], [id]);
      expect([for (final p in await est.contarCinco()) p.id], [id]);
    });
  });

  group('contar 5', () {
    test('lo consumido en casa no lo hace más vendido', () async {
      final te = await producto('Té');
      final pan = await producto('Pan');
      await vender(te, 1, DateTime(2026, 12, 15, 8));
      await paraLaCasa(te, 50, DateTime(2026, 12, 15, 8));
      await vender(pan, 2, DateTime(2026, 12, 15, 8));
      expect(
        [for (final p in await est.contarCinco()) p.nombre],
        ['Pan', 'Té'],
      );
    });

    test('«Ahora no»: domingo 23:59 todavía no, lunes 0:00 sí', () async {
      final id = await producto('Pan');
      await vender(id, 1, DateTime(2026, 12, 15, 9));
      await est.ahoraNoContarCinco();
      expect(await est.contarCinco(), isEmpty);
      ahora = DateTime(2026, 12, 20, 23, 59);
      expect(await est.contarCinco(), isEmpty);
      ahora = DateTime(2026, 12, 21);
      expect(await est.contarCinco(), hasLength(1));
    });
  });
}
