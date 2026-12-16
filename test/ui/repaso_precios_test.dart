// Repasar precios: confirmar, dejar de vender, después, y seguir otro día.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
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

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    bool chico = false,
  }) async {
    tester.view.physicalSize = chico
        ? const Size(360, 800)
        : const Size(1080, 2340);
    tester.view.devicePixelRatio = chico ? 1 : 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora),
        ],
        child: MaterialApp(
          theme: temaTienda(),
          builder: chico
              ? (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child ?? const SizedBox.shrink(),
                )
              : null,
          home: pantalla,
        ),
      ),
    );
    await esperar(tester);
  }

  Future<String> pendiente(String nombre, int centavos) async {
    final id = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    await libro.nuevoPrecio(
      id,
      esVenta: true,
      centavos: centavos,
      usuario: Usuario.importacion,
    );
    await libro.ponerEstante(id, 'Abarrotes');
    return id;
  }

  Future<void> dos() async {
    await pendiente('Arroz', 1000);
    await pendiente('Fideo', 650);
  }

  Future<ProductoVista> ficha(String id) async =>
      (await libro.buscarProductos(
        '',
        estados: EstadoProducto.values.toSet(),
      )).firstWhere((p) => p.id == id);

  testWidgets('Sí, está bien guarda el mismo precio a nombre de la abuela', (
    tester,
  ) async {
    late String arroz;
    await tester.runAsync(() async {
      arroz = await pendiente('Arroz', 1000);
      await pendiente('Fideo', 650);
    });
    await abrir(tester, const PantallaRepaso());
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.textContaining('Abarrotes:'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('si_esta_bien')));
    await tester.tap(find.byKey(const Key('si_esta_bien')));
    await esperar(tester);

    expect(find.text('Fideo'), findsOneWidget);
    expect(find.text('Arroz'), findsNothing);
    final fila = await tester.runAsync(
      () => db
          .customSelect(
            'SELECT usuario, centavos, fuente FROM precios WHERE producto_id = ? '
            "AND tipo = 'venta' ORDER BY rowid DESC LIMIT 1",
            variables: [Variable.withString(arroz)],
          )
          .getSingle(),
    );
    expect(fila!.read<String>('usuario'), 'abuela');
    expect(fila.read<int>('centavos'), 1000);
    expect(fila.read<String?>('fuente'), 'confirmado por la abuela');
    final vista = await tester.runAsync(() => ficha(arroz));
    expect(vista!.precioConfirmado, isTrue);
    expect(vista.precioVenta, 1000);
    expect(find.textContaining('Abarrotes: 1 de 2 listos'), findsOneWidget);
  });

  testWidgets('Ya no lo vendo lo deja inactivo y Deshacer vuelve al estado anterior', (
    tester,
  ) async {
    late String arroz;
    await tester.runAsync(() async {
      arroz = await pendiente('Arroz', 1000);
      await pendiente('Fideo', 650);
    });
    await abrir(tester, const PantallaRepaso());
    await tester.ensureVisible(find.byKey(const Key('ya_no_vendo')));
    await tester.tap(find.byKey(const Key('ya_no_vendo')));
    await esperar(tester);

    expect(find.text('«Arroz» ya no lo vendés.'), findsOneWidget);
    expect(find.text('Fideo'), findsOneWidget);
    var vista = await tester.runAsync(() => ficha(arroz));
    expect(vista!.estado, EstadoProducto.inactivo);
    expect(
      await tester.runAsync(() => libro.historialPrecios(arroz, esVenta: true)),
      [1000],
    );

    await tester.tap(find.byKey(const Key('deshacer')));
    await esperar(tester);
    expect(find.text('Arroz'), findsOneWidget);
    vista = await tester.runAsync(() => ficha(arroz));
    expect(vista!.estado, EstadoProducto.activo);
  });

  testWidgets('Después no guarda, lo manda al final, y se puede seguir otro día', (
    tester,
  ) async {
    late String arroz;
    late String fideo;
    await tester.runAsync(() async {
      arroz = await pendiente('Arroz', 1000);
      fideo = await pendiente('Fideo', 650);
    });
    await abrir(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PantallaRepaso()),
            ),
            child: const Text('Abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Abrir'));
    await esperar(tester);
    expect(find.text('Arroz'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('despues')));
    await tester.tap(find.byKey(const Key('despues')));
    await tester.pump();
    expect(find.text('Fideo'), findsOneWidget);
    expect(find.text('No anoté nada.'), findsOneWidget);
    expect(
      await tester.runAsync(() => libro.historialPrecios(arroz, esVenta: true)),
      [1000],
    );
    var vista = await tester.runAsync(() => ficha(arroz));
    expect(vista!.precioConfirmado, isFalse);
    expect(vista.estado, EstadoProducto.activo);

    await tester.tap(find.byKey(const Key('despues')));
    await tester.pump();
    expect(find.text('Arroz'), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abrir'));
    await esperar(tester);
    expect(find.text('Arroz'), findsOneWidget);
    expect(
      await tester.runAsync(() => libro.historialPrecios(arroz, esVenta: true)),
      [1000],
    );
    expect(
      await tester.runAsync(() => libro.historialPrecios(fideo, esVenta: true)),
      [650],
    );
    vista = await tester.runAsync(() => ficha(fideo));
    expect(vista!.precioConfirmado, isFalse);
  });

  testWidgets('sin precio no confirma uno inventado: pide ponerlo', (
    tester,
  ) async {
    late String id;
    await tester.runAsync(() async {
      id = await libro.crearProducto('Sal', estado: EstadoProducto.activo);
    });
    await abrir(tester, const PantallaRepaso());
    // El cartelito y el botón dicen «Poner precio»; lo que no puede haber es «Sí, está bien».
    expect(find.byKey(const Key('poner_precio')), findsOneWidget);
    expect(find.text('Sí, está bien'), findsNothing);
    await tester.tap(find.byKey(const Key('poner_precio')));
    await esperar(tester);
    expect(find.text('− 0,50'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    expect(await tester.runAsync(() => libro.precioActual(id, esVenta: true)), isNull);
  });

  testWidgets('letra al 130 % en 360×800, sin cortes', (tester) async {
    await tester.runAsync(dos);
    await abrir(tester, const PantallaRepaso(), chico: true);
    await tester.scrollUntilVisible(find.byKey(const Key('despues')), 400);
    await tester.scrollUntilVisible(find.byKey(const Key('ya_no_vendo')), 200);
    expect(find.text('Sí, está bien'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
