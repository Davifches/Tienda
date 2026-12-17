// Cobrar y vuelto (017). La cuenta del vuelto es la de lib/dinero.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/cobrar.dart';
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

  Future<void> coca({int precio = 1300}) async {
    final id = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(id, esVenta: true, centavos: precio);
    await libro.marcarFavorito(id, true);
  }

  Future<int> ventas() async {
    final n = await db.customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'venta'").getSingle();
    return n.read<int>('n');
  }

  testWidgets('solo muestra billetes que alcanzan', (tester) async {
    await tester.runAsync(() => coca());
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto te paga?'), findsOneWidget);
    expect(find.byKey(const Key('billete_1000')), findsNothing);
    expect(find.byKey(const Key('billete_2000')), findsOneWidget);
    expect(find.byKey(const Key('billete_5000')), findsOneWidget);
    expect(find.byKey(const Key('billete_10000')), findsOneWidget);
    expect(find.byKey(const Key('billete_20000')), findsOneWidget);
    expect(find.byKey(const Key('otro_monto')), findsOneWidget);
    expect(find.byKey(const Key('me_dio_justo')), findsOneWidget);
  });

  testWidgets('el billete anota una sola vez aunque se toque dos veces', (tester) async {
    final listo = Completer<String>();
    var llamadas = 0;
    await abrir(
      tester,
      PantallaCobrar(
        totalCentavos: 1300,
        anotar: () {
          llamadas += 1;
          return listo.future;
        },
        anular: (_) async {},
      ),
    );
    await tester.tap(find.byKey(const Key('billete_2000')));
    await tester.tap(find.byKey(const Key('billete_2000')));
    expect(llamadas, 1);
    listo.complete('grupo');
    await tester.pumpAndSettle();
    expect(find.text('Dale de vuelto'), findsOneWidget);
  });

  testWidgets('Coca con billete de 20: a la caja entran 13, no 20', (tester) async {
    await tester.runAsync(() async {
      await coca();
      await libro.registrarConteoCaja(1000);
      ahora += 5000;
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('billete_2000')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Entraron Bs 13,00 a la caja'), findsOneWidget);
    expect(find.byKey(const Key('vuelto_500_0')), findsOneWidget);
    expect(find.byKey(const Key('vuelto_200_0')), findsOneWidget);
    expect(await tester.runAsync(ventas), 1);
    expect(await tester.runAsync(() => libro.cajaEsperada()), 2300);
    final monto = await tester.runAsync(
      () => db.customSelect("SELECT monto_centavos AS n FROM movimientos WHERE tipo = 'venta'").getSingle(),
    );
    expect(monto!.read<int>('n'), 1300);
  });

  testWidgets('otro monto menor avisa cuánto falta y no anota', (tester) async {
    await tester.runAsync(() => coca());
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('otro_monto')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tecla_1')));
    await tester.tap(find.byKey(const Key('tecla_0')));
    await tester.tap(find.byKey(const Key('cobrar_este_monto')));
    await tester.pumpAndSettle();
    expect(find.text('Faltan Bs 3,00'), findsOneWidget);
    expect(await tester.runAsync(ventas), 0);
  });

  testWidgets('me dio justo vuelve a Vender sin pantalla de vuelto', (tester) async {
    await tester.runAsync(() => coca());
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('me_dio_justo')));
    await tester.pumpAndSettle();
    expect(find.text('Dale de vuelto'), findsNothing);
    expect(find.text('Vender'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 0,00');
    expect(await tester.runAsync(ventas), 1);
  });

  testWidgets('si el vuelto no es exacto, solo el monto', (tester) async {
    await tester.runAsync(() => coca(precio: 1305));
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('billete_2000')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('monto_vuelto')), findsOneWidget);
    expect(find.text('Bs 6,95'), findsWidgets);
    expect(find.text('Por ejemplo'), findsNothing);
  });

  testWidgets('me equivoqué anula la venta y devuelve los productos', (tester) async {
    await tester.runAsync(() async {
      await coca();
      await libro.registrarConteoCaja(1000);
      ahora += 5000;
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('billete_2000')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('me_equivoque')));
    await tester.pumpAndSettle();
    expect(find.text('Vender'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(await tester.runAsync(() => libro.cajaEsperada()), 1000);
    final motivo = await tester.runAsync(
      () => db.customSelect("SELECT motivo FROM movimientos WHERE tipo = 'anulacion'").getSingle(),
    );
    expect(motivo!.read<String>('motivo'), 'Me equivoqué al cobrar');
  });

  testWidgets('fiado y para la casa no pasan por Cobrar', (tester) async {
    late String cliente;
    await tester.runAsync(() async {
      await coca();
      cliente = await libro.crearCuenta('Cliente 1');
      await libro.registrarConteoCaja(5000);
      ahora += 5000;
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('fiado')));
    await tester.pumpAndSettle();
    expect(find.text('Está bien, fiar'), findsOneWidget);
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    await tester.tap(find.byKey(const Key('esta_bien_fiar')));
    await tester.pumpAndSettle();
    expect(find.text('¿A quién le fiás?'), findsOneWidget);
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    await tester.tap(find.text('Cliente 1'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => libro.saldoCuenta(cliente)), 1300);
    expect(await tester.runAsync(() => libro.cajaEsperada()), 5000);

    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('para_la_casa')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('casa_si')));
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto te paga?'), findsNothing);
    expect(find.text('Anotado para la casa'), findsOneWidget);
    final propia = await tester.runAsync(() => libro.cuentaPropia());
    expect(await tester.runAsync(() => libro.saldoCuenta(propia!)), 1300);
    expect(await tester.runAsync(() => libro.cajaEsperada()), 5000);
  });

  testWidgets('cobrar y vuelto al 130 % en 360×800 no se cortan', (tester) async {
    const chico = Size(360, 800);
    await abrir(
      tester,
      PantallaCobrar(totalCentavos: 3250, anotar: () async => 'x', anular: (_) async {}),
      tamano: chico,
      pixel: 1,
      escala: 1.3,
    );
    expect(find.text('¿Con cuánto te paga?'), findsOneWidget);
    expect(find.byKey(const Key('billete_1000')), findsNothing);
    expect(tester.takeException(), isNull);
    await abrir(
      tester,
      PantallaVuelto(totalCentavos: 3250, pagoCentavos: 5000, alAnular: () async {}),
      tamano: chico,
      pixel: 1,
      escala: 1.3,
    );
    expect(find.text('Dale de vuelto'), findsOneWidget);
    expect(find.text('Por ejemplo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
