// Venta en QR e historial (mensaje 021, D-44). Datos INVENTADOS. Reglas 1, 5, 6 y 8.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/historial.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';

import '../drift/base_datos/generated/schema_v4.dart' as v4;

void main() {
  late BaseDatos db;
  late Libro libro;
  late String coca, pan, cliente;
  var t = 1000;

  setUp(() async {
    db = BaseDatos(NativeDatabase.memory());
    t = 1000;
    libro = Libro(db, reloj: () => t += 10);
    coca = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(coca, esVenta: true, centavos: 1300);
    pan = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(pan, esVenta: true, centavos: 100);
    cliente = await libro.crearCuenta('Cliente 1');
  });
  tearDown(() => db.close());

  Future<Resumen> resumen() => libro.resumenEntre(0, t + 1);
  Future<Historial> historial() => libro.historialEntre(0, t + 1);
  Future<int> contar(String tabla) async {
    final f = await db.customSelect('SELECT count(*) AS n FROM $tabla').getSingle();
    return f.read<int>('n');
  }

  Future<String> fiar(int panes) => libro.registrarVentaVarios(
    {pan: panes},
    tipo: TipoSalida.fiado,
    cuentaId: cliente,
  );

  group('la caja de billetes', () {
    test('QR de 13: la caja queda igual y QR suma 13', () async {
      await libro.registrarConteoCaja(5000);
      await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
      expect(await libro.cajaEsperada(), 5000);
      expect(await libro.cajaEntre(0, t + 1), 0);
      final r = await resumen();
      expect(r.porQr, 1300);
      expect(r.ventas, 1300); // se vendió igual: cuenta para las estadísticas
      expect(r.ventasBilletes, 0);
      expect(r.caja, 0);
    });

    test('billetes y QR mezclados: cada uno por su lado', () async {
      await libro.registrarConteoCaja(1000);
      await libro.registrarVentaVarios({coca: 1, pan: 2}, montosSueltos: [250]);
      await libro.registrarVentaVarios(
        {coca: 2},
        montosSueltos: [50],
        medio: MedioPago.qr,
      );
      await libro.registrarGasto(300);
      expect(await libro.cajaEsperada(), 1000 + 1750 - 300);
      final r = await resumen();
      expect((r.ventas, r.ventasBilletes, r.porQr), (4400, 1750, 2650));
      expect(r.caja, await libro.cajaEntre(0, t + 1));
    });

    test('anular un QR: deja de sumar y la caja no se mueve', () async {
      await libro.registrarConteoCaja(5000);
      final g = await libro.registrarVentaVarios({
        coca: 1,
        pan: 1,
      }, medio: MedioPago.qr);
      await libro.anularGrupo(g, 'Me equivoqué');
      expect((await resumen()).porQr, 0);
      expect(await libro.cajaEsperada(), 5000);
      expect(() => libro.anularGrupo(g, 'otra vez'), throwsA(isA<ReglaRota>()));
      // Nada se borró: están los 2 renglones, sus 2 anulaciones y cómo se pagó.
      expect(await contar('movimientos'), 4);
      expect(await contar('formas_pago'), 1);
    });

    test('anular una venta en billetes no toca lo de QR', () async {
      await libro.registrarConteoCaja(0);
      final g = await libro.registrarVentaVarios({coca: 1});
      await libro.registrarVentaVarios({pan: 1}, medio: MedioPago.qr);
      await libro.anularGrupo(g, 'x');
      expect(await libro.cajaEsperada(), 0);
      expect((await resumen()).porQr, 100);
    });

    test('cobro de fiado en QR: baja la deuda y no entra en la caja', () async {
      await fiar(10);
      await libro.registrarConteoCaja(2000);
      final qr = await libro.registrarCobro(cliente, 400, medio: MedioPago.qr);
      await libro.registrarCobro(cliente, 100);
      expect(await libro.saldoCuenta(cliente), 500);
      expect(await libro.cajaEsperada(), 2100);
      final r = await resumen();
      expect((r.cobros, r.cobrosBilletes, r.cobrosQr, r.porQr), (500, 100, 400, 400));
      await libro.anular(qr, 'era en billetes');
      expect(await libro.saldoCuenta(cliente), 900);
      expect(await libro.cajaEsperada(), 2100);
      expect((await resumen()).porQr, 0);
    });

    test('el stock baja igual con una venta en QR', () async {
      await libro.registrarConteo(coca, 10);
      await libro.registrarVentaVarios({coca: 3}, medio: MedioPago.qr);
      expect(await libro.stock(coca), 7);
    });

    test('un fiado no se paga en QR al anotarlo', () async {
      await expectLater(
        libro.registrarVentaVarios(
          {coca: 1},
          tipo: TipoSalida.fiado,
          cuentaId: cliente,
          medio: MedioPago.qr,
        ),
        throwsA(isA<ReglaRota>()),
      );
      expect(await contar('movimientos'), 0);
    });

    test('todo o nada: si la venta falla no queda la forma de pago', () async {
      final sinPrecio = await libro.crearProducto('Sal');
      await expectLater(
        libro.registrarVentaVarios({
          coca: 1,
          sinPrecio: 1,
        }, medio: MedioPago.qr),
        throwsA(isA<ReglaRota>()),
      );
      expect(await contar('movimientos'), 0);
      expect(await contar('formas_pago'), 0);
    });

    test('los movimientos dicen si fueron en QR', () async {
      await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
      await libro.registrarVentaVarios({pan: 1});
      await libro.registrarCobro(cliente, 100, medio: MedioPago.qr);
      final m = await libro.movimientosEntre(0, t + 1);
      expect(m.map((x) => (x.tipo, x.enQr)), [
        ('cobro', true),
        ('venta', false),
        ('venta', true),
      ]);
      expect((await libro.movimientosDeCuenta(cliente)).single.enQr, isTrue);
    });
  });

  group('formas_pago es solo-agregar', () {
    const a = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
    Future<void> insertar({
      String id = a,
      String? grupo,
      String? movimiento,
      String medio = 'qr',
      String orden = 'INSERT',
    }) {
      String sql(String? s) => s == null ? 'NULL' : "'$s'";
      return db.customStatement(
        '$orden INTO formas_pago (id, grupo_id, movimiento_id, medio, usuario, creado_en) '
        "VALUES ('$id', ${sql(grupo)}, ${sql(movimiento)}, '$medio', 'abuela', 1)",
      );
    }

    Matcher falla(String texto) =>
        throwsA(predicate((e) => '$e'.contains(texto), 'dice «$texto»'));

    test('no se modifica, no se borra y no se pisa', () async {
      final g = await libro.registrarVentaVarios({coca: 1});
      await expectLater(
        db.customStatement("UPDATE formas_pago SET medio = 'qr'"),
        falla('solo-agregar'),
      );
      await expectLater(
        db.customStatement('DELETE FROM formas_pago'),
        falla('solo-agregar'),
      );
      for (final orden in ['INSERT', 'INSERT OR REPLACE']) {
        await expectLater(
          insertar(grupo: g, orden: orden),
          falla('ya se anotó cómo se pagó'),
        );
      }
      expect((await resumen()).porQr, 0);
    });

    test('una venta vieja sin dato se puede quedar así: no se inventa una fila', () async {
      await libro.registrarSalida(coca, 1);
      expect(await contar('formas_pago'), 0);
      expect((await resumen()).ventasBilletes, 1300);
    });

    test('rechaza grupos que no son ventas, cobros falsos y medios raros', () async {
      final f = await fiar(1);
      final gasto = await libro.registrarGasto(100);
      final g = await libro.registrarVentaVarios({coca: 1});
      final c = await libro.registrarCobro(cliente, 50);
      await expectLater(insertar(grupo: f), falla('no es una venta'));
      await expectLater(insertar(grupo: 'no-existe'), falla('no es una venta'));
      await expectLater(insertar(movimiento: gasto), falla('no es un cobro'));
      await expectLater(insertar(), throwsA(anything)); // ni venta ni cobro
      await expectLater(
        insertar(grupo: g, movimiento: c),
        throwsA(anything),
      );
      final viejo = await libro.registrarSalida(coca, 1, grupoId: 'grupo-viejo');
      expect(viejo, isNotEmpty);
      await expectLater(
        insertar(grupo: 'grupo-viejo', medio: 'tarjeta'),
        throwsA(anything),
      );
    });
  });

  group('historial', () {
    test('una venta por grupo, con su total y cómo pagaron', () async {
      await libro.registrarVentaVarios({coca: 1, pan: 2}, montosSueltos: [350]);
      await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
      await fiar(7);
      await libro.registrarGasto(999);
      await libro.registrarCompra(888);
      await libro.registrarVentaVarios(
        {coca: 1},
        tipo: TipoSalida.consumoPropio,
        cuentaId: await libro.cuentaPropia(),
      );
      final h = await historial();
      expect(h.ventas.map((v) => (v.como, v.totalCentavos, v.renglones.length)), [
        (ComoPago.fiado, 700, 1),
        (ComoPago.qr, 1300, 1),
        (ComoPago.billetes, 1850, 3),
      ]);
      expect(h.ventas.first.cliente, 'Cliente 1');
      final grande = h.ventas.last.renglones;
      expect(grande.map((r) => (r.producto, r.cantidad, r.montoCentavos, r.suelto)), [
        ('Varios', 1, 350, true),
        ('Coca', 1, 1300, false),
        ('Pan', 2, 200, false),
      ]);
      expect(h.vendido, 1850 + 1300 + 700);
      expect(h.total(ComoPago.billetes), 1850);
      expect(h.total(ComoPago.qr), 1300);
      expect(h.total(ComoPago.fiado), 700);
      expect(h.de(ComoPago.qr).single.totalCentavos, 1300);
      expect(h.de(null), hasLength(3));
    });

    test('un cobro de fiado suma a billetes o QR, pero no es una venta nueva', () async {
      await fiar(10);
      await libro.registrarCobro(cliente, 400, medio: MedioPago.qr);
      await libro.registrarCobro(cliente, 300);
      final h = await historial();
      expect(h.vendido, 1000);
      expect(h.cobrado, 700);
      expect(h.total(ComoPago.qr), 400);
      expect(h.total(ComoPago.billetes), 300);
      // Cuadra con «Por QR» de Caja de hoy.
      expect(h.total(ComoPago.qr), (await resumen()).porQr);
    });

    test('anulada: queda a la vista con su motivo y su monto, y no suma', () async {
      final g = await libro.registrarVentaVarios({
        coca: 1,
        pan: 1,
      }, medio: MedioPago.qr);
      await libro.anularGrupo(g, 'era en billetes');
      final v = (await historial()).ventas.single;
      expect(v.anulada, isTrue);
      expect(v.motivo, 'era en billetes');
      expect(v.como, ComoPago.qr);
      expect(v.totalCentavos, 0);
      expect(v.montoVisible, 1400);
      expect((await historial()).total(ComoPago.qr), 0);
      expect((await historial()).vendido, 0);
    });

    test('si se anuló un solo renglón, la venta vale lo que queda', () async {
      await libro.registrarVentaVarios({coca: 1, pan: 1});
      final renglonPan = (await libro.movimientosEntre(0, t + 1)).first;
      expect(renglonPan.producto, 'Pan');
      await libro.anular(renglonPan.id, 'no llevó pan');
      final v = (await historial()).ventas.single;
      expect(v.anulada, isFalse);
      expect((v.totalCentavos, v.montoVisible), (1300, 1300));
      expect(v.renglones.map((r) => r.anulado), [false, true]);
    });

    test('ventas viejas sin grupo y sin forma de pago: cada una aparte, en billetes', () async {
      final suelta = await libro.registrarSalida(coca, 1);
      await libro.registrarSalida(pan, 1, grupoId: 'grupo-viejo');
      await libro.registrarSalida(coca, 1, grupoId: 'grupo-viejo');
      expect(await contar('formas_pago'), 0);
      final h = await historial();
      expect(h.ventas.map((v) => (v.grupoId, v.como, v.totalCentavos)), [
        ('grupo-viejo', ComoPago.billetes, 1400),
        (null, ComoPago.billetes, 1300),
      ]);
      expect(h.ventas.last.movimientoId, suelta);
      expect(await libro.cajaEntre(0, t + 1), 2700);
    });

    test('solo el período pedido, y salta los días vacíos', () async {
      t = 10000;
      await libro.registrarVentaVarios({coca: 1});
      t = 50000;
      await libro.registrarVentaVarios({pan: 1}, medio: MedioPago.qr);
      expect((await libro.historialEntre(10000, 20000)).vendido, 1300);
      expect((await libro.historialEntre(20000, 50000)).ventas, isEmpty);
      final antes = await libro.ventaAntesDe(50000);
      expect(antes, inInclusiveRange(10000, 20000));
      expect(await libro.ventaAntesDe(10000), isNull);
      expect(await libro.ventaDesde(20000), greaterThan(50000));
      expect(await libro.ventaDesde(60000), isNull);
    });
  });

  group('copia de seguridad', () {
    late Directory carpeta;
    late File base;
    setUp(() async {
      carpeta = await Directory.systemTemp.createTemp('pago_qr_');
      base = File('${carpeta.path}${Platform.pathSeparator}tienda.sqlite');
    });
    tearDown(() => carpeta.delete(recursive: true));

    test('restaurar una copia conserva cómo se pagó', () async {
      final vieja = BaseDatos(NativeDatabase(base));
      final l = Libro(vieja, reloj: () => 5000);
      final p = await l.crearProducto('Coca', estado: EstadoProducto.activo);
      await l.nuevoPrecio(p, esVenta: true, centavos: 1300);
      final c = await l.crearCuenta('Cliente 1');
      await l.registrarVentaVarios({p: 1}, medio: MedioPago.qr);
      await l.registrarVentaVarios({p: 2});
      await l.registrarCobro(c, 500, medio: MedioPago.qr);
      final copia = await exportarRespaldo(vieja, carpeta);
      await l.registrarVentaVarios({p: 4}, medio: MedioPago.qr); // después de la copia

      await restaurarRespaldo(vieja, copia, base);
      final nueva = BaseDatos(NativeDatabase(base));
      addTearDown(nueva.close);
      final l2 = Libro(nueva, reloj: () => 6000);
      final r = await l2.resumenEntre(0, 10000);
      expect((r.ventasQr, r.cobrosQr, r.ventasBilletes), (1300, 500, 2600));
      expect(await l2.cajaEntre(0, 10000), 2600);
      final h = await l2.historialEntre(0, 10000);
      expect(h.total(ComoPago.qr), 1800);
      await expectLater(
        nueva.customStatement('DELETE FROM formas_pago'),
        throwsA(isA<Exception>()),
      );
    });

    test('una copia hecha con la versión anterior (v4) se restaura: todo es billetes', () async {
      final archivo = File('${carpeta.path}${Platform.pathSeparator}v4.sqlite');
      final antigua = v4.DatabaseAtV4(NativeDatabase(archivo));
      const p = '11111111-1111-4111-8111-111111111111';
      const m = '44444444-4444-4444-8444-444444444444';
      await antigua.customStatement(
        "INSERT INTO productos (id, nombre, creado_en) VALUES ('$p', 'Coca', 1)",
      );
      await antigua.customStatement(
        'INSERT INTO movimientos (id, tipo, fecha, usuario, grupo_id, producto_id, cantidad, '
        'precio_unitario_centavos, monto_centavos, creado_en) '
        "VALUES ('$m', 'venta', 2, 'abuela', 'g', '$p', 1, 1300, 1300, 2)",
      );
      await antigua.close();

      final actual = BaseDatos(NativeDatabase(base));
      await actual.customSelect('SELECT 1').get();
      await restaurarRespaldo(actual, archivo, base);
      final nueva = BaseDatos(NativeDatabase(base));
      addTearDown(nueva.close);
      final l = Libro(nueva, reloj: () => 100);
      expect(await l.cajaEntre(0, 1000), 1300);
      expect((await l.resumenEntre(0, 1000)).porQr, 0);
      expect(
        (await l.historialEntre(0, 1000)).ventas.single.como,
        ComoPago.billetes,
      );
    });
  });
}
