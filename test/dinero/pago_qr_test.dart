// Venta en QR e historial (mensaje 021, D-44): casos que no están en qr_estadisticas_test ni en
// medios_pago_test. Datos INVENTADOS. Reglas 1, 5 y 6.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';

import '../drift/base_datos/generated/schema_v4.dart' as v4;

void main() {
  late BaseDatos db;
  late Libro libro;
  late Estadisticas est;
  late String coca, pan, cliente;
  var t = 1000;

  setUp(() async {
    db = BaseDatos(NativeDatabase.memory());
    t = 1000;
    libro = Libro(db, reloj: () => t += 10);
    est = Estadisticas(libro, reloj: () => t);
    coca = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(coca, esVenta: true, centavos: 1300);
    pan = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(pan, esVenta: true, centavos: 100);
    cliente = await libro.crearCuenta('Cliente 1');
  });
  tearDown(() => db.close());

  Future<Resumen> resumen() => libro.resumenEntre(0, t + 1);
  Future<List<VentaHistorial>> historial() => est.historialEntre(0, t + 1);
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
    test('billetes y QR mezclados, con montos sueltos: cada uno por su lado', () async {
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
      expect((r.ventas, r.porQr), (4400, 2650));
      expect(r.caja, await libro.cajaEntre(0, t + 1));
    });

    test('anular un QR de varios renglones: deja de sumar, la caja no se mueve y nada se borra', () async {
      await libro.registrarConteoCaja(5000);
      final g = await libro.registrarVentaVarios({
        coca: 1,
        pan: 1,
      }, medio: MedioPago.qr);
      expect(await libro.cajaEsperada(), 5000);
      await libro.anularGrupo(g, 'Me equivoqué');
      expect((await resumen()).porQr, 0);
      expect(await libro.cajaEsperada(), 5000);
      await expectLater(libro.anularGrupo(g, 'otra'), throwsA(isA<ReglaRota>()));
      expect(await contar('movimientos'), 4); // 2 renglones + 2 anulaciones
      expect(await contar('medios_pago'), 2);
    });

    test('anular una venta en billetes no toca lo de QR', () async {
      await libro.registrarConteoCaja(0);
      final g = await libro.registrarVentaVarios({coca: 1});
      await libro.registrarVentaVarios({pan: 1}, medio: MedioPago.qr);
      await libro.anularGrupo(g, 'x');
      expect(await libro.cajaEsperada(), 0);
      expect((await resumen()).porQr, 100);
    });

    test('anular un cobro en QR: vuelve la deuda y la caja no cambia', () async {
      await fiar(10);
      await libro.registrarConteoCaja(2000);
      final qr = await libro.registrarCobro(cliente, 400, medio: MedioPago.qr);
      await libro.registrarCobro(cliente, 100);
      expect(await libro.saldoCuenta(cliente), 500);
      expect(await libro.cajaEsperada(), 2100);
      await libro.anular(qr, 'no pagó');
      expect(await libro.saldoCuenta(cliente), 900);
      expect(await libro.cajaEsperada(), 2100);
      expect((await resumen()).porQr, 0);
    });

    test('el stock baja igual con una venta en QR', () async {
      await libro.registrarConteo(coca, 10);
      await libro.registrarVentaVarios({coca: 3}, medio: MedioPago.qr);
      expect(await libro.stock(coca), 7);
    });

    test('todo o nada: si la venta falla no queda ni el medio de pago', () async {
      final sinPrecio = await libro.crearProducto('Sal');
      await expectLater(
        libro.registrarVentaVarios({
          coca: 1,
          sinPrecio: 1,
        }, medio: MedioPago.qr),
        throwsA(isA<ReglaRota>()),
      );
      expect(await contar('movimientos'), 0);
      expect(await contar('medios_pago'), 0);
    });
  });

  group('historial', () {
    test('una venta por grupo, con su total, su cliente y sus productos en orden', () async {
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
      expect(h.map((v) => (v.forma, v.totalCentavos, v.lineas.length)), [
        ('fiado', 700, 1),
        ('qr', 1300, 1),
        ('billetes', 1850, 3),
      ]);
      expect(h.first.cuenta, 'Cliente 1');
      expect(h.last.lineas.map((l) => (l.producto, l.cantidad, l.montoCentavos)), [
        ('Varios', 1, 350),
        ('Coca', 1, 1300),
        ('Pan', 2, 200),
      ]);
    });

    test('ventas viejas sin grupo y sin medio: cada una aparte, en billetes', () async {
      final suelta = await libro.registrarSalida(coca, 1);
      await libro.registrarSalida(pan, 1, grupoId: 'grupo-viejo');
      await libro.registrarSalida(coca, 1, grupoId: 'grupo-viejo');
      expect(await contar('medios_pago'), 0);
      expect((await historial()).map((v) => (v.clave, v.forma, v.totalCentavos)), [
        ('grupo-viejo', 'billetes', 1400),
        (suelta, 'billetes', 1300),
      ]);
      expect(await libro.cajaEntre(0, t + 1), 2700);
    });

    test('el QR del historial cuadra con «Por QR» de la caja, con pagos de fiado incluidos', () async {
      await fiar(10);
      await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
      await libro.registrarCobro(cliente, 400, medio: MedioPago.qr);
      await libro.registrarCobro(cliente, 300);
      final tot = Estadisticas.totalesPorForma(await historial());
      expect(tot['qr'], 1700);
      expect(tot['qr'], (await resumen()).porQr);
      expect(tot['billetes'], await libro.cajaEntre(0, t + 1));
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

    test('restaurar conserva cómo se pagaron también los cobros, y el historial', () async {
      final vieja = BaseDatos(NativeDatabase(base));
      final l = Libro(vieja, reloj: () => 5000);
      final p = await l.crearProducto('Coca', estado: EstadoProducto.activo);
      await l.nuevoPrecio(p, esVenta: true, centavos: 1300);
      final c = await l.crearCuenta('Cliente 1');
      await l.registrarVentaVarios({p: 1}, medio: MedioPago.qr);
      await l.registrarVentaVarios({p: 2});
      final cobro = await l.registrarCobro(c, 500, medio: MedioPago.qr);
      final copia = await exportarRespaldo(vieja, carpeta);
      await l.registrarVentaVarios({p: 4}, medio: MedioPago.qr); // después de la copia

      await restaurarRespaldo(vieja, copia, base);
      final nueva = BaseDatos(NativeDatabase(base));
      addTearDown(nueva.close);
      final l2 = Libro(nueva, reloj: () => 6000);
      expect((await l2.resumenEntre(0, 10000)).porQr, 1800);
      expect(await l2.cajaEntre(0, 10000), 2600);
      expect(await l2.medioDe(cobro), MedioPago.qr);
      final h = await Estadisticas(l2).historialEntre(0, 10000);
      expect(Estadisticas.totalesPorForma(h)['qr'], 1800);
    });

    test('una copia de la versión anterior (v4) se restaura: todo cuenta como billetes', () async {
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
      final h = await Estadisticas(l).historialEntre(0, 1000);
      expect(h.single.forma, 'billetes');
      // Y ya se puede vender en QR sobre esa base.
      await l.registrarVentaVarios({}, montosSueltos: [500], medio: MedioPago.qr);
      expect((await l.resumenEntre(0, 1000)).porQr, 500);
    });

    test('después de restaurar tampoco se puede pisar el medio con INSERT OR REPLACE', () async {
      final vieja = BaseDatos(NativeDatabase(base));
      final l = Libro(vieja, reloj: () => 5000);
      final id = await l.registrarMontoSuelto(500, medio: MedioPago.qr);
      final copia = await exportarRespaldo(vieja, carpeta);
      await restaurarRespaldo(vieja, copia, base);
      final nueva = BaseDatos(NativeDatabase(base));
      addTearDown(nueva.close);
      await expectLater(
        nueva.customStatement(
          'INSERT OR REPLACE INTO medios_pago (id, movimiento_id, medio, creado_en) '
          "VALUES ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', '$id', 'billetes', 1)",
        ),
        throwsA(
          predicate((e) => '$e'.contains('medios_pago es solo-agregar'), 'lo frena un trigger de solo-agregar'),
        ),
      );
      expect(await Libro(nueva).medioDe(id), MedioPago.qr);
    });
  });
}
