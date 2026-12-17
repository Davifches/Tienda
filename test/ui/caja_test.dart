// Caja de hoy (017): conteo, diferencia y anular antes o después del conteo.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/caja_hoy.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = 1000;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = 1000;
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> abrir(
    WidgetTester tester, {
    Size tamano = const Size(1080, 2340),
    double pixel = 2.75,
    double escala = 1,
  }) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = pixel;
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora),
        ],
        child: MaterialApp(theme: temaTienda(), home: const PantallaCajaHoy()),
      ),
    );
    await tester.pumpAndSettle();
  }

  String caja(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('caja_esperada'))).data!;

  Future<int> movimientos() async {
    final n = await db.customSelect('SELECT count(*) AS n FROM movimientos').getSingle();
    return n.read<int>('n');
  }

  Future<void> anular(WidgetTester tester, String titulo, String motivo) async {
    final boton = find.descendant(
      of: find.ancestor(of: find.text(titulo), matching: find.byType(ListTile)),
      matching: find.text('Anular'),
    );
    await tester.scrollUntilVisible(boton, 200);
    await tester.pumpAndSettle();
    await tester.tap(boton);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), motivo);
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
  }

  testWidgets('si nunca contó, pide contar y no asume 0', (tester) async {
    await abrir(tester);
    expect(caja(tester), 'Todavía no contaste. No sé cuánto hay.');
    expect(find.text('Bs 0,00'), findsNothing);
    final antes = await tester.runAsync(movimientos);
    await tester.tap(find.byKey(const Key('abrir_caja')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escribir el total nomás'));
    await tester.pumpAndSettle();
    for (final t in ['1', '0', '0']) {
      await tester.ensureVisible(find.byKey(Key('tecla_$t')));
      await tester.tap(find.byKey(Key('tecla_$t')));
    }
    await tester.tap(find.byKey(const Key('anotar_conteo')));
    await tester.pumpAndSettle();
    expect(find.text('Caja abierta con Bs 100,00'), findsOneWidget);
    expect(caja(tester), 'Bs 100,00');
    expect(await tester.runAsync(movimientos), antes);
    quitarAviso(tester.element(find.byType(PantallaCajaHoy)));
  });

  testWidgets('muestra con cuánto empezó, lo que entró y salió, y lo que debería haber', (tester) async {
    await tester.runAsync(() async {
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 1300);
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
      ahora = 2000;
      await libro.registrarVentaVarios({p: 1});
      ahora = 3000;
      await libro.registrarGasto(300, nota: 'Luz');
      final cliente = await libro.crearCuenta('Cliente 1');
      await libro.registrarVentaVarios({p: 1}, tipo: TipoSalida.fiado, cuentaId: cliente);
    });
    await abrir(tester);
    expect(caja(tester), 'Bs 110,00');
    expect(tester.widget<Text>(find.byKey(const Key('empece'))).data, 'Bs 100,00');
    expect(tester.widget<Text>(find.byKey(const Key('vendi'))).data, '+ Bs 13,00');
    expect(tester.widget<Text>(find.byKey(const Key('gastos'))).data, '− Bs 3,00');
    await tester.scrollUntilVisible(
      find.text('No tocó el cajón (QR, fiado, casa)'),
      200,
    );
    expect(find.text('Fiado · Cliente 1 · 1 Coca'), findsOneWidget);
  });

  testWidgets('contar dice justo, falta o sobra, y no corrige a escondidas', (tester) async {
    await tester.runAsync(
      () => libro.registrarConteoCaja(5000, momento: MomentoCaja.abrir),
    );
    await abrir(tester);
    expect(caja(tester), 'Bs 50,00');

    Future<void> contar(List<String> teclas) async {
      final contar = find.byKey(const Key('contar_ahora'));
      await tester.scrollUntilVisible(contar, 200);
      await tester.ensureVisible(contar);
      await tester.pumpAndSettle();
      await tester.tap(contar);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Escribir el total nomás'));
      await tester.pumpAndSettle();
      for (final t in teclas) {
        await tester.ensureVisible(find.byKey(Key('tecla_$t')));
        await tester.tap(find.byKey(Key('tecla_$t')));
      }
      await tester.tap(find.byKey(const Key('anotar_conteo')));
      await tester.pumpAndSettle();
      quitarAviso(tester.element(find.byType(PantallaCajaHoy)));
      await tester.pump();
    }

    final antes = await tester.runAsync(movimientos);
    await contar(['5', '0']);
    expect(tester.widget<Text>(find.byKey(const Key('resultado_conteo'))).data, '¡Cuadra!');
    expect(await tester.runAsync(movimientos), antes);

    await contar(['4', '0']);
    expect(tester.widget<Text>(find.byKey(const Key('resultado_conteo'))).data, 'Faltan Bs 10,00');
    expect(caja(tester), 'Bs 40,00');
    expect(await tester.runAsync(movimientos), antes);

    await contar(['5', '0']);
    expect(tester.widget<Text>(find.byKey(const Key('resultado_conteo'))).data, 'Sobran Bs 10,00');
    expect(caja(tester), 'Bs 50,00');
    expect(await tester.runAsync(movimientos), antes);
    expect(find.textContaining('mal'), findsNothing);
    expect(find.textContaining('error'), findsNothing);
  });

  // Beta 2.3 (hallazgo 1): «Lo anotado» muestra solo lo de después del conteo. Lo de antes se anula
  // desde el historial, y ahí sigue avisando que hay que contar de nuevo.
  testWidgets('anular algo de antes del conteo (desde el historial) no cambia la caja y pide contar de nuevo', (tester) async {
    await tester.runAsync(() async {
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 1300);
      ahora = 1500;
      await libro.registrarVentaVarios({p: 1});
      ahora = 2000;
      await libro.registrarConteoCaja(10000);
      ahora = 2500;
    });
    await abrir(tester);
    expect(caja(tester), 'Bs 100,00');
    expect(find.text('Venta · 1 Coca'), findsNothing); // es de antes del conteo: no está en el tramo
    await tester.ensureVisible(find.byKey(const Key('ver_historial')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ver_historial')));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Coca').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('anular_venta')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'era de la casa');
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.text('Contá la plata de nuevo'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ahora_no')));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pop(); // volver del historial a la caja
    await tester.pumpAndSettle();
    expect(caja(tester), 'Bs 100,00');
  });

  testWidgets('anular algo posterior al conteo no avisa: la cuenta se corrige sola', (tester) async {
    await tester.runAsync(() async {
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 1300);
      await libro.registrarConteoCaja(10000);
      ahora = 2000;
      await libro.registrarVentaVarios({p: 1});
    });
    await abrir(tester);
    expect(caja(tester), 'Bs 113,00');
    await anular(tester, 'Venta · 1 Coca', 'no era');
    expect(find.text('Contá la plata de nuevo'), findsNothing);
    expect(find.text('Ahora no'), findsNothing);
    expect(caja(tester), 'Bs 100,00');
  });

  testWidgets('caja al 130 % en 360×800 no se corta', (tester) async {
    await abrir(tester, tamano: const Size(360, 800), pixel: 1, escala: 1.3);
    expect(find.text('Todavía no contaste. No sé cuánto hay.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
