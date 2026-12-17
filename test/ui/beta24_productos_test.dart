// Lista con foto, nombre visible y letra al 200 % en 360×800.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/piezas/estilo.dart';
import 'package:tienda/ui/piezas/foto_producto.dart';
import 'package:tienda/ui/piezas/nombre_visible.dart';
import 'package:tienda/ui/productos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  test('nombreVisible limpia las formas que hay en el catálogo', () {
    expect(nombreVisible('Surtidito (nombre por confirmar) 130 g'), 'Surtidito 130 g');
    expect(nombreVisible('Agua Blitz (por confirmar) 3 L'), 'Agua Blitz 3 L');
    expect(nombreVisible('Garapiñado (¿refresco?)'), 'Garapiñado');
    expect(nombreVisible('Crema "Z" (nombre por confirmar)'), 'Crema "Z"');
    expect(nombreVisible('Leche (1 L)'), 'Leche (1 L)');
    expect(nombreVisible('(por confirmar)'), '(por confirmar)');
  });

  test('nombreVisible solo saca la duda', () {
    expect(nombreVisible('Inca Kola (2 L)'), 'Inca Kola (2 L)');
    expect(nombreVisible('Inca Kola (por confirmar)'), 'Inca Kola');
    expect(nombreVisible('Inca Kola (POR CONFIRMAR)'), 'Inca Kola');
    expect(nombreVisible('Inca Kola (¿refresco?)'), 'Inca Kola');
    expect(nombreVisible('Inca Kola (2 L) (por confirmar)'), 'Inca Kola (2 L)');
    expect(
      nombreVisible('Inca Kola (¿refresco?) (por confirmar)'),
      'Inca Kola',
    );
    expect(
      nombreVisible('Inca (por confirmar) Kola'),
      'Inca Kola',
    );
    expect(nombreVisible('Pack (ver ¿precio?)'), 'Pack');
  });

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
    bool grande = false,
  }) async {
    tester.view.physicalSize = grande
        ? const Size(360, 800)
        : const Size(1080, 2340);
    tester.view.devicePixelRatio = grande ? 1 : 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora),
        ],
        child: MaterialApp(
          theme: temaTienda(),
          builder: grande
              ? (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(2)),
                  child: child ?? const SizedBox.shrink(),
                )
              : null,
          home: pantalla,
        ),
      ),
    );
    await esperar(tester);
  }

  testWidgets('la fila trae foto, precio, estado y la estrella a la derecha', (
    tester,
  ) async {
    late String agua;
    await tester.runAsync(() async {
      agua = await libro.crearProducto(
        'Agua',
        estado: EstadoProducto.inactivo,
      );
      await libro.nuevoPrecio(agua, esVenta: true, centavos: 500);
      await libro.crearProducto(
        'Beta (2 L) (por confirmar)',
        estado: EstadoProducto.activo,
      );
      for (var i = 0; i < 30; i++) {
        await libro.crearProducto(
          'Producto ${i.toString().padLeft(2, '0')}',
          estado: EstadoProducto.activo,
        );
      }
    });
    await abrir(tester, const PantallaProductos());

    expect(find.text('Agua'), findsOneWidget);
    expect(find.text('Beta (2 L)'), findsOneWidget);
    expect(find.textContaining('por confirmar'), findsNothing);
    expect(find.text('Bs 5,00'), findsOneWidget);
    expect(find.text('Por ahora no lo vendo'), findsOneWidget);
    expect(find.text('Lo vendo'), findsNothing);
    expect(find.text('Ahora no'), findsNothing);
    expect(find.byType(FotoProducto).evaluate().length, lessThan(20));
    expect(
      tester.widget<ListView>(find.byType(ListView)).childrenDelegate,
      isA<SliverChildBuilderDelegate>(),
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Estilo.fondo,
    );
    expect(
      tester
          .widget<Material>(
            find.ancestor(
              of: find.text('Productos'),
              matching: find.byType(Material),
            ).first,
          )
          .color,
      Estilo.azul,
    );

    final nombre = tester.getCenter(find.text('Agua'));
    final foto = tester.getCenter(find.byType(FotoProducto).first);
    final estrella = tester.getCenter(find.byKey(Key('estrella_$agua')));
    expect(foto.dx, lessThan(nombre.dx));
    expect(estrella.dx, greaterThan(nombre.dx));

    await tester.tap(find.byKey(Key('estrella_$agua')));
    await esperar(tester);
    final guardado = await tester.runAsync(
      () => libro.buscarProductos('agua').then((l) => l.single),
    );
    expect(guardado!.favorito, isTrue);
    expect(guardado.nombre, 'Agua');

    final crudo = await tester.runAsync(
      () => libro.buscarProductos('beta').then((l) => l.single),
    );
    expect(crudo!.nombre, 'Beta (2 L) (por confirmar)');
  });

  testWidgets('la ficha pide revisar el nombre y no fusiona', (tester) async {
    late String dudoso;
    late String otro;
    await tester.runAsync(() async {
      dudoso = await libro.crearProducto(
        'Inca Kola (por confirmar)',
        estado: EstadoProducto.activo,
      );
      otro = await libro.crearProducto(
        'Inca Kola (¿refresco?)',
        estado: EstadoProducto.activo,
      );
    });
    await abrir(tester, const PantallaProductos());
    expect(find.text('Inca Kola'), findsNWidgets(2));
    expect(find.textContaining('¿refresco?'), findsNothing);

    await tester.tap(find.byKey(Key('estrella_$dudoso')));
    await esperar(tester);
    await tester.tap(find.text('Inca Kola').first);
    await esperar(tester);

    expect(find.text('Falta revisar el nombre'), findsOneWidget);
    expect(find.text('Corregir el nombre'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(const Key('nombre'))).controller!.text,
      'Inca Kola (por confirmar)',
    );
    await tester.enterText(find.byKey(const Key('nombre')), 'Inca Kola 3 L');
    await tester.tap(find.text('Corregir el nombre'));
    await esperar(tester);
    expect(find.text('Falta revisar el nombre'), findsNothing);
    expect(find.text('Guardar nombre'), findsOneWidget);

    final nombres = await tester.runAsync(
      () => libro.buscarProductos('inca').then(
        (l) => l.map((p) => p.nombre).toList()..sort(),
      ),
    );
    expect(nombres, ['Inca Kola (¿refresco?)', 'Inca Kola 3 L']);
    expect(otro, isNotEmpty);
  });

  testWidgets('letra al 200 % en 360×800 no se corta', (tester) async {
    late String id;
    await tester.runAsync(() async {
      id = await libro.crearProducto(
        'Gaseosa cola retornable de dos litros (2 L) (¿refresco?)',
        estado: EstadoProducto.inactivo,
      );
      await libro.nuevoPrecio(id, esVenta: true, centavos: 1300);
    });
    await abrir(tester, const PantallaProductos(), grande: true);
    expect(
      find.text('Gaseosa cola retornable de dos litros (2 L)'),
      findsOneWidget,
    );
    expect(find.text('Por ahora no lo vendo'), findsOneWidget);
    expect(find.textContaining('¿refresco?'), findsNothing);
    final boton = tester.getRect(find.byKey(const Key('agregar_producto')));
    expect(boton.left, greaterThanOrEqualTo(0));
    expect(boton.right, lessThanOrEqualTo(360));
    expect(tester.takeException(), isNull);

    await abrir(tester, PantallaProducto(id: id), grande: true);
    expect(find.text('Falta revisar el nombre'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(Key('estante_${Estilo.estantes.last}')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Llegaron más'), findsOneWidget);
    expect(find.text('Ponerlo arriba'), findsOneWidget);
  });
}
