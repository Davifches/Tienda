// Pantalla «Productos»: buscar, agregar, precio nuevo (fila nueva), estado, favorito y conteo.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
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
    expect(find.text('Stock: sin contar'), findsOneWidget); // abrió el producto
    final n = await tester.runAsync(
      () => libro.buscarProductos('fideo').then((l) => l.length),
    );
    expect(n, 1);
  });

  testWidgets('cambiar precio: fila nueva, el anterior queda en el historial', (
    tester,
  ) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaProductos());
    await tester.tap(find.text('Arroz 1 kg'));
    await tester.pumpAndSettle();
    expect(find.text('Precio: Bs 10,00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cambiar_precio')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '11,5');
    await tester.tap(find.text('Listo'));
    await esperar(tester);
    expect(find.text('Precio: Bs 11,50'), findsOneWidget);
    final h = await tester.runAsync(
      () => libro.historialPrecios(arroz, esVenta: true),
    );
    expect(h, [1150, 1000]);
  });

  testWidgets('cambiar estado y marcar favorito', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaProductos());
    await tester.tap(find.text('Arroz 1 kg'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cambiar_estado')));
    await tester.pumpAndSettle();
    for (final e in [
      'Activo',
      'Inactivo',
      'Pendiente de verificar',
      'Descontinuado',
    ]) {
      expect(find.text(e), findsWidgets);
    }
    await tester.tap(find.text('Pendiente de verificar'));
    await esperar(tester);
    expect(find.text('Estado: Pendiente de verificar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('favorito')));
    await esperar(tester);
    final p = await tester.runAsync(
      () => libro.buscarProductos('arroz').then((l) => l.single),
    );
    expect(p!.estado, EstadoProducto.pendienteVerificar);
    expect(p.favorito, isTrue);
  });

  testWidgets('stock: «sin contar» hasta que se cuenta con «Conté»', (
    tester,
  ) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaProductos());
    await tester.tap(find.text('Arroz 1 kg'));
    await tester.pumpAndSettle();
    expect(find.text('Stock: sin contar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('conte')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '24');
    await tester.tap(find.text('Listo'));
    await esperar(tester);
    expect(find.text('Stock: 24'), findsOneWidget);
    expect(await tester.runAsync(() => libro.stock(arroz)), 24);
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
