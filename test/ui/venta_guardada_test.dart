// Beta 2.3, Chat A: la venta no se pierde al volver, «La cuenta», tarjeta que suma, buscador y palabras.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';
import 'package:tienda/ui/venta_guardada.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late AlmacenVentaMemoria almacen;
  var ahora = DateTime(2026, 12, 16, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 16, 12).millisecondsSinceEpoch;
    libro = Libro(db, reloj: () => ahora);
    almacen = AlmacenVentaMemoria();
  });
  tearDown(() => db.close());

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    double escala = 1,
    Size tamano = const Size(1080, 2340),
    double pixel = 2.75,
  }) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = pixel;
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(), // una app nueva: como si Android la hubiera cerrado y abierto
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora),
          almacenVentaProvider.overrideWithValue(almacen),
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

  String total(WidgetTester t) => t.widget<Text>(find.byKey(const Key('total'))).data!;

  testWidgets('salir de Vender y volver conserva la venta; Inicio dice Seguir la venta', (
    tester,
  ) async {
    await tester.runAsync(() => producto('Coca', 1300, favorito: true));
    await abrir(tester, const PantallaInicio());
    expect(find.text('Vender'), findsWidgets);
    await tester.tap(find.byKey(const Key('ir_vender')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coca'));
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Seguir la venta · Bs 26,00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ir_vender')));
    await tester.pumpAndSettle();
    expect(total(tester), 'Bs 26,00');
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('si Android cierra la app, la venta vuelve con los precios de hoy', (
    tester,
  ) async {
    late String coca;
    await tester.runAsync(() async => coca = await producto('Coca', 1300, favorito: true));
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.runAsync(() async {});
    expect(almacen.contenido, isNotNull);
    // Cambia el precio mientras la app estaba cerrada.
    await tester.runAsync(() => libro.nuevoPrecio(coca, esVenta: true, centavos: 1500));
    await abrir(tester, const PantallaInicio());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Seguir la venta · Bs 15,00'), findsOneWidget);
  });

  testWidgets('archivo roto o producto que ya no existe: se ignora sin romper', (
    tester,
  ) async {
    await tester.runAsync(() => producto('Coca', 1300, favorito: true));
    almacen.contenido = '{esto no es json';
    await abrir(tester, const PantallaInicio());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Seguir la venta'), findsNothing);

    almacen.contenido = '{"cantidades":{"no-existe":3},"sueltos":[]}';
    await abrir(tester, const PantallaInicio());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Seguir la venta'), findsNothing);
  });

  testWidgets('al cobrar la venta se vacía y no reaparece al reabrir la app', (
    tester,
  ) async {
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
    expect(almacen.contenido, isNull);
    await abrir(tester, const PantallaInicio());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.textContaining('Seguir la venta'), findsNothing);
  });

  testWidgets('La cuenta: tocar el total la abre, se saca algo y se conserva al volver', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await producto('Coca', 1300, favorito: true);
      await producto('Pan', 100, favorito: true);
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.tap(find.text('Coca'));
    await tester.tap(find.text('Pan'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ver_cuenta')));
    await tester.pumpAndSettle();
    expect(find.text('La cuenta'), findsOneWidget);
    expect(find.byKey(const Key('total_cuenta')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('total_cuenta'))).data, 'Bs 27,00');
    await tester.tap(find.byTooltip('Quitar uno de Coca'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total_cuenta'))).data, 'Bs 14,00');
    await tester.tap(find.byTooltip('Sacar Pan de la cuenta'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total_cuenta'))).data, 'Bs 13,00');
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(total(tester), 'Bs 13,00');
  });

  testWidgets('La cuenta: Cobrar va a cobrar y Vaciar pregunta antes', (tester) async {
    await tester.runAsync(() => producto('Coca', 1300, favorito: true));
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ver_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('vaciar')));
    await tester.pumpAndSettle();
    expect(find.text('¿Vaciar la venta?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('vaciar_no')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total_cuenta'))).data, 'Bs 13,00');
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('total_cobrar')), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('La cuenta'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('total_cuenta'))).data, 'Bs 13,00');
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(total(tester), 'Bs 13,00');
    await tester.tap(find.byKey(const Key('ver_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('vaciar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('vaciar_si')));
    await tester.pumpAndSettle();
    expect(almacen.contenido, isNull);
    expect(find.text('No hay nada en la cuenta.'), findsNothing);
    expect(total(tester), 'Bs 0,00');
    await tester.tap(find.byKey(const Key('ver_cuenta')));
    await tester.pumpAndSettle();
    expect(find.text('No hay nada en la cuenta.'), findsOneWidget);
  });

  testWidgets('la tarjeta entera suma 1 y «Agregar» se ve siempre', (tester) async {
    await tester.runAsync(() => producto('Coca', 1300, favorito: true));
    await abrir(tester, const PantallaVender());
    expect(find.text('Agregar'), findsOneWidget);
    // El precio (antes no respondía) también suma.
    await tester.tap(find.text('Bs 13,00').first);
    await tester.pump();
    expect(total(tester), 'Bs 13,00');
    await tester.tap(find.text('Agregar'));
    await tester.pump();
    expect(total(tester), 'Bs 26,00');
    expect(find.text('Agregar'), findsOneWidget);
  });

  testWidgets('con letra grande la tarjeta no se desborda', (tester) async {
    await tester.runAsync(() async {
      await producto('Aceite de girasol comestible Fino botella grande 2 litros', 2500, favorito: true);
    });
    await abrir(tester, const PantallaVender(), escala: 1.3, tamano: const Size(360, 800), pixel: 1);
    await tester.tap(find.text('Agregar'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('el buscador busca en todo, sin importar el estante, y al borrar vuelve', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await producto('Coca', 1300, estante: 'Bebidas');
      await producto('Arroz', 500, estante: 'Abarrotes');
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.byKey(const Key('ir_estantes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('estante_Bebidas')));
    await tester.pumpAndSettle();
    expect(find.text('Arroz'), findsNothing);
    await tester.tap(find.byKey(const Key('buscar')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo_buscar')), 'arroz');
    await tester.pumpAndSettle();
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Abarrotes'), findsNothing); // no se muestra el estante
    await tester.enterText(find.byKey(const Key('campo_buscar')), '');
    await tester.pumpAndSettle();
    expect(find.text('Arroz'), findsNothing);
    expect(find.text('Coca'), findsOneWidget);
    expect(find.byKey(const Key('nombre_estante')), findsOneWidget);
  });

  testWidgets('palabras nuevas: Más vendidos y Otra cosa', (tester) async {
    await abrir(tester, const PantallaVender());
    expect(find.text('Más vendidos'), findsOneWidget);
    expect(find.text('Pan o caramelos'), findsOneWidget);
    expect(find.text('Otra cosa'), findsNothing);
    expect(find.text('De siempre'), findsNothing);
    expect(find.text('Monto suelto'), findsNothing);
    await tester.tap(find.byKey(const Key('ir_monto')));
    await tester.pumpAndSettle();
    expect(find.text('Otra cosa'), findsOneWidget);
    expect(find.text('Pan, caramelos o algo que no está en la lista'), findsOneWidget);
    for (final t in ['2']) {
      await tester.tap(find.byKey(Key('tecla_$t')));
    }
    await tester.tap(find.byKey(const Key('agregar_suelto')));
    await tester.pumpAndSettle();
    expect(find.text('Pan o caramelos Bs 2,00'), findsOneWidget);
  });

  testWidgets('Para la casa pregunta antes y ofrece Me equivoqué (anula con motivo)', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await producto('Coca', 1300, favorito: true);
      await libro.registrarConteoCaja(5000);
      ahora += 5000;
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('para_la_casa')));
    await tester.pumpAndSettle();
    expect(find.text('¿Anotar para la casa?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('casa_no')));
    await tester.pumpAndSettle();
    expect(total(tester), 'Bs 13,00');
    await tester.tap(find.byKey(const Key('para_la_casa')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('casa_si')));
    await tester.pumpAndSettle();
    expect(find.text('Anotado para la casa'), findsOneWidget);
    expect(total(tester), 'Bs 0,00');
    await tester.tap(find.byKey(const Key('me_equivoque_casa')));
    await tester.pumpAndSettle();
    expect(total(tester), 'Bs 13,00');
    final propia = await tester.runAsync(() => libro.cuentaPropia());
    expect(await tester.runAsync(() => libro.saldoCuenta(propia!)), 0);
    final n = await tester.runAsync(
      () => db
          .customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'anulacion' AND motivo = 'Me equivoqué al anotar'")
          .getSingle(),
    );
    expect(n!.read<int>('n'), greaterThan(0));
  });

  testWidgets('Fiado desde Vender ofrece Me equivoqué', (tester) async {
    late String cliente;
    await tester.runAsync(() async {
      await producto('Coca', 1300, favorito: true);
      cliente = await libro.crearCuenta('Cliente 1');
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('fiado')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('esta_bien_fiar')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cliente 1'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => libro.saldoCuenta(cliente)), 1300);
    await tester.tap(find.byKey(const Key('me_equivoque_fiado')));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => libro.saldoCuenta(cliente)), 0);
    expect(total(tester), 'Bs 13,00');
  });
}
