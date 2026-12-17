// Pantallas de venta (015): 3 toques, quitar, búsqueda sin tilde, monto suelto, 340 y letra grande.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/gasto.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/piezas/foto_producto.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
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
        child: MaterialApp(theme: temaTienda(), home: pantalla),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<String> producto(
    String nombre,
    int? precio, {
    bool favorito = false,
    String? estante,
  }) async {
    final id = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    if (precio != null) await libro.nuevoPrecio(id, esVenta: true, centavos: precio);
    if (favorito) await libro.marcarFavorito(id, true);
    if (estante != null) await libro.ponerEstante(id, estante);
    return id;
  }

  testWidgets('venta en 3 toques: producto, Cobrar, billete', (tester) async {
    await tester.runAsync(() => producto('Coca', 1300, favorito: true));
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('billete_2000')));
    await tester.pumpAndSettle();
    expect(find.text('Dale de vuelto'), findsOneWidget);
    expect(find.text('Bs 7,00'), findsWidgets);
    final n = await tester.runAsync(
      () => db.customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'venta'").getSingle(),
    );
    expect(n!.read<int>('n'), 1);
  });

  testWidgets('quitar con − baja la cantidad y al final la saca', (tester) async {
    await tester.runAsync(() => producto('Coca', 1300, favorito: true));
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.tap(find.text('Coca'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.byTooltip('Quitar Coca'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 13,00');
    await tester.tap(find.byTooltip('Quitar Coca'));
    await tester.pump();
    expect(find.byTooltip('Quitar Coca'), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 0,00');
  });

  testWidgets('buscar limon encuentra Limón', (tester) async {
    await tester.runAsync(() => producto('Limón', 200, estante: 'Abarrotes'));
    await abrir(tester, const PantallaVender());
    await tester.tap(find.byKey(const Key('buscar')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo_buscar')), 'limon');
    await tester.pumpAndSettle();
    expect(find.text('Limón'), findsOneWidget);
  });

  testWidgets('monto suelto se suma y se fía', (tester) async {
    String cliente = '';
    await tester.runAsync(() async {
      cliente = await libro.crearCuenta('Cliente 1');
      await libro.registrarConteoCaja(5000);
      ahora += 5000;
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.byKey(const Key('ir_monto')));
    await tester.pumpAndSettle();
    for (final t in ['3', ',', '5', '0']) {
      await tester.tap(find.byKey(Key('tecla_$t')));
    }
    await tester.tap(find.byKey(const Key('agregar_suelto')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 3,50');
    await tester.tap(find.byKey(const Key('fiado')));
    await tester.pumpAndSettle();
    expect(find.text('Está bien, fiar'), findsOneWidget);
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    await tester.tap(find.byKey(const Key('esta_bien_fiar')));
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    await tester.tap(find.text('Cliente 1'));
    await tester.pumpAndSettle();
    final saldo = await tester.runAsync(() => libro.saldoCuenta(cliente));
    expect(saldo, 350);
    expect(await tester.runAsync(() => libro.cajaEsperada()), 5000);
  });

  testWidgets('cambiar de estante no vacía la venta', (tester) async {
    await tester.runAsync(() async {
      await producto('Coca', 1300, favorito: true, estante: 'Bebidas');
      await producto('Arroz', 500, estante: 'Abarrotes');
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ir_estantes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estante_Abarrotes')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 13,00');
    expect(find.text('Arroz'), findsOneWidget);
    await tester.tap(find.byKey(const Key('de_siempre')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('sin precio: Poner precio abre el teclado grande', (tester) async {
    await tester.runAsync(() => producto('Fideo', null, estante: 'Abarrotes'));
    await abrir(tester, const PantallaVender());
    await tester.tap(find.byKey(const Key('estante_Abarrotes')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Poner precio'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tecla_6')), findsOneWidget);
    for (final t in ['6', ',', '5', '0']) {
      await tester.tap(find.byKey(Key('tecla_$t')));
    }
    await tester.tap(find.byKey(const Key('guardar_precio')));
    await tester.pumpAndSettle();
    expect(find.text('Bs 6,50'), findsWidgets);
    expect(find.text('confirmado'), findsOneWidget);
  });

  testWidgets('gasté: teclado y motivo Luz', (tester) async {
    await abrir(tester, const PantallaGasto());
    await tester.tap(find.byKey(const Key('tecla_5')));
    await tester.tap(find.byKey(const Key('motivo_Luz')));
    await tester.pumpAndSettle();
    final fila = await tester.runAsync(
      () => db.customSelect("SELECT monto_centavos, nota FROM movimientos WHERE tipo = 'gasto'").getSingle(),
    );
    expect(fila!.read<int>('monto_centavos'), 500);
    expect(fila.read<String>('nota'), 'Luz');
  });

  testWidgets('340 productos: la grilla es builder y no revienta', (tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 340; i++) {
        final id = await libro.crearProducto(
          'P${i.toString().padLeft(3, '0')}',
          estado: EstadoProducto.activo,
        );
        await libro.ponerEstante(id, 'Otros');
      }
    });
    await abrir(tester, const PantallaVender());
    await tester.scrollUntilVisible(find.byKey(const Key('estante_Otros')), 200);
    await tester.ensureVisible(find.byKey(const Key('estante_Otros')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('estante_Otros')));
    await tester.pumpAndSettle();
    // Dos columnas que crecen con el nombre: ya no es una grilla de alto fijo.
    final lista = tester.widget<ListView>(find.byKey(const Key('lista_productos')));
    expect(lista.childrenDelegate, isA<SliverChildBuilderDelegate>());
    expect(find.byType(FotoProducto), findsWidgets);
    expect(tester.widgetList(find.byType(FotoProducto)).length, lessThan(40));
    final scroll = tester.state<ScrollableState>(
      find.descendant(of: find.byKey(const Key('lista_productos')), matching: find.byType(Scrollable)),
    );
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump();
    expect(find.text('P339'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('letra al 130 % en 360×800 no se corta', (tester) async {
    await tester.runAsync(() => producto('Coca', 1300, favorito: true));
    await abrir(
      tester,
      const PantallaInicio(),
      tamano: const Size(360, 800),
      pixel: 1,
      escala: 1.3,
    );
    expect(find.text('Vender'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await abrir(
      tester,
      const PantallaVender(),
      tamano: const Size(360, 800),
      pixel: 1,
      escala: 1.3,
    );
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ir_monto')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tecla_1')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    expect(find.text('Está bien, cobrar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto te paga?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
