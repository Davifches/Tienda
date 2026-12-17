// Venta en QR e historial (mensaje 021): Cobrar, Caja de hoy, Historial y Me pagó en QR.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/caja_hoy.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/cobrar.dart';
import 'package:tienda/ui/fiado.dart';
import 'package:tienda/ui/historial.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';
import 'package:tienda/ui/venta_guardada.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late String coca, arroz, cliente;
  late int ahora;

  int hora(int dia, int h, [int m = 0]) =>
      DateTime(2026, 12, dia, h, m).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = hora(15, 12);
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> productos() async {
    coca = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(coca, esVenta: true, centavos: 1300, vigenteDesde: 1);
    await libro.marcarFavorito(coca, true);
    arroz = await libro.crearProducto('Arroz 1 kg', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1000, vigenteDesde: 1);
    cliente = await libro.crearCuenta('Cliente 1');
  }

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    bool chico = false,
  }) async {
    tester.view.physicalSize = chico
        ? const Size(360, 800)
        : const Size(1080, 2340);
    tester.view.devicePixelRatio = chico ? 1 : 2.75;
    tester.platformDispatcher.textScaleFactorTestValue = chico ? 1.3 : 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora),
          almacenVentaProvider.overrideWithValue(AlmacenVentaMemoria()),
        ],
        child: MaterialApp(theme: temaTienda(), home: pantalla),
      ),
    );
    await esperar(tester);
  }

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await esperar(tester);
  }

  /// Baja (o sube, con un paso negativo) la lista hasta que aparezca: las filas lejanas no existen todavía.
  Future<void> buscar(WidgetTester tester, Finder f, [double paso = 200]) async {
    await tester.scrollUntilVisible(
      f,
      paso,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Finder llave(String k) => find.byKey(Key(k));
  String texto(WidgetTester tester, String k) =>
      tester.widget<Text>(llave(k)).data!;
  Future<int> contar(WidgetTester tester, String donde) async {
    final f = await tester.runAsync(
      () => db.customSelect('SELECT count(*) AS n FROM $donde').getSingle(),
    );
    return f!.read<int>('n');
  }

  Future<void> cobrarCoca(WidgetTester tester) async {
    await tocar(tester, find.text('Coca'));
    await tocar(tester, llave('cobrar'));
    await tocar(tester, llave('cobrar_cuenta'));
    await tocar(tester, llave('venta_qr'));
  }

  Future<void> escribirMotivo(WidgetTester tester, String motivo) async {
    await tester.enterText(find.byType(TextField), motivo);
    await tocar(tester, find.text('Listo'));
    // El aviso queda encima y se lleva el toque siguiente.
    quitarAviso(tester.element(find.byType(MaterialApp)));
    await tester.pump();
  }

  group('Cobrar', () {
    testWidgets('Venta en QR: un toque, vuelve a Vender, sin vuelto, y la caja no cambia', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await productos();
        await libro.registrarConteoCaja(5000);
      });
      ahora += 5000;
      await abrir(tester, const PantallaVender());
      await cobrarCoca(tester);
      expect(find.byType(PantallaVuelto), findsNothing);
      expect(find.byType(PantallaCobrar), findsNothing);
      expect(find.text('Cobraste Bs 13,00'), findsOneWidget);
      expect(find.text('En QR'), findsOneWidget);
      expect(find.text('Me equivoqué'), findsOneWidget);
      expect(texto(tester, 'total'), 'Bs 0,00');
      expect(await tester.runAsync(() => libro.cajaEsperada()), 5000);
      final r = await tester.runAsync(() => libro.resumenEntre(0, ahora + 1));
      expect(r!.porQr, 1300);
    });

    testWidgets('dos toques seguidos anotan una sola vez', (tester) async {
      final listo = Completer<void>();
      var llamadas = 0, billetes = 0;
      await abrir(
        tester,
        PantallaCobrar(
          totalCentavos: 1300,
          anotar: () async {
            billetes++;
            return 'g';
          },
          anotarQr: () {
            llamadas++;
            return listo.future;
          },
          anular: (_) async {},
        ),
      );
      await tester.tap(llave('venta_qr'));
      await tester.tap(llave('venta_qr'));
      await tester.pump();
      await tester.tap(llave('venta_qr'));
      await tester.tap(llave('me_dio_justo')); // tampoco se anota además en billetes
      expect((llamadas, billetes), (1, 0));
      listo.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('dos toques con la base de verdad: una venta', (tester) async {
      await tester.runAsync(productos);
      await abrir(tester, const PantallaVender());
      await tocar(tester, find.text('Coca'));
      await tocar(tester, llave('cobrar'));
      await tocar(tester, llave('cobrar_cuenta'));
      await tester.tap(llave('venta_qr'));
      await tester.tap(llave('venta_qr'), warnIfMissed: false);
      await esperar(tester);
      expect(await contar(tester, "movimientos WHERE tipo = 'venta'"), 1);
      expect(await contar(tester, "medios_pago WHERE medio = 'qr'"), 1);
    });

    testWidgets('si falla, avisa y deja probar otra vez', (tester) async {
      var llamadas = 0;
      await abrir(
        tester,
        PantallaCobrar(
          totalCentavos: 1300,
          anotar: () async => 'g',
          anotarQr: () async {
            llamadas++;
            throw StateError('disco lleno');
          },
          anular: (_) async {},
        ),
      );
      await tocar(tester, llave('venta_qr'));
      expect(find.text('No se anotó. Probá otra vez.'), findsOneWidget);
      await tocar(tester, llave('venta_qr'));
      expect(llamadas, 2);
    });

    testWidgets('Me equivoqué: anula la venta en QR y vuelven los productos', (tester) async {
      await tester.runAsync(productos);
      await abrir(tester, const PantallaVender());
      await cobrarCoca(tester);
      await tocar(tester, find.text('Me equivoqué'));
      expect(find.text('Se anuló la venta. Los productos volvieron.'), findsOneWidget);
      expect(texto(tester, 'total'), 'Bs 13,00');
      final r = await tester.runAsync(() => libro.resumenEntre(0, ahora + 1));
      expect((r!.ventas, r.porQr), (0, 0));
      expect(await contar(tester, 'movimientos'), 2); // la venta y su anulación
    });

    testWidgets('Me equivoqué con otra venta empezada: no mezcla los productos', (tester) async {
      await tester.runAsync(productos);
      await tester.runAsync(() => libro.marcarFavorito(arroz, true));
      await abrir(tester, const PantallaVender());
      await cobrarCoca(tester);
      await tocar(tester, find.text('Arroz 1 kg'));
      await tocar(tester, find.text('Me equivoqué'));
      expect(find.text('Se anuló la venta en QR.'), findsOneWidget);
      expect(texto(tester, 'total'), 'Bs 10,00');
    });

    testWidgets('Me equivoqué después de salir de Vender no rompe nada', (tester) async {
      await tester.runAsync(productos);
      await abrir(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const PantallaVender()),
              ),
              child: const Text('entrar'),
            ),
          ),
        ),
      );
      await tocar(tester, find.text('entrar'));
      await cobrarCoca(tester);
      // El aviso tapa «Volver»: se sale igual, y «Me equivoqué» sigue en el aviso.
      Navigator.of(tester.element(find.byType(PantallaVender))).pop();
      await esperar(tester);
      await tocar(tester, find.text('Me equivoqué'));
      expect(tester.takeException(), isNull);
      expect(find.text('Se anuló la venta. Los productos volvieron.'), findsOneWidget);
      expect(await contar(tester, 'movimientos_vigentes'), 0);
    });
  });

  group('Caja de hoy', () {
    testWidgets('el QR va aparte y las cuentas de billetes cierran', (tester) async {
      await tester.runAsync(() async {
        await productos();
        await libro.registrarConteoCaja(10000);
        ahora += 1000;
        await libro.registrarVentaVarios({arroz: 1});
        await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
        await libro.registrarCobro(cliente, 200, medio: MedioPago.qr);
      });
      await abrir(tester, const PantallaCajaHoy());
      expect(texto(tester, 'caja_esperada'), 'Bs 110,00');
      expect(texto(tester, 'vendi'), '+ Bs 10,00');
      expect(llave('cobros'), findsNothing);
      expect(texto(tester, 'por_qr'), 'Por QR: Bs 15,00 (no está en el cajón)');
      await buscar(tester, find.text('Venta en QR · 1 Coca'));
      expect(find.text('Venta · 1 Arroz 1 kg'), findsOneWidget);
      expect(find.text('Me pagó en QR · Cliente 1'), findsOneWidget);
    });

    testWidgets('sin ventas en QR no muestra la línea', (tester) async {
      await abrir(tester, const PantallaCajaHoy());
      expect(llave('por_qr'), findsNothing);
      expect(llave('ver_historial'), findsOneWidget);
    });

    testWidgets('anular un QR de antes del conteo no pide contar de nuevo', (tester) async {
      await tester.runAsync(() async {
        await productos();
        await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
        ahora += 1000;
        await libro.registrarConteoCaja(5000);
      });
      await abrir(tester, const PantallaCajaHoy());
      // Beta 2.3: «Lo anotado» es solo lo de después del conteo; lo de antes se anula desde el historial.
      expect(find.text('Anular'), findsNothing);
      await tocar(tester, llave('ver_historial'));
      await tocar(tester, find.text('Coca'));
      await tocar(tester, llave('anular_venta'));
      await escribirMotivo(tester, 'no pagó');
      expect(find.text('Contá la plata de nuevo'), findsNothing);
      await tocar(tester, find.byIcon(Icons.arrow_back).first);
      expect(texto(tester, 'caja_esperada'), 'Bs 50,00');
    });
  });

  group('Historial', () {
    /// Ayer: una venta vieja sin grupo ni forma de pago. Hoy: billetes, QR, fiado y un cobro en QR.
    Future<void> dosDias() async {
      ahora = hora(13, 9);
      await productos();
      await libro.registrarSalida(coca, 1);
      ahora = hora(15, 15, 48);
      await libro.registrarVentaVarios({}, montosSueltos: [350]);
      ahora = hora(15, 16, 10);
      await libro.registrarVentaVarios(
        {arroz: 1},
        tipo: TipoSalida.fiado,
        cuentaId: cliente,
      );
      ahora = hora(15, 17, 30);
      await libro.registrarVentaVarios({arroz: 2, coca: 1}, montosSueltos: [50]);
      ahora = hora(15, 17, 42);
      await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);
      ahora = hora(15, 18, 5);
    }

    testWidgets('se abre desde Caja: hora, total, cómo pagaron y total de cada filtro', (
      tester,
    ) async {
      await tester.runAsync(dosDias);
      await abrir(tester, const PantallaCajaHoy());
      await tocar(tester, llave('ver_historial'));
      expect(find.byType(PantallaHistorial), findsOneWidget);
      expect(texto(tester, 'dia_historial'), 'Hoy, martes 15');
      expect(find.text('17:42'), findsOneWidget);
      expect(find.text('Otra cosa y 2 más'), findsOneWidget);
      expect(find.text('16:10 · Cliente 1'), findsOneWidget);
      expect(texto(tester, 'total_todo'), 'Bs 60,00');
      expect(texto(tester, 'total_billetes'), 'Bs 37,00');
      expect(texto(tester, 'total_qr'), 'Bs 13,00');
      expect(texto(tester, 'total_fiado'), 'Bs 10,00');
      expect(llave('aclara_cobros'), findsNothing);

      await tocar(tester, llave('filtro_qr'));
      expect(find.text('17:42'), findsOneWidget);
      expect(find.text('17:30'), findsNothing);
      await tocar(tester, llave('filtro_billetes'));
      expect(find.text('17:42'), findsNothing);
      expect(find.text('17:30'), findsOneWidget);
      expect(find.text('15:48'), findsOneWidget);
      await tocar(tester, llave('filtro_fiado'));
      expect(find.text('16:10 · Cliente 1'), findsOneWidget);
      expect(find.text('15:48'), findsNothing);
      await tocar(tester, llave('filtro_todo'));
      expect(find.text('17:42'), findsOneWidget);
    });

    testWidgets('día anterior salta los días vacíos; lo viejo cuenta como billetes', (tester) async {
      await tester.runAsync(dosDias);
      await abrir(tester, const PantallaHistorial());
      expect(tester.widget<OutlinedButton>(llave('dia_siguiente')).onPressed, isNull);
      await tocar(tester, llave('dia_anterior'));
      expect(texto(tester, 'dia_historial'), 'Domingo 13 de diciembre');
      expect(texto(tester, 'total_billetes'), 'Bs 13,00');
      expect(texto(tester, 'total_qr'), 'Bs 0,00');
      expect(find.text('09:00'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(llave('dia_anterior')).onPressed, isNull);
      await tocar(tester, llave('dia_siguiente'));
      expect(texto(tester, 'dia_historial'), 'Hoy, martes 15');
    });

    testWidgets('tocar una venta muestra sus productos; anularla la deja tachada', (tester) async {
      await tester.runAsync(dosDias);
      await abrir(tester, const PantallaHistorial());
      await tocar(tester, find.text('Otra cosa y 2 más'));
      expect(texto(tester, 'total_venta'), 'Bs 33,50');
      expect(texto(tester, 'como_pago'), '17:30 · Billetes');
      expect(find.text('2 Arroz 1 kg'), findsOneWidget);
      expect(find.text('1 Coca'), findsOneWidget);
      expect(find.text('Otra cosa'), findsOneWidget);
      expect(find.text('Bs 20,00'), findsOneWidget);

      await tocar(tester, llave('anular_venta'));
      await escribirMotivo(tester, 'me equivoqué');
      expect(find.byType(PantallaVentaHecha), findsNothing);
      expect(find.text('17:30 · Anulada'), findsOneWidget);
      final titulo = tester.widget<Text>(find.text('Otra cosa y 2 más'));
      expect(titulo.style!.decoration, TextDecoration.lineThrough);
      expect(texto(tester, 'total_billetes'), 'Bs 3,50');
      expect(texto(tester, 'total_qr'), 'Bs 13,00');

      // Una anulada se puede mirar, pero no se vuelve a anular.
      await tocar(tester, find.text('Otra cosa y 2 más'));
      expect(find.text('Anulada: me equivoqué'), findsOneWidget);
      expect(llave('anular_venta'), findsNothing);
    });

    testWidgets('una venta vieja sin grupo se anula igual', (tester) async {
      await tester.runAsync(dosDias);
      await abrir(tester, const PantallaHistorial());
      await tocar(tester, llave('dia_anterior'));
      await tocar(tester, find.text('Coca'));
      await tocar(tester, llave('anular_venta'));
      await escribirMotivo(tester, 'no era');
      expect(find.text('09:00 · Anulada'), findsOneWidget);
      expect(await contar(tester, "movimientos WHERE tipo = 'anulacion'"), 1);
    });

    testWidgets('un pago de fiado en QR se ve, suma en QR y se aclara', (tester) async {
      await tester.runAsync(() async {
        await dosDias();
        await libro.registrarCobro(cliente, 400, medio: MedioPago.qr);
      });
      await abrir(tester, const PantallaHistorial());
      expect(find.text('Me pagó Cliente 1'), findsOneWidget);
      expect(texto(tester, 'total_qr'), 'Bs 17,00');
      expect(texto(tester, 'total_todo'), 'Bs 60,00');
      expect(
        texto(tester, 'aclara_cobros'),
        'Te pagaron de fiado Bs 4,00. Está en Billetes o en QR, no en Vendido.',
      );
      await tocar(tester, find.text('Me pagó Cliente 1'));
      expect(find.text('Pago de fiado'), findsOneWidget);
      await tocar(tester, llave('anular_venta'));
      await escribirMotivo(tester, 'no pagó');
      await buscar(tester, llave('total_qr'), -200);
      expect(texto(tester, 'total_qr'), 'Bs 13,00');
      expect(await tester.runAsync(() => libro.saldoCuenta(cliente)), 1000);
    });

    testWidgets('anular billetes ya contados pide contar; un QR no', (tester) async {
      await tester.runAsync(() async {
        await dosDias();
        await libro.registrarConteoCaja(5000);
        ahora += 1000;
      });
      await abrir(tester, const PantallaCajaHoy());
      await tocar(tester, llave('ver_historial'));
      await tocar(tester, llave('filtro_qr'));
      await tocar(tester, find.text('Coca'));
      await tocar(tester, llave('anular_venta'));
      await escribirMotivo(tester, 'x');
      expect(find.text('Contá la plata de nuevo'), findsNothing);
      expect(find.byType(PantallaHistorial), findsOneWidget);

      await tocar(tester, llave('filtro_billetes'));
      await tocar(tester, find.text('Otra cosa y 2 más'));
      await tocar(tester, llave('anular_venta'));
      await escribirMotivo(tester, 'x');
      expect(find.text('Contá la plata de nuevo'), findsOneWidget);
      await tocar(tester, llave('contar_desde_aviso'));
      // Vuelve a Caja y abre el teclado para contar.
      expect(find.byType(PantallaHistorial), findsNothing);
      expect(llave('anotar_conteo'), findsOneWidget);
    });

    testWidgets('sin ventas: lo dice y no inventa días', (tester) async {
      await abrir(tester, const PantallaHistorial());
      expect(find.text('Nada anotado.'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(llave('dia_anterior')).onPressed, isNull);
    });
  });

  testWidgets('Fiado: Me pagó en QR baja la deuda y no entra en la caja', (tester) async {
    await tester.runAsync(() async {
      await productos();
      await libro.registrarConteoCaja(5000);
      await libro.registrarVentaVarios(
        {arroz: 3},
        tipo: TipoSalida.fiado,
        cuentaId: cliente,
      );
      ahora += 1000;
    });
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(cliente, 'Cliente 1', false)));
    await tocar(tester, llave('me_pago'));
    await tocar(tester, llave('pago_todo'));
    await tocar(tester, llave('pago_parte'));
    await tester.enterText(llave('monto_parte'), '12,5');
    await tester.pumpAndSettle();
    await tocar(tester, llave('pago_qr'));
    await tocar(tester, llave('confirmar_pago'));
    expect(texto(tester, 'saldo'), 'Bs 17,50');
    expect(find.text('Cliente 1 te pagó Bs 12,50'), findsOneWidget);
    expect(find.text('Me pagó en QR'), findsOneWidget); // el movimiento
    expect(await tester.runAsync(() => libro.cajaEsperada()), 5000);
  });

  testWidgets('letra al 130 % en 360×800: nada se corta y los botones se tocan', (tester) async {
    await tester.runAsync(() async {
      await productos();
      final largo = await libro.crearProducto(
        'Gaseosa sabor naranja de dos litros retornable',
        estado: EstadoProducto.activo,
      );
      await libro.nuevoPrecio(largo, esVenta: true, centavos: 123450, vigenteDesde: 1);
      await libro.registrarVentaVarios({largo: 9, coca: 1});
      await libro.registrarVentaVarios({largo: 9}, medio: MedioPago.qr);
      await libro.registrarVentaVarios({arroz: 1}, tipo: TipoSalida.fiado, cuentaId: cliente);
      await libro.registrarCobro(cliente, 500, medio: MedioPago.qr);
      final g = await libro.registrarVentaVarios({coca: 1});
      await libro.anularGrupo(g, 'me equivoqué de producto y de precio');
    });
    final lector = tester.ensureSemantics();
    Future<void> revisar() async {
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await abrir(
      tester,
      PantallaCobrar(
        totalCentavos: 850,
        anotar: () async => 'g',
        anotarQr: () async {},
        anular: (_) async {},
      ),
      chico: true,
    );
    // Se ve entero sin tener que bajar.
    expect(tester.getBottomLeft(llave('venta_qr')).dy, lessThanOrEqualTo(800));
    await revisar();

    await tester.pumpWidget(const SizedBox());
    await abrir(tester, const PantallaHistorial(), chico: true);
    await revisar();
    await buscar(tester, find.textContaining('y 1 más'));
    await tocar(tester, find.textContaining('y 1 más'));
    expect(find.byType(PantallaVentaHecha), findsOneWidget);
    await revisar();

    await tester.pumpWidget(const SizedBox());
    await abrir(tester, const PantallaCajaHoy(), chico: true);
    await buscar(tester, llave('ver_historial'));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox());
    await abrir(
      tester,
      PantallaCuenta(cuenta: CuentaVista(cliente, 'Cliente 1', false)),
      chico: true,
    );
    await revisar();

    // El aviso con «Me equivoqué» en Vender.
    await tester.pumpWidget(const SizedBox());
    await abrir(tester, const PantallaVender(), chico: true);
    await cobrarCoca(tester);
    expect(find.text('Cobraste Bs 13,00'), findsOneWidget);
    expect(find.text('En QR'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final boton = tester.getRect(llave('me_equivoque_qr'));
    expect(boton.height, greaterThanOrEqualTo(60));
    expect(boton.right, lessThanOrEqualTo(360));
    lector.dispose();
  });
}
