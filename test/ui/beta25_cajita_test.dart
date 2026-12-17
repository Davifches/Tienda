// Cajita al cobrar y vuelto con lo que hay en la caja (036). Datos inventados.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/dinero/cajon.dart';
import 'package:tienda/ui/cobrar.dart';
import 'package:tienda/ui/piezas/aviso_caja.dart';
import 'package:tienda/ui/piezas/cajita.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';
import 'package:tienda/ui/venta_guardada.dart';

void main() {
  String cant(WidgetTester tester, int d) =>
      tester.widget<Text>(find.byKey(Key('cajita_$d'))).data!;

  Future<void> poner(
    WidgetTester tester,
    Widget home, {
    Size tamano = const Size(400, 900),
    double escala = 1,
    bool sinAnimacion = false,
    bool quieto = true,
  }) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: temaTienda(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: sinAnimacion),
          child: child!,
        ),
        home: home,
      ),
    );
    if (quieto) await tester.pumpAndSettle();
  }

  group('avisoDeCaja', () {
    test('poca plata gana; si no, poco cambio; si no, nada', () {
      expect(
        avisoDeCaja(3200, Cajon({1000: 3, 200: 1})),
        'Queda poca plata en la caja: Bs 32.',
      );
      expect(
        avisoDeCaja(21200, Cajon({20000: 1, 1000: 1, 200: 1})),
        'Te queda poco cambio: Bs 12 en monedas y billetes de 10. Conseguí cambio.',
      );
      expect(avisoDeCaja(3000, null), 'Queda poca plata en la caja: Bs 30.');
      expect(
        avisoDeCaja(null, Cajon({1000: 1, 200: 1})),
        'Te queda poco cambio: Bs 12 en monedas y billetes de 10. Conseguí cambio.',
      );
      // Por debajo, no igual. Los centavos no se tiran.
      expect(avisoDeCaja(15000, Cajon({10000: 1, 1000: 5})), isNull);
      expect(
        avisoDeCaja(5000, Cajon({5000: 1})),
        'Te queda poco cambio: Bs 0 en monedas y billetes de 10. Conseguí cambio.',
      );
      expect(avisoDeCaja(null, null), isNull);
      expect(
        avisoDeCaja(1999, null),
        'Queda poca plata en la caja: Bs 19,99.',
      );
    });

    testWidgets('el cartel dice las palabras y tiene ícono', (tester) async {
      await poner(
        tester,
        const Scaffold(
          body: AvisoCaja(
            texto: 'Queda poca plata en la caja: Bs 32.',
          ),
        ),
      );
      expect(find.text('Queda poca plata en la caja: Bs 32.'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    });
  });

  group('Cajita', () {
    testWidgets('caja NULL: la frase, y ningún número inventado', (tester) async {
      final lector = tester.ensureSemantics();
      await poner(tester, const Scaffold(body: Cajita(cajon: null)));
      expect(
        find.text('Contá la caja por billetes y te digo con qué dar el vuelto.'),
        findsOneWidget,
      );
      expect(find.textContaining('Bs'), findsNothing);
      expect(find.textContaining('×'), findsNothing);
      expect(
        find.bySemanticsLabel(
          'Contá la caja por billetes y te digo con qué dar el vuelto.',
        ),
        findsOneWidget,
      );
      lector.dispose();
    });

    testWidgets('la chica abre la grande', (tester) async {
      final caja = Cajon({5000: 1, 2000: 2});
      await poner(tester, Scaffold(body: CajitaChica(cajon: caja)));
      expect(find.textContaining('Tu caja: Bs 90'), findsOneWidget);
      expect(find.textContaining('1 de 50'), findsOneWidget);
      expect(tester.getSize(find.byType(CajitaChica)).height, greaterThanOrEqualTo(56));
      await tester.tap(find.byType(CajitaChica));
      await tester.pumpAndSettle();
      expect(find.text('En tu caja hay más o menos Bs 90'), findsOneWidget);
      expect(cant(tester, 5000), '×1');
      expect(cant(tester, 2000), '×2');
      expect(cant(tester, 10000), '×0');
      await tester.tap(find.byKey(const Key('cajita_listo')));
      await tester.pumpAndSettle();
      expect(find.text('En tu caja hay más o menos Bs 90'), findsNothing);
    });

    testWidgets('la animación cambia el número y termina sola', (tester) async {
      await poner(
        tester,
        Scaffold(
          body: Cajita(
            cajon: Cajon({2000: 1}),
            entra: const {10000: 1},
            sale: const {2000: 1},
          ),
        ),
        quieto: false,
      );
      expect(cant(tester, 2000), '×1');
      expect(cant(tester, 10000), '×0');
      expect(find.text('En tu caja hay más o menos Bs 20'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 700));
      expect(cant(tester, 2000), '×1');
      expect(cant(tester, 10000), '×1');
      expect(find.text('En tu caja hay más o menos Bs 120'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(cant(tester, 2000), '×0');
      expect(cant(tester, 10000), '×1');
      expect(find.text('En tu caja hay más o menos Bs 100'), findsOneWidget);
      final lector = tester.ensureSemantics();
      expect(find.bySemanticsLabel(RegExp('1 de 100')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Lo demás está en cero')), findsOneWidget);
      lector.dispose();
    });

    testWidgets('sin animación muestra el resultado y no traba el botón', (
      tester,
    ) async {
      var toques = 0;
      await poner(
        tester,
        Scaffold(
          body: Column(
            children: [
              Cajita(
                cajon: Cajon({1000: 2}),
                entra: const {2000: 1},
                sale: const {1000: 1},
              ),
              FilledButton(
                onPressed: () => toques++,
                child: const Text('Seguir'),
              ),
            ],
          ),
        ),
        sinAnimacion: true,
        quieto: false,
      );
      await tester.pump();
      expect(cant(tester, 2000), '×1');
      expect(cant(tester, 1000), '×1');
      await tester.tap(find.text('Seguir'));
      await tester.pump();
      expect(toques, 1);
      await tester.pumpAndSettle();
      expect(toques, 1);
    });
  });

  group('Cobrar y vuelto', () {
    testWidgets('las fichas salen de la caja y sin 50 no promete un 50', (
      tester,
    ) async {
      await poner(
        tester,
        PantallaVuelto(
          totalCentavos: 5300,
          pagoCentavos: 10000,
          cajon: Cajon({2000: 2, 500: 1, 200: 1}),
          alAnular: () async {},
          alCambiarPago: (_) async {},
        ),
      );
      expect(find.text('Dale de tu caja'), findsOneWidget);
      expect(find.text('Por ejemplo'), findsNothing);
      expect(find.byKey(const Key('vuelto_2000_0')), findsOneWidget);
      expect(find.byKey(const Key('vuelto_2000_1')), findsOneWidget);
      expect(find.byKey(const Key('vuelto_500_0')), findsOneWidget);
      expect(find.byKey(const Key('vuelto_200_0')), findsOneWidget);
      expect(find.byKey(const Key('vuelto_5000_0')), findsNothing);
      expect(find.textContaining('le doy Bs 50'), findsNothing);
      expect(tester.widget<Text>(find.byKey(const Key('monto_vuelto'))).data, 'Bs 47,00');
    });

    testWidgets('sin el billete: lo dice, y la idea grande se puede tocar', (
      tester,
    ) async {
      var anotado = 0;
      await poner(
        tester,
        PantallaVuelto(
          totalCentavos: 5300,
          pagoCentavos: 10000,
          cajon: Cajon({5000: 1}),
          alAnular: () async {},
          alCambiarPago: (n) async => anotado = n,
        ),
      );
      expect(find.text('En tu caja no hay ese cambio justo'), findsOneWidget);
      expect(find.text('Por ejemplo'), findsNothing);
      expect(find.byKey(const Key('vuelto_2000_0')), findsNothing);
      expect(find.text('Me dio Bs 3 más: le doy Bs 50'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('me_dio_mas_300'))).height,
        greaterThanOrEqualTo(60),
      );
      final idea = tester.getTopLeft(find.byKey(const Key('me_dio_mas_300')));
      final caja = tester.getTopLeft(find.byType(Cajita));
      expect(idea.dy, lessThan(caja.dy));
      await tester.tap(find.byKey(const Key('me_dio_mas_300')));
      await tester.pumpAndSettle();
      expect(anotado, 10300);
      expect(tester.widget<Text>(find.byKey(const Key('monto_vuelto'))).data, 'Bs 50,00');
      expect(find.text('Dale de tu caja'), findsOneWidget);
      expect(find.byKey(const Key('vuelto_5000_0')), findsOneWidget);
      expect(find.text('En tu caja no hay ese cambio justo'), findsNothing);
    });

    testWidgets('caja NULL: como antes', (tester) async {
      await poner(
        tester,
        PantallaVuelto(
          totalCentavos: 5300,
          pagoCentavos: 10000,
          alAnular: () async {},
          alCambiarPago: (_) async {},
        ),
      );
      expect(find.text('Por ejemplo'), findsOneWidget);
      expect(find.text('Dale de tu caja'), findsNothing);
      expect(find.text('En tu caja no hay ese cambio justo'), findsNothing);
      expect(find.byKey(const Key('vuelto_2000_0')), findsOneWidget);
      expect(find.byKey(const Key('vuelto_2000_1')), findsOneWidget);
      expect(find.byKey(const Key('vuelto_500_0')), findsOneWidget);
      expect(find.byKey(const Key('vuelto_200_0')), findsOneWidget);
      expect(find.text('Me dio Bs 3 más: le doy Bs 50'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('monto_vuelto'))).data, 'Bs 47,00');
    });

    testWidgets('si el vuelto no es de 0,10, solo el monto', (tester) async {
      await poner(
        tester,
        PantallaVuelto(
          totalCentavos: 1305,
          pagoCentavos: 2000,
          cajon: Cajon({5000: 2, 1000: 2}),
          alAnular: () async {},
        ),
      );
      expect(find.text('Bs 6,95'), findsWidgets);
      expect(find.text('Por ejemplo'), findsNothing);
      expect(find.text('Dale de tu caja'), findsNothing);
      expect(find.text('En tu caja no hay ese cambio justo'), findsNothing);
    });

    testWidgets('sin cambio justo se puede tocar igual', (tester) async {
      var veces = 0;
      await poner(
        tester,
        PantallaCobrar(
          totalCentavos: 5300,
          cajon: Cajon({5000: 1}),
          anotar: () async {
            veces += 1;
            return 'g';
          },
          anular: (_) async {},
        ),
      );
      expect(find.textContaining('sin cambio justo'), findsWidgets);
      expect(find.byIcon(Icons.warning_amber_rounded), findsWidgets);
      await tester.tap(find.byKey(const Key('billete_10000')));
      await tester.pumpAndSettle();
      expect(veces, 1);
      expect(find.text('En tu caja no hay ese cambio justo'), findsOneWidget);
    });

    testWidgets('Venta en QR se ve sin bajar en 360×800', (tester) async {
      await poner(
        tester,
        PantallaCobrar(
          totalCentavos: 850,
          anotar: () async => 'g',
          anotarQr: () async {},
          anular: (_) async {},
        ),
        tamano: const Size(360, 800),
        escala: 1.3,
      );
      expect(tester.getBottomLeft(find.byKey(const Key('venta_qr'))).dy, lessThanOrEqualTo(800));
      expect(tester.takeException(), isNull);
    });

    testWidgets('el aviso de caja baja entra en una pantalla alta', (tester) async {
      await poner(
        tester,
        PantallaCobrar(
          totalCentavos: 1300,
          cajon: Cajon({1000: 3, 200: 1}),
          anotar: () async => 'g',
          anotarQr: () async {},
          anular: (_) async {},
        ),
        tamano: const Size(400, 1600),
      );
      expect(find.text('Queda poca plata en la caja: Bs 32.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('en 360×800 el aviso no tapa el QR', (tester) async {
      await poner(
        tester,
        PantallaCobrar(
          totalCentavos: 850,
          cajon: Cajon({1000: 3, 200: 1}),
          anotar: () async => 'g',
          anotarQr: () async {},
          anular: (_) async {},
        ),
        tamano: const Size(360, 800),
        escala: 1.3,
      );
      await tester.scrollUntilVisible(find.byKey(const Key('venta_qr')), 200);
      await tester.pumpAndSettle();
      final qr = tester.getRect(find.byKey(const Key('venta_qr')));
      final aviso = find.byKey(const Key('aviso_caja'));
      if (aviso.evaluate().isNotEmpty) {
        expect(tester.getRect(aviso).overlaps(qr), isFalse);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('letra al 200 % en 360×800: nada se corta ni desborda', (
      tester,
    ) async {
      await poner(
        tester,
        PantallaCobrar(
          totalCentavos: 850,
          cajon: Cajon({2000: 2, 500: 1, 200: 1, 10000: 1}),
          anotar: () async => 'g',
          anotarQr: () async {},
          anular: (_) async {},
        ),
        tamano: const Size(360, 800),
        escala: 2,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byKey(const Key('cajita_chica'))).right, lessThanOrEqualTo(360));
      await tester.scrollUntilVisible(
        find.byKey(const Key('venta_qr')),
        200,
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(const Key('venta_qr'))).right, lessThanOrEqualTo(360));
      expect(tester.getSize(find.byKey(const Key('venta_qr'))).height, greaterThanOrEqualTo(60));
      expect(tester.takeException(), isNull);

      await poner(
        tester,
        PantallaVuelto(
          totalCentavos: 5300,
          pagoCentavos: 10000,
          cajon: Cajon({5000: 1}),
          alAnular: () async {},
          alCambiarPago: (_) async {},
        ),
        tamano: const Size(360, 800),
        escala: 2,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byKey(const Key('monto_vuelto'))).right, lessThanOrEqualTo(360));
      expect(tester.getRect(find.byKey(const Key('siguiente_venta'))).right, lessThanOrEqualTo(360));
      expect(
        tester.getSize(find.byKey(const Key('siguiente_venta'))).height,
        greaterThanOrEqualTo(60),
      );
      expect(
        tester.getSize(find.byKey(const Key('me_equivoque'))).height,
        greaterThanOrEqualTo(60),
      );
      await tester.ensureVisible(find.byKey(const Key('me_dio_mas_300')));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(const Key('me_dio_mas_300'))).right, lessThanOrEqualTo(360));
      expect(
        tester.getSize(find.byKey(const Key('me_dio_mas_300'))).height,
        greaterThanOrEqualTo(60),
      );
      expect(tester.getRect(find.byType(Cajita)).right, lessThanOrEqualTo(360));
      expect(tester.getRect(find.byType(Cajita)).left, greaterThanOrEqualTo(0));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Vender lee la caja y, si no se sabe, sigue como antes', (tester) async {
    late BaseDatos db;
    late Libro libro;
    var ahora = DateTime(2026, 12, 17, 12).millisecondsSinceEpoch;
    db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    libro = Libro(db, reloj: () => ahora++);

    Future<void> vender(Widget pantalla) async {
      tester.view.physicalSize = const Size(400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            baseDatosProvider.overrideWithValue(db),
            relojProvider.overrideWithValue(() => ahora++),
            almacenVentaProvider.overrideWithValue(AlmacenVentaMemoria()),
          ],
          child: MaterialApp(theme: temaTienda(), home: pantalla),
        ),
      );
      await tester.pumpAndSettle();
    }

    await tester.runAsync(() async {
      await libro.registrarConteoCaja(4700, billetes: {2000: 2, 500: 1, 200: 1});
      final id = await libro.crearProducto('Combo', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(id, esVenta: true, centavos: 5300);
      await libro.marcarFavorito(id, true);
    });
    await vender(const PantallaVender());
    await tester.tap(find.text('Combo'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('cobrar_cuenta')));
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tu caja: Bs 47'), findsOneWidget);
    expect(find.textContaining('vuelto Bs 47'), findsOneWidget);
    expect(find.textContaining('sin cambio justo'), findsWidgets);
    await tester.ensureVisible(find.byKey(const Key('billete_10000')));
    await tester.tap(find.byKey(const Key('billete_10000')));
    await tester.pumpAndSettle();
    expect(find.text('Dale de tu caja'), findsOneWidget);
    expect(find.byKey(const Key('vuelto_5000_0')), findsNothing);
    expect(find.byKey(const Key('vuelto_2000_0')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('monto_vuelto'))).data, 'Bs 47,00');
  });
}
