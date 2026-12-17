// Beta 2.4: Cobrar y Fiado pasan por la factura. Atrás no pierde la venta.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/cobrar.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/piezas/foto_producto.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';
import 'package:tienda/ui/venta_guardada.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late AlmacenVentaMemoria almacen;
  var ahora = DateTime(2026, 12, 17, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 17, 12).millisecondsSinceEpoch;
    libro = Libro(db, reloj: () => ahora);
    almacen = AlmacenVentaMemoria();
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
          almacenVentaProvider.overrideWithValue(almacen),
        ],
        child: MaterialApp(theme: temaTienda(), home: pantalla),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<String> coca({int precio = 2000, String nombre = 'Coca'}) async {
    final id = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    await libro.nuevoPrecio(id, esVenta: true, centavos: precio);
    await libro.marcarFavorito(id, true);
    return id;
  }

  String grupoEnPantalla(WidgetTester tester) {
    return ProviderScope.containerOf(
      tester.element(find.byType(PantallaVender)),
    ).read(ventaProvider).grupo;
  }

  testWidgets('Cobrar abre la factura; atrás vuelve a ella y después a Vender', (
    tester,
  ) async {
    await tester.runAsync(() => coca());
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    final grupo = grupoEnPantalla(tester);

    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    expect(find.text('La cuenta'), findsOneWidget);
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    expect(find.byType(FotoProducto), findsWidgets);
    expect(find.text('Coca'), findsOneWidget);
    expect(find.text('Bs 20,00 cada uno'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('total_cuenta'))).data, 'Bs 20,00');

    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.tap(find.byKey(const Key('cobrar_cuenta')), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto te paga?'), findsOneWidget);
    expect(find.text('Está bien, cobrar'), findsNothing);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('La cuenta'), findsOneWidget);
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('total_cuenta'))).data, 'Bs 20,00');

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('Vender'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 20,00');
    expect(grupoEnPantalla(tester), grupo);
    final n = await tester.runAsync(
      () => db.customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'venta'").getSingle(),
    );
    expect(n!.read<int>('n'), 0);
  });

  testWidgets('desde la cuenta, Está bien cobrar va al cobro sin otra factura', (
    tester,
  ) async {
    await tester.runAsync(() => coca());
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('ver_cuenta')));
    await tester.pumpAndSettle();
    expect(find.text('La cuenta'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaCobrar), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaCobrar), findsNothing);
    expect(find.text('La cuenta'), findsOneWidget);
    expect(find.byKey(const Key('cobrar_cuenta')), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 20,00');
  });

  testWidgets('si se saca todo, vuelve a Vender y no se cobra', (tester) async {
    await tester.runAsync(() => coca());
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Quitar uno de Coca'));
    await tester.pumpAndSettle();
    expect(find.text('Vender'), findsOneWidget);
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    expect(find.text('Está bien, cobrar'), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 0,00');
    final n = await tester.runAsync(
      () => db.customSelect("SELECT count(*) AS n FROM movimientos").getSingle(),
    );
    expect(n!.read<int>('n'), 0);
  });

  testWidgets('fiar muestra Está bien, fiar y después pregunta a quién', (tester) async {
    late String cliente;
    await tester.runAsync(() async {
      await coca();
      cliente = await libro.crearCuenta('Ana');
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('fiado')));
    await tester.pumpAndSettle();
    expect(find.text('Está bien, fiar'), findsOneWidget);
    expect(find.text('¿A quién le fiás?'), findsNothing);
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    await tester.tap(find.byKey(const Key('esta_bien_fiar')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => libro.saldoCuenta(cliente)), 2000);
    expect(find.text('Fiado anotado'), findsOneWidget);
    expect(find.byKey(const Key('me_equivoque_fiado')), findsOneWidget);
    quitarAviso(tester.element(find.byType(PantallaVender)));
    await tester.pump();
  });

  testWidgets('Cobraste Bs 20 con vuelto, una sola vez y con el grupo de hoy', (
    tester,
  ) async {
    await tester.runAsync(() => coca());
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    final grupo = grupoEnPantalla(tester);
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('otro_monto')));
    await tester.pumpAndSettle();
    for (final t in ['2', '5']) {
      await tester.tap(find.byKey(Key('tecla_$t')));
    }
    await tester.tap(find.byKey(const Key('cobrar_este_monto')));
    await tester.pumpAndSettle();
    expect(find.text('Dale de vuelto'), findsOneWidget);
    await tester.tap(find.byKey(const Key('siguiente_venta')));
    await tester.pumpAndSettle();
    expect(find.text('Cobraste Bs 20,00'), findsOneWidget);
    expect(find.text('Vuelto: Bs 5,00'), findsOneWidget);
    expect(find.byKey(const Key('me_equivoque_qr')), findsNothing);
    final fila = await tester.runAsync(
      () => db.customSelect(
        "SELECT count(*) AS n, grupo_id AS g FROM movimientos WHERE tipo = 'venta'",
      ).getSingle(),
    );
    expect(fila!.read<int>('n'), 1);
    expect(fila.read<String>('g'), grupo);
    quitarAviso(tester.element(find.byType(PantallaVender)));
    await tester.pump();
    expect(find.text('Cobraste Bs 20,00'), findsNothing);
  });

  testWidgets('factura al 200 % en 360×800 no se corta', (tester) async {
    late String id;
    await tester.runAsync(() async {
      id = await coca(nombre: 'Gaseosa cola retornable de dos litros y medio');
    });
    await abrir(
      tester,
      const PantallaVender(),
      tamano: const Size(360, 800),
      pixel: 1,
      escala: 2,
    );
    expect(find.text('Pan o caramelos'), findsOneWidget);
    final tarjeta = find.byKey(Key('producto_$id'));
    await tester.ensureVisible(tarjeta);
    await tester.pump();
    await tester.tapAt(tester.getTopLeft(tarjeta) + const Offset(24, 24));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 20,00');
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    expect(find.text('Está bien, cobrar'), findsOneWidget);
    expect(find.textContaining('Gaseosa'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final boton = tester.getRect(find.byKey(const Key('cobrar_cuenta')));
    expect(boton.right, lessThanOrEqualTo(360));
    expect(boton.bottom, lessThanOrEqualTo(800));
    expect(boton.height, greaterThanOrEqualTo(60));
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto te paga?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
