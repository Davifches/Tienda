// Cómo va la tienda, Qué comprar y Contar 5: las cuentas y sus bordes.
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
      DateTime(2026),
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

  int ms(int a, int m, int d, [int h = 0, int mi = 0]) =>
      DateTime(a, m, d, h, mi).millisecondsSinceEpoch;

  group('tramos en hora local', () {
    test('semana: de lunes a ahora contra el lunes pasado a la misma hora', () {
      final t = Tramos.de(Periodo.semana, ms(2026, 12, 15, 12));
      expect(t.desde, ms(2026, 12, 14));
      expect(t.hasta, ms(2026, 12, 15, 12) + 1);
      expect(t.antesDesde, ms(2026, 12, 7));
      expect(t.antesHasta, ms(2026, 12, 8, 12) + 1);
    });

    test('lunes recién empezado y domingo a la noche', () {
      expect(
        Tramos.de(Periodo.semana, ms(2026, 12, 14)).desde,
        ms(2026, 12, 14),
      );
      final domingo = Tramos.de(Periodo.semana, ms(2026, 12, 20, 23, 59));
      expect(domingo.desde, ms(2026, 12, 14));
      expect(domingo.antesHasta, ms(2026, 12, 13, 23, 59) + 1);
    });

    test('semana que cruza el año', () {
      final t = Tramos.de(Periodo.semana, ms(2027, 1, 2, 10)); // sábado
      expect(t.desde, ms(2026, 12, 28));
      expect(t.antesDesde, ms(2026, 12, 21));
    });

    test('mes: inicio de mes, enero y un mes anterior más corto', () {
      final primero = Tramos.de(Periodo.mes, ms(2026, 12, 1, 9));
      expect(primero.desde, ms(2026, 12, 1));
      expect(primero.antesDesde, ms(2026, 11, 1));
      expect(primero.antesHasta, ms(2026, 11, 1, 9) + 1);

      final enero = Tramos.de(Periodo.mes, ms(2027, 1, 10, 9));
      expect(enero.antesDesde, ms(2026, 12, 1));
      expect(enero.antesHasta, ms(2026, 12, 10, 9) + 1);

      // 30 de marzo: febrero entero, sin meterse en marzo.
      final marzo = Tramos.de(Periodo.mes, ms(2026, 3, 30, 9));
      expect(marzo.antesDesde, ms(2026, 2, 1));
      expect(marzo.antesHasta, ms(2026, 3, 1));
    });
  });

  group('cómo va', () {
    test('primer día y base vacía: todo en cero, sin comparar', () async {
      for (final p in Periodo.values) {
        final v = await est.comoVa(p);
        expect(v.totalCentavos, 0);
        expect(v.anteriorCentavos, isNull);
        expect(v.diferenciaCentavos, isNull);
        expect(v.sinComparar, SinComparar.pocosDias);
        expect(v.masVendidos, isEmpty);
        expect(v.noVendidos, isEmpty);
      }
      expect(await est.diasConHistoria(), 0);
    });

    test(
      'suma ventas, fiado y monto suelto; no la casa, ni lo anulado, ni cobros',
      () async {
        final pan = await producto('Pan', precio: 50);
        final hoy = DateTime(2026, 12, 15, 9);
        await vender(pan, 10, hoy); // 5,00
        await vender(pan, 4, hoy, tipo: TipoSalida.fiado); // 2,00
        await vender(pan, 7, hoy, tipo: TipoSalida.consumoPropio);
        final mal = await vender(pan, 100, hoy);
        await libro.anular(mal, 'me equivoqué');
        await en(hoy, () => libro.registrarMontoSuelto(350)); // 3,50
        final cliente = await libro.crearCuenta('Otro');
        await libro.registrarCobro(cliente, 900);
        await libro.registrarGasto(700);

        final v = await est.comoVa(Periodo.semana);
        expect(v.totalCentavos, 500 + 200 + 350);
        expect(
          v.masVendidos.single.producto.nombre,
          'Pan',
        ); // «Varios» no entra
        expect(v.masVendidos.single.cantidad, 14);
        expect(v.noVendidos, isEmpty);
      },
    );

    test(
      'anular hoy una venta de la semana pasada la saca de esa semana',
      () async {
        final pan = await producto('Pan');
        await vender(pan, 1, DateTime(2026, 12, 1, 8));
        final vieja = await vender(pan, 5, DateTime(2026, 12, 8, 8));
        await vender(pan, 2, DateTime(2026, 12, 14, 8));
        expect((await est.comoVa(Periodo.semana)).anteriorCentavos, 500);
        await libro.anular(vieja, 'estaba repetida');
        final v = await est.comoVa(Periodo.semana);
        expect(v.anteriorCentavos, 0);
        expect(
          v.diferenciaCentavos,
          200,
        ); // sin porcentajes: no hay división por cero
      },
    );

    test('compara con el mismo tramo, no con la semana entera', () async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 11, 30, 8));
      await vender(pan, 3, DateTime(2026, 12, 7, 8)); // lunes pasado: entra
      await vender(
        pan,
        4,
        DateTime(2026, 12, 8, 12),
      ); // martes a la misma hora: entra
      await vender(
        pan,
        50,
        DateTime(2026, 12, 8, 12, 1),
      ); // un minuto después: no
      await vender(pan, 60, DateTime(2026, 12, 13, 23, 59)); // domingo: no
      await vender(
        pan,
        2,
        DateTime(2026, 12, 14, 0),
      ); // lunes a las 0:00: esta semana
      final v = await est.comoVa(Periodo.semana);
      expect(v.sinComparar, isNull);
      expect(v.totalCentavos, 200);
      expect(v.anteriorCentavos, 700);
      expect(v.diferenciaCentavos, -500);
    });

    test('3 días de historia no compara; 6 tampoco', () async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 12, 13, 8));
      expect(await est.diasConHistoria(), 3);
      expect(
        (await est.comoVa(Periodo.semana)).sinComparar,
        SinComparar.pocosDias,
      );
      await vender(pan, 1, DateTime(2026, 12, 10, 23, 59));
      expect(await est.diasConHistoria(), 6);
      expect(
        (await est.comoVa(Periodo.mes)).sinComparar,
        SinComparar.pocosDias,
      );
    });

    test(
      'con 7 días pero sin el período anterior entero, tampoco compara',
      () async {
        final pan = await producto('Pan');
        await vender(
          pan,
          1,
          DateTime(2026, 12, 8, 8),
        ); // martes: faltó el lunes 7
        expect(
          (await est.comoVa(Periodo.semana)).sinComparar,
          SinComparar.anteriorIncompleto,
        );
        await vender(pan, 1, DateTime(2026, 12, 7, 20));
        expect((await est.comoVa(Periodo.semana)).sinComparar, isNull);
        expect(
          (await est.comoVa(Periodo.mes)).sinComparar,
          SinComparar.anteriorIncompleto,
        );
      },
    );

    test('una prueba anulada no cuenta como primer día', () async {
      final pan = await producto('Pan');
      final prueba = await vender(pan, 1, DateTime(2026, 11, 1, 8));
      await libro.anular(prueba, 'era una prueba');
      expect(await est.diasConHistoria(), 0);
    });

    test('los 5 más vendidos por cantidad, y lo que no se vendió', () async {
      for (var i = 1; i <= 6; i++) {
        await vender(await producto('P$i'), i, DateTime(2026, 12, 15, 8));
      }
      await producto('Nadie lo pidió');
      await producto('Dudoso', estado: EstadoProducto.pendienteVerificar);
      await producto('Apagado', estado: EstadoProducto.inactivo);
      await producto('Viejo', estado: EstadoProducto.descontinuado);
      final v = await est.comoVa(Periodo.semana);
      expect(
        [for (final m in v.masVendidos) m.producto.nombre],
        [
          'P6', 'P5', 'P4', 'P3', 'P2', //
        ],
      );
      expect(
        [for (final p in v.noVendidos) p.nombre],
        ['Dudoso', 'Nadie lo pidió'],
      );
    });

    test('un descontinuado que se vendió sigue en el ranking', () async {
      final id = await producto('Gaseosa vieja');
      await vender(id, 3, DateTime(2026, 12, 14, 8));
      await libro.cambiarEstado(id, EstadoProducto.descontinuado);
      final v = await est.comoVa(Periodo.semana);
      expect(v.masVendidos.single.producto.nombre, 'Gaseosa vieja');
      expect(await est.queComprar(), isEmpty);
      expect(await est.porContar(), isEmpty);
    });

    test('inicio de mes: lo de ayer es del mes pasado', () async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 11, 1, 7));
      await vender(pan, 9, DateTime(2026, 11, 30, 23, 59));
      ahora = DateTime(2026, 12, 1, 8);
      await vender(pan, 2, DateTime(2026, 12, 1, 0));
      final v = await est.comoVa(Periodo.mes);
      expect(v.totalCentavos, 200);
      expect(v.anteriorCentavos, 100); // solo el 1 de noviembre hasta las 8
    });
  });

  group('nivel (anillo)', () {
    Future<void> contar(String id, int n, DateTime cuando) =>
        en(cuando, () => libro.registrarConteo(id, n));
    Future<String> llegan(String id, int n, DateTime cuando) => en(
      cuando,
      () => libro.registrarCompra(100, productoId: id, cantidad: n),
    );

    test('sin conteo no hay número, aunque hayan llegado', () async {
      final id = await producto('Pan');
      await llegan(id, 20, DateTime(2026, 12, 14));
      final n = await est.nivel(id);
      expect(n.queda, isNull);
      expect(n.habia, isNull);
      expect(n.conocido, isFalse);
      expect(n.poco, isFalse);
      expect(n.contarDeNuevo, isFalse);
      expect(n.fraccion, 0);
    });

    test('borde del 25 %: 25 de 100 es poco, 26 no', () async {
      final id = await producto('Pan');
      await contar(id, 100, DateTime(2026, 12, 14));
      expect((await est.nivel(id)).fraccion, 1);
      await vender(id, 74, DateTime(2026, 12, 14, 8));
      var n = await est.nivel(id);
      expect((n.queda, n.habia, n.poco), (26, 100, false));
      await vender(id, 1, DateTime(2026, 12, 14, 9));
      n = await est.nivel(id);
      expect((n.queda, n.habia, n.poco), (25, 100, true));
      expect(n.fraccion, 0.25);
    });

    test('la llegada más nueva que el conteo cambia lo que había', () async {
      final id = await producto('Pan');
      await contar(id, 10, DateTime(2026, 12, 10));
      await vender(id, 8, DateTime(2026, 12, 11)); // quedan 2
      await llegan(id, 22, DateTime(2026, 12, 12)); // quedan 24
      await vender(id, 6, DateTime(2026, 12, 13)); // quedan 18
      var n = await est.nivel(id);
      expect((n.queda, n.habia), (18, 24));
      await contar(id, 15, DateTime(2026, 12, 14)); // manda el conteo
      n = await est.nivel(id);
      expect((n.queda, n.habia), (15, 15));
    });

    test('una llegada anulada no suma ni cambia lo que había', () async {
      final id = await producto('Pan');
      await contar(id, 10, DateTime(2026, 12, 10));
      final mal = await llegan(id, 100, DateTime(2026, 12, 12));
      await libro.anular(mal, 'era de otro');
      final n = await est.nivel(id);
      expect((n.queda, n.habia), (10, 10));
    });

    test('contó 0: es un 0 de verdad, y es poco', () async {
      final id = await producto('Pan');
      await contar(id, 0, DateTime(2026, 12, 14));
      final n = await est.nivel(id);
      expect((n.queda, n.conocido, n.poco, n.fraccion), (0, true, true, 0));
    });

    test('negativo: contá de nuevo', () async {
      final id = await producto('Pan');
      await contar(id, 2, DateTime(2026, 12, 14));
      await vender(id, 5, DateTime(2026, 12, 14, 9));
      final n = await est.nivel(id);
      expect(
        (n.queda, n.contarDeNuevo, n.conocido, n.poco),
        (-3, true, false, false),
      );
      expect(n.fraccion, 0);
    });

    test('siempre coincide con Libro.stock', () async {
      final ids = [for (var i = 0; i < 4; i++) await producto('P$i')];
      await contar(ids[0], 10, DateTime(2026, 12, 10));
      await vender(
        ids[0],
        3,
        DateTime(2026, 12, 10),
      ); // misma fecha: ya contado
      await vender(ids[0], 2, DateTime(2026, 12, 11));
      await contar(ids[1], 4, DateTime(2026, 12, 10));
      await llegan(ids[1], 6, DateTime(2026, 12, 11));
      await vender(
        ids[1],
        1,
        DateTime(2026, 12, 12),
        tipo: TipoSalida.consumoPropio,
      );
      await contar(ids[2], 1, DateTime(2026, 12, 10));
      await vender(ids[2], 5, DateTime(2026, 12, 12), tipo: TipoSalida.fiado);
      final todos = await est.niveles();
      for (final id in ids) {
        expect(todos[id]?.queda, await libro.stock(id));
        expect((await est.nivel(id)).queda, await libro.stock(id));
      }
      expect(todos.length, 3);
    });
  });

  group('qué comprar', () {
    test('sin ventas no aconseja nada', () async {
      await libro.registrarConteo(await producto('Pan'), 5);
      expect(await est.queComprar(), isEmpty);
    });

    test(
      'promedio: mínimo 7 días de historia, y cuenta lo de la casa',
      () async {
        final id = await producto('Leche');
        await en(DateTime(2026, 12, 14), () => libro.registrarConteo(id, 28));
        await vender(id, 10, DateTime(2026, 12, 14, 8));
        await vender(
          id,
          4,
          DateTime(2026, 12, 15, 8),
          tipo: TipoSalida.consumoPropio,
        );
        // 2 días de historia → se divide por 7: 14 / 7 = 2 por día. Quedan 14 → 7 días.
        final c = (await est.queComprar()).single;
        expect(c.nivel.queda, 14);
        expect(c.alcanzaDias, 7);
        expect(
          (c.vendidasSemana, c.vendidas14),
          (10, 10),
        ); // la casa no es venta
      },
    );

    test('con más historia divide por 14 y no mira más atrás', () async {
      final id = await producto('Leche');
      await vender(
        id,
        500,
        DateTime(2026, 12, 1, 23, 59),
      ); // hace 14 días: afuera
      await vender(
        id,
        28,
        DateTime(2026, 12, 2, 0),
      ); // el primero de los 14 días
      await en(DateTime(2026, 12, 14), () => libro.registrarConteo(id, 5));
      final c = (await est.queComprar()).single;
      expect(c.vendidas14, 28);
      expect(c.alcanzaDias, 2); // 5 / 2 por día = 2 días y medio → 2 enteros
    });

    test('orden: lo que se acaba antes, después lo sin contar, al final lo que alcanza', () async {
      final cuando = DateTime(2026, 12, 15, 9);
      Future<String> caso(String nombre, int vende, int? queda) async {
        final id = await producto(nombre);
        if (queda != null) {
          await en(
            DateTime(2026, 12, 15, 8),
            () => libro.registrarConteo(id, queda + vende),
          );
        }
        await vender(id, vende, cuando);
        return id;
      }

      await caso('Alcanza mucho', 7, 70); // 70 días
      await caso('Una semana', 7, 7);
      await caso('Sin contar poco', 3, null);
      await caso('Sin contar mucho', 30, null);
      await caso('Mal contado', 9, -2);
      await caso('Un día', 7, 1);
      await caso('Se acabó', 7, 0);
      await caso('Menos de un día', 14, 1);
      final viejo = await caso('Ya no', 50, 1);
      await libro.cambiarEstado(viejo, EstadoProducto.inactivo);
      await en(cuando, () => libro.registrarMontoSuelto(500));

      final lista = await est.queComprar();
      expect(
        [for (final c in lista) c.producto.nombre],
        [
          'Menos de un día', // 0 días, y sale más que el que sigue
          'Se acabó',
          'Un día',
          'Sin contar mucho',
          'Mal contado',
          'Sin contar poco',
          'Una semana',
          'Alcanza mucho',
        ],
      );
      expect(
        [for (final c in lista) c.alcanzaDias],
        [
          0, 0, 1, null, null, null, 7, 70, //
        ],
      );
    });

    test('un día con fecha dudosa no cuenta', () async {
      final id = await producto('Pan');
      await db.customInsert(
        'INSERT INTO movimientos (id, tipo, fecha, revisar_fecha, usuario, producto_id, cantidad, '
        "precio_unitario_centavos, monto_centavos, creado_en) VALUES (?, 'venta', ?, 1, "
        "'importacion', ?, 4, 100, 400, 1)",
        variables: [
          Variable.withString('00000000-0000-4000-8000-000000000001'),
          Variable.withInt(ms(2026, 12, 15, 8)),
          Variable.withString(id),
        ],
      );
      expect((await est.comoVa(Periodo.semana)).totalCentavos, 0);
      expect(await est.diasConHistoria(), 0);
      expect(await est.queComprar(), isEmpty);
    });
  });

  group('contar 5', () {
    test('los más vendidos que no se contaron en 7 días', () async {
      final ids = <String>[];
      for (var i = 1; i <= 7; i++) {
        final id = await producto('P$i');
        ids.add(id);
        await vender(id, i, DateTime(2026, 12, 15, 8));
      }
      await producto('Nunca vendido');
      expect(
        [for (final p in await est.porContar()) p.nombre],
        [
          'P7', 'P6', 'P5', 'P4', 'P3', //
        ],
      );
      // Contado el martes pasado a la noche: hoy ya pasaron 7 días.
      await en(
        DateTime(2026, 12, 8, 23),
        () => libro.registrarConteo(ids[6], 9),
      );
      // Contado el miércoles: todavía no.
      await en(
        DateTime(2026, 12, 9, 0),
        () => libro.registrarConteo(ids[5], 9),
      );
      expect(
        [for (final p in await est.porContar()) p.nombre],
        [
          'P7', 'P5', 'P4', 'P3', 'P2', //
        ],
      );
    });

    test('para la casa no es una venta: no pide contarlo', () async {
      final id = await producto('Té');
      await vender(
        id,
        3,
        DateTime(2026, 12, 15, 8),
        tipo: TipoSalida.consumoPropio,
      );
      expect(await est.porContar(), isEmpty);
    });

    test('Inicio espera a tener 5, o 7 días de historia', () async {
      final id = await producto('Pan');
      await vender(id, 1, DateTime(2026, 12, 15, 8));
      expect(await est.paraOfrecer(), isEmpty);
      await vender(id, 1, DateTime(2026, 12, 9, 8));
      expect(await est.diasConHistoria(), 7);
      expect((await est.paraOfrecer()).single.nombre, 'Pan');
    });
  });
}
