// Beta 2.4: repasar cantidades, todo lo vendido, qué comprar y precios sin anotar.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/comprar.dart';
import 'package:tienda/ui/contar.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/numeros.dart';
import 'package:tienda/ui/piezas/foto_producto.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/repaso.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/todo_vendido.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late DateTime ahora;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 15, 12);
    libro = Libro(db, reloj: () => ahora.millisecondsSinceEpoch);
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
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora.millisecondsSinceEpoch),
        ],
        child: MaterialApp(
          theme: temaTienda(),
          builder: grande
              ? (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(2),
                  ),
                  child: child!,
                )
              : null,
          home: pantalla,
        ),
      ),
    );
    await esperar(tester);
  }

  Future<T> en<T>(DateTime cuando, Future<T> Function() hacer) async {
    final antes = ahora;
    ahora = cuando;
    try {
      return await hacer();
    } finally {
      ahora = antes;
    }
  }

  Future<String> producto(String nombre, {int precio = 100}) async {
    final id = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    await en(
      DateTime(2026),
      () => libro.nuevoPrecio(id, esVenta: true, centavos: precio),
    );
    return id;
  }

  Future<void> vender(String id, int n, DateTime cuando) =>
      en(cuando, () => libro.registrarSalida(id, n));

  String texto(WidgetTester tester, String clave) =>
      tester.widget<Text>(find.byKey(Key(clave))).data!;

  Future<void> tocar(WidgetTester tester, String clave) async {
    await tester.ensureVisible(find.byKey(Key(clave)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(clave)));
    await esperar(tester);
  }

  Future<void> sinDesborde(WidgetTester tester, String donde) async {
    expect(tester.takeException(), isNull, reason: donde);
    final scroll = find.byType(Scrollable);
    if (scroll.evaluate().isNotEmpty) {
      await tester.drag(scroll.first, const Offset(0, -2400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$donde, abajo');
      await tester.drag(scroll.first, const Offset(0, 2400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$donde, arriba');
    }
  }

  testWidgets('Inicio: hoy, un consejo, y Repasar cantidades siempre', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final coca = await producto('Coca-Cola');
      await vender(coca, 4, DateTime(2026, 12, 15, 9));
    });
    await abrir(tester, const PantallaInicio());
    expect(texto(tester, 'hoy_vendiste'), 'Hoy vendiste Bs 4,00');
    expect(
      find.text('Te conviene contar Coca-Cola: vendiste 4 esta semana'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('ir_vender')), findsOneWidget);
    expect(find.text('Cuando tengas un rato'), findsOneWidget);
    expect(find.text('Repasar cantidades'), findsOneWidget);
    expect(find.text('Repasar precios'), findsOneWidget);
    expect(find.text('Excel del mes'), findsOneWidget);
    expect(find.byKey(const Key('ir_restaurar')), findsOneWidget);
    expect(find.text('Todavía no la contaste'), findsOneWidget);

    await tocar(tester, 'inicio_despues');
    expect(find.byKey(const Key('consejo_inicio')), findsNothing);
    expect(find.byKey(const Key('ir_vender')), findsOneWidget);
    expect(find.byKey(const Key('ir_repasar_cantidades')), findsOneWidget);
    await tocar(tester, 'ir_repasar_cantidades');
    expect(texto(tester, 'contar_final'), 'Por hoy está bien');
    expect(find.byKey(const Key('buscar_contar')), findsOneWidget);
  });

  testWidgets('sin ventas, Inicio dice que todavía no', (tester) async {
    await abrir(tester, const PantallaInicio());
    expect(texto(tester, 'hoy_vendiste'), 'Hoy todavía no vendiste');
    expect(find.byKey(const Key('consejo_inicio')), findsNothing);
    expect(find.byKey(const Key('ir_repasar_cantidades')), findsOneWidget);
  });

  testWidgets('Ver todo lo que vendiste coincide con Cómo va', (tester) async {
    await tester.runAsync(() async {
      final pan = await producto('Pan');
      final leche = await producto('Leche');
      await vender(pan, 2, DateTime(2026, 12, 15, 9));
      await vender(leche, 1, DateTime(2026, 12, 15, 10));
      await vender(pan, 3, DateTime(2026, 12, 14, 9));
      await vender(pan, 4, DateTime(2026, 12, 1, 9));
      for (var i = 1; i <= 6; i++) {
        await vender(await producto('Extra $i'), 1, DateTime(2026, 12, 15, 11));
      }
    });
    await abrir(tester, const PantallaNumeros());
    expect(texto(tester, 'total_vendido'), 'Bs 12,00');
    await tocar(tester, 'ver_todo_vendido');
    expect(find.byType(PantallaTodoVendido), findsOneWidget);
    expect(texto(tester, 'total_todo'), 'Bs 12,00');
    expect(find.byType(FotoProducto), findsWidgets);
    expect(find.textContaining('Pan'), findsOneWidget);
    expect(find.textContaining('5  ·  Bs 5,00'), findsOneWidget);
    for (var i = 1; i <= 6; i++) {
      await tester.scrollUntilVisible(
        find.text('Extra $i'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Extra $i'), findsOneWidget);
    }

    await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
    await tester.pumpAndSettle();
    await tocar(tester, 'todo_dia');
    expect(texto(tester, 'total_todo'), 'Bs 9,00');
    await tocar(tester, 'todo_mes');
    expect(texto(tester, 'total_todo'), 'Bs 16,00');
    expect(find.text('0'), findsNothing);
  });

  testWidgets('Qué comprar muestra la foto y no pide contar primero', (
    tester,
  ) async {
    await tester.runAsync(
      () async => vender(await producto('Coca-Cola'), 4, DateTime(2026, 12, 15, 9)),
    );
    await abrir(tester, const PantallaComprar());
    expect(find.text('Vendiste 4 esta semana'), findsOneWidget);
    expect(find.byType(FotoProducto), findsOneWidget);
    expect(find.text('?'), findsNothing);
    expect(find.text('Contar 5 productos'), findsNothing);
    expect(find.text('Contar, si querés'), findsOneWidget);
  });

  testWidgets('Repasar precios pone primero al que no tiene precio', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(
        (await libro.buscarProductos('Arroz')).single.id,
        esVenta: true,
        centavos: 1000,
        usuario: Usuario.importacion,
      );
      await libro.crearProducto('Sal', estado: EstadoProducto.activo);
    });
    await abrir(tester, const PantallaRepaso());
    expect(find.text('Sal'), findsOneWidget);
    expect(find.byKey(const Key('poner_precio')), findsOneWidget);
    expect(find.text('Arroz'), findsNothing);
    expect(find.text('Sí, está bien'), findsNothing);
  });

  testWidgets('letra al 200 % en 360×800 no se corta', (tester) async {
    await tester.runAsync(() async {
      final id = await producto(
        'Gaseosa cola retornable de dos litros (por confirmar)',
      );
      await vender(id, 4, DateTime(2026, 12, 15, 9));
    });
    await abrir(tester, const PantallaInicio(), grande: true);
    expect(find.textContaining('Gaseosa cola retornable'), findsOneWidget);
    expect(find.textContaining('(por confirmar)'), findsNothing);
    await sinDesborde(tester, 'Inicio');

    await abrir(tester, const PantallaNumeros(), grande: true);
    await sinDesborde(tester, 'Cómo va');
    await tocar(tester, 'ver_todo_vendido');
    await sinDesborde(tester, 'Todo vendido');

    await abrir(tester, const PantallaComprar(), grande: true);
    await sinDesborde(tester, 'Qué comprar');

    await abrir(tester, const PantallaContar(), grande: true);
    await sinDesborde(tester, 'Repasar');
    await tocar(tester, 'contar_este');
    await sinDesborde(tester, 'Contar');

    await abrir(tester, const PantallaRepaso(), grande: true);
    await sinDesborde(tester, 'Precios');
  });
}
