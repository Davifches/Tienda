// Pantalla «Productos»: buscar, agregar, precio nuevo (fila nueva), estado, favorito y conteo.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/productos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  final ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
  late String arroz;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> abrir(WidgetTester tester, Widget pantalla) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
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

  // Deja que la base (asíncrona de verdad) termine antes de redibujar.
  Future<void> esperar(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> datos() async {
    arroz = await libro.crearProducto(
      'Arroz 1 kg',
      estado: EstadoProducto.activo,
    );
    await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1000);
    await libro.crearProducto('Azúcar 1 kg', estado: EstadoProducto.activo);
  }

  testWidgets('buscar sin tildes ni mayúsculas', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaProductos());
    expect(find.text('Arroz 1 kg'), findsOneWidget);
    expect(find.text('Azúcar 1 kg'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('buscar')), 'AZUCAR');
    await esperar(tester);
    expect(find.text('Arroz 1 kg'), findsNothing);
    expect(find.text('Azúcar 1 kg'), findsOneWidget);
  });

  testWidgets('agregar producto nuevo', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaProductos());
    await tester.tap(find.byKey(const Key('agregar_producto')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Fideo 400 g',
    );
    await tester.tap(find.text('Listo'));
    await esperar(tester);
    // Abrió la pantalla del producto: sin conteo dice «Sin contar», nunca 0.
    expect(tester.widget<Text>(find.byKey(const Key('stock'))).data, 'Sin contar');
    final n = await tester.runAsync(
      () => libro.buscarProductos('fideo').then((l) => l.length),
    );
    expect(n, 1);
    quitarAviso(tester.element(find.byType(MaterialApp)));
  });

  testWidgets('cambiar precio: fila nueva, el anterior queda en el historial', (
    tester,
  ) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaProductos());
    await tester.tap(find.text('Arroz 1 kg'));
    await esperar(tester);
    expect(find.text('Bs 10,00'), findsWidgets);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('mas_050')));
    }
    await tester.pump();
    expect(find.text('Guardar Bs 11,50'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guardar_precio')));
    await esperar(tester);
    expect(find.text('Este precio está bien'), findsOneWidget);
    final h = await tester.runAsync(
      () => libro.historialPrecios(arroz, esVenta: true),
    );
    expect(h, [1150, 1000]);
  });

  // La pantalla nueva del producto (016) no tiene botón para cambiar el estado:
  // «Ya no lo vendo» (Inactivo) vive en Repasar precios y se prueba en repaso_precios_test.
  testWidgets('marcar favorito desde el producto', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaProductos());
    await tester.tap(find.text('Arroz 1 kg'));
    await esperar(tester);
    expect(find.text('Ponerlo arriba'), findsOneWidget);
    await tester.tap(find.byKey(const Key('favorito')));
    await esperar(tester);
    expect(find.text('Está arriba'), findsOneWidget);
    final p = await tester.runAsync(
      () => libro.buscarProductos('arroz').then((l) => l.single),
    );
    expect(p!.estado, EstadoProducto.activo);
    expect(p.favorito, isTrue);
  });

  testWidgets('stock: «sin contar» hasta que se cuenta con «Contar»', (
    tester,
  ) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaProductos());
    await tester.tap(find.text('Arroz 1 kg'));
    await esperar(tester);
    expect(tester.widget<Text>(find.byKey(const Key('stock'))).data, 'Sin contar');
    await tester.ensureVisible(find.byKey(const Key('contar')));
    await tester.tap(find.byKey(const Key('contar')));
    await esperar(tester);
    for (final d in ['2', '4']) {
      await tester.tap(find.byKey(Key('cant_$d')));
    }
    await tester.tap(find.byKey(const Key('cant_listo')));
    await esperar(tester);
    await tester.tap(find.byKey(const Key('listo')));
    await esperar(tester);
    expect(tester.widget<Text>(find.byKey(const Key('stock'))).data, '24');
    expect(await tester.runAsync(() => libro.stock(arroz)), 24);
    quitarAviso(tester.element(find.byType(MaterialApp)));
  });

  testWidgets('accesibilidad: lista y producto', (tester) async {
    await tester.runAsync(datos);
    final handle = tester.ensureSemantics();
    await abrir(tester, const PantallaProductos());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await tester.tap(find.text('Arroz 1 kg'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
