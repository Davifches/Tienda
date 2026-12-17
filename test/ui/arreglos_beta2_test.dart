// Arreglos de la revisión beta 2: Inicio, anular en Caja, estado del producto, stock negativo.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/caja_hoy.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/mercaderia.dart';
import 'package:tienda/ui/producto.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/repaso.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  final ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> esperar(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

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
    await esperar(tester);
  }

  testWidgets('Inicio abre Llegó mercadería y Repasar precios', (tester) async {
    await abrir(tester, const PantallaInicio());
    await tester.ensureVisible(find.byKey(const Key('ir_mercaderia')));
    await tester.tap(find.byKey(const Key('ir_mercaderia')));
    await esperar(tester);
    expect(find.byType(PantallaMercaderia), findsOneWidget);
    expect(find.textContaining('Falta Pantalla'), findsNothing);
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    await tester.ensureVisible(find.byKey(const Key('ir_repaso')));
    await tester.tap(find.byKey(const Key('ir_repaso')));
    await esperar(tester);
    expect(find.byType(PantallaRepaso), findsOneWidget);
    expect(find.textContaining('Falta Pantalla'), findsNothing);
  });

  testWidgets('Caja: anular un renglón de una venta anula la venta entera', (
    tester,
  ) async {
    final a = await tester.runAsync(
      () => libro.crearProducto('Arroz', estado: EstadoProducto.activo),
    );
    final b = await tester.runAsync(
      () => libro.crearProducto('Fideo', estado: EstadoProducto.activo),
    );
    await tester.runAsync(() async {
      await libro.nuevoPrecio(
        a!,
        esVenta: true,
        centavos: 1000,
        usuario: Usuario.abuela,
      );
      await libro.nuevoPrecio(
        b!,
        esVenta: true,
        centavos: 500,
        usuario: Usuario.abuela,
      );
      await libro.registrarVentaVarios({a: 1, b: 1});
    });
    await abrir(tester, const PantallaCajaHoy());
    final botones = find.text('Anular');
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000)); // la lista está más abajo
    await tester.pumpAndSettle();
    expect(botones, findsNWidgets(2));
    await tester.ensureVisible(botones.first);
    await tester.tap(botones.first);
    await tester.pumpAndSettle();
    expect(find.textContaining('venta entera'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'me equivoqué');
    await tester.tap(find.text('Listo'));
    await esperar(tester);
    expect(find.text('Anular'), findsNothing);
    final vivos = await tester.runAsync(
      () => db
          .customSelect('SELECT count(*) AS n FROM movimientos_vigentes')
          .getSingle(),
    );
    expect(vivos!.read<int>('n'), 0);
  });

  testWidgets('Caja: anular algo ya anulado avisa y no revienta', (
    tester,
  ) async {
    await tester.runAsync(() => libro.registrarGasto(300, nota: 'bolsas'));
    await abrir(tester, const PantallaCajaHoy());
    // Otro camino anula el gasto antes de que ella confirme.
    final id = (await tester.runAsync(
      () => libro.movimientosEntre(0, ahora + 1),
    ))!.first.id;
    await tester.ensureVisible(find.text('Anular'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Anular'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => libro.anular(id, 'ya'));
    await tester.enterText(find.byType(TextField), 'de nuevo');
    await tester.tap(find.text('Listo'));
    await esperar(tester);
    expect(find.text('Eso ya está anulado.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Producto: Ya no lo vendo / Volver a vender cambian el estado', (
    tester,
  ) async {
    final id = await tester.runAsync(
      () => libro.crearProducto('Arroz', estado: EstadoProducto.activo),
    );
    await abrir(tester, PantallaProducto(id: id!));
    expect(find.byKey(const Key('volver_a_vender')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('ya_no_lo_vendo')));
    await tester.tap(find.byKey(const Key('ya_no_lo_vendo')));
    await esperar(tester);
    expect(find.byKey(const Key('ya_no_lo_vendo')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('volver_a_vender')));
    await tester.tap(find.byKey(const Key('volver_a_vender')));
    await esperar(tester);
    expect(find.byKey(const Key('ya_no_lo_vendo')), findsOneWidget);
    final todos = await tester.runAsync(
      () => libro.buscarProductos('', estados: EstadoProducto.values.toSet()),
    );
    expect(todos!.single.estado, EstadoProducto.activo);
  });

  testWidgets(
    'Producto pendiente de verificar no muestra los botones de estado',
    (tester) async {
      final id = await tester.runAsync(() => libro.crearProducto('Sal'));
      await abrir(tester, PantallaProducto(id: id!));
      expect(find.byKey(const Key('ya_no_lo_vendo')), findsNothing);
      expect(find.byKey(const Key('volver_a_vender')), findsNothing);
    },
  );

  testWidgets('Producto con stock negativo dice Revisar', (tester) async {
    final id = await tester.runAsync(
      () => libro.crearProducto('Arroz', estado: EstadoProducto.activo),
    );
    await tester.runAsync(() async {
      await libro.registrarConteo(id!, 1);
      await libro.nuevoPrecio(
        id,
        esVenta: true,
        centavos: 1000,
        usuario: Usuario.abuela,
      );
      await Libro(db, reloj: () => ahora + 5000).registrarVentaVarios({id: 3});
    });
    await abrir(tester, PantallaProducto(id: id!));
    expect(tester.widget<Text>(find.byKey(const Key('stock'))).data, 'Contá de nuevo');
  });
}
