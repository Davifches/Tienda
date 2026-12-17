// Caja de hoy que se entiende sola: fecha, abierto o cerrado, un botón.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/caja_hoy.dart';
import 'package:tienda/ui/contar_caja.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = DateTime(2026, 12, 17, 8).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 17, 8).millisecondsSinceEpoch;
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> montar(
    WidgetTester tester,
    Widget home, {
    bool grande = false,
  }) async {
    tester.view.physicalSize = grande ? const Size(360, 800) : const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(2),
                  ),
                  child: child!,
                )
              : null,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String monto(WidgetTester tester, String clave) =>
      tester.widget<Text>(find.byKey(Key(clave))).data!;

  Future<void> sinCorte(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    final ancho = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    for (final r in tester.renderObjectList(find.byType(Text))) {
      if (r is! RenderBox || !r.hasSize) continue;
      final caja = r.localToGlobal(Offset.zero) & r.size;
      if (caja.right > ancho + 1 || caja.left < -1) {
        fail('se sale ${caja.left.toStringAsFixed(0)}..${caja.right.toStringAsFixed(0)}');
      }
    }
  }

  testWidgets('los tres estados y un solo botón', (tester) async {
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('Jueves 17 de diciembre'), findsOneWidget);
    expect(find.text('TODAVÍA NO ABRISTE'), findsOneWidget);
    expect(monto(tester, 'caja_esperada'), 'Todavía no contaste. No sé cuánto hay.');
    expect(find.text('Bs 0,00'), findsNothing);
    expect(find.text('Abrir'), findsOneWidget);
    expect(find.text('Cerrar'), findsNothing);
    expect(find.byKey(const Key('abrir_caja')), findsOneWidget);

    await tester.runAsync(
      () => libro.registrarConteoCaja(
        10000,
        momento: MomentoCaja.abrir,
        billetes: {5000: 1, 2000: 2, 500: 2},
      ),
    );
    await tester.pumpWidget(const SizedBox());
    ahora = DateTime(2026, 12, 17, 9).millisecondsSinceEpoch;
    await tester.runAsync(
      () => libro.registrarConteoCaja(
        10000,
        momento: MomentoCaja.abrir,
        billetes: {5000: 1, 2000: 2, 500: 2},
      ),
    );
    // La última apertura es la que vale.
    ahora = DateTime(2026, 12, 17, 9, 30).millisecondsSinceEpoch;
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('ABIERTO desde las 09:00'), findsOneWidget);
    expect(find.text('Antes de la primera venta'), findsOneWidget);
    expect(find.text('1 de 50 · 2 de 20 · 2 de 5'), findsOneWidget);
    expect(monto(tester, 'empece'), 'Bs 100,00');
    expect(monto(tester, 'caja_esperada'), 'Bs 100,00');
    expect(find.text('Ahora debería haber'), findsOneWidget);
    expect(find.text('Cerrar'), findsOneWidget);
    expect(find.text('Abrir'), findsNothing);

    ahora = DateTime(2026, 12, 17, 20, 15).millisecondsSinceEpoch;
    await tester.runAsync(
      () => libro.registrarConteoCaja(10000, momento: MomentoCaja.cerrar),
    );
    ahora = DateTime(2026, 12, 17, 20, 20).millisecondsSinceEpoch;
    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('CERRADO a las 20:15'), findsOneWidget);
    expect(find.text('Está justo'), findsOneWidget);
    expect(monto(tester, 'caja_esperada'), 'Bs 100,00');
    expect(find.text('Ahora debería haber'), findsNothing);
    expect(find.text('Abrir otra vez'), findsOneWidget);
    expect(find.text('Cerrar'), findsNothing);
    await tester.tap(find.byKey(const Key('abrir_caja')));
    await tester.pumpAndSettle();
    // Beta 2.5: la caja no cambió desde el cierre, así que primero pregunta si hay lo mismo.
    expect(find.text('Al cerrar contaste Bs 100. ¿Hay lo mismo?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('contar_de_nuevo')));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaContarCaja), findsOneWidget);
    expect(find.text('¿Con cuánto empezás hoy?'), findsOneWidget);
  });

  testWidgets('la columna suma con el vuelto, que no entra en la cuenta', (tester) async {
    await tester.runAsync(() async {
      ahora = DateTime(2026, 12, 17, 8, 10).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(
        10000,
        momento: MomentoCaja.abrir,
        billetes: {5000: 1, 2000: 2, 500: 2},
      );
      ahora = DateTime(2026, 12, 17, 10).millisecondsSinceEpoch;
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 3100);
      final g = await libro.registrarVentaVarios({p: 1});
      await libro.registrarPagoVenta(g, 10000);
      ahora = DateTime(2026, 12, 17, 11).millisecondsSinceEpoch;
    });
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('Jueves 17 de diciembre'), findsOneWidget);
    expect(find.text('ABIERTO desde las 08:10'), findsOneWidget);
    expect(find.text('Al abrir · 08:10'), findsOneWidget);
    expect(find.text('1 de 50 · 2 de 20 · 2 de 5'), findsOneWidget);
    expect(monto(tester, 'empece'), 'Bs 100,00');
    expect(monto(tester, 'vendi'), '+ Bs 31,00');
    expect(
      find.text('Te dieron Bs 100,00 y diste Bs 69,00 de vuelto'),
      findsOneWidget,
    );
    expect(find.text('+ Bs 69,00'), findsNothing);
    expect(find.text('− Bs 69,00'), findsNothing);
    expect(find.text('Antes de la primera venta'), findsOneWidget); // lo contado al abrir no cambia
    // 100 + 31 = 131. El vuelto solo aclara.
    expect(monto(tester, 'caja_esperada'), 'Bs 131,00');
    expect(find.text('Ahora debería haber'), findsOneWidget);
    final grande = tester.widget<Text>(find.byKey(const Key('caja_esperada')));
    final fecha = tester.widget<Text>(find.byKey(const Key('fecha_caja')));
    expect(grande.style!.fontSize!, greaterThan(fecha.style!.fontSize!));
  });

  testWidgets('al cerrar se congela y lo de después no se suma', (tester) async {
    await tester.runAsync(() async {
      ahora = DateTime(2026, 12, 17, 8, 10).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
      ahora = DateTime(2026, 12, 17, 10).millisecondsSinceEpoch;
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 3100);
      final g = await libro.registrarVentaVarios({p: 1});
      await libro.registrarPagoVenta(g, 10000);
      ahora = DateTime(2026, 12, 17, 20, 15).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(
        13000,
        momento: MomentoCaja.cerrar,
        billetes: {10000: 1, 2000: 1, 1000: 1},
      );
      ahora = DateTime(2026, 12, 17, 20, 40).millisecondsSinceEpoch;
      await libro.registrarMontoSuelto(500);
    });
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('CERRADO a las 20:15'), findsOneWidget);
    expect(monto(tester, 'empece'), 'Bs 100,00');
    expect(monto(tester, 'vendi'), '+ Bs 31,00');
    expect(find.text('Faltaban'), findsOneWidget);
    expect(monto(tester, 'diferencia'), '− Bs 1,00');
    expect(find.text('Faltaba Bs 1,00'), findsOneWidget);
    expect(find.text('1 de 100 · 1 de 20 · 1 de 10'), findsOneWidget);
    // 100 + 31 − 1 = 130. Los Bs 5 de después no entran.
    expect(monto(tester, 'caja_esperada'), 'Bs 130,00');
    expect(find.text('+ Bs 5,00'), findsNothing);
    expect(find.text('Ahora debería haber'), findsNothing);
    expect(
      find.text(
        'Después de cerrar anotaste Bs 5,00. Si seguís atendiendo, tocá Abrir otra vez.',
      ),
      findsOneWidget,
    );
    expect(find.text('Abrir otra vez'), findsOneWidget);
    await tester.tap(find.byKey(const Key('abrir_caja')));
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto empezás hoy?'), findsOneWidget);
  });

  testWidgets('abrir otra vez después de vender no dice «antes de la primera venta»', (tester) async {
    await tester.runAsync(() async {
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
      ahora = DateTime(2026, 12, 17, 10).millisecondsSinceEpoch;
      await libro.registrarMontoSuelto(500);
      ahora = DateTime(2026, 12, 17, 13).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(10500, momento: MomentoCaja.cerrar);
      ahora = DateTime(2026, 12, 17, 15).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(10500, momento: MomentoCaja.abrir);
      ahora = DateTime(2026, 12, 17, 16).millisecondsSinceEpoch;
    });
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('ABIERTO desde las 15:00'), findsOneWidget);
    expect(find.text('Antes de la primera venta'), findsNothing);
    expect(monto(tester, 'caja_esperada'), 'Bs 105,00');
    expect(find.byKey(const Key('cerrar_caja')), findsOneWidget);
  });

  testWidgets('de noche sin abrir, si ya contó otro día, ofrece cerrar como en Inicio', (tester) async {
    ahora = DateTime(2026, 12, 16, 20).millisecondsSinceEpoch;
    await tester.runAsync(() => libro.registrarConteoCaja(10000, momento: MomentoCaja.cerrar));
    ahora = DateTime(2026, 12, 17, 19).millisecondsSinceEpoch;
    await montar(tester, const PantallaCajaHoy());
    expect(find.byKey(const Key('cerrar_caja')), findsOneWidget);
    expect(find.byKey(const Key('abrir_caja')), findsNothing);
  });

  testWidgets('Inicio muestra el estado y no frena Vender', (tester) async {
    await montar(tester, const PantallaInicio());
    expect(find.text('Todavía no abriste'), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('estado_tienda'))).height, greaterThanOrEqualTo(60));
    expect(find.byKey(const Key('ir_vender')), findsOneWidget);
    await tester.tap(find.byKey(const Key('estado_tienda')));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaCajaHoy), findsOneWidget);
    Navigator.of(tester.element(find.byType(PantallaCajaHoy))).pop();
    await tester.pumpAndSettle();

    ahora = DateTime(2026, 12, 17, 8, 10).millisecondsSinceEpoch;
    await tester.runAsync(
      () => libro.registrarConteoCaja(5000, momento: MomentoCaja.abrir),
    );
    ahora = DateTime(2026, 12, 17, 9).millisecondsSinceEpoch;
    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaInicio());
    expect(find.text('Abierto desde las 08:10'), findsOneWidget);
    expect(find.byKey(const Key('ir_vender')), findsOneWidget);
    expect(find.byKey(const Key('paso_caja')), findsNothing);

    ahora = DateTime(2026, 12, 17, 20, 15).millisecondsSinceEpoch;
    await tester.runAsync(
      () => libro.registrarConteoCaja(5000, momento: MomentoCaja.cerrar),
    );
    ahora = DateTime(2026, 12, 17, 20, 20).millisecondsSinceEpoch;
    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaInicio());
    expect(find.text('Cerrado a las 20:15'), findsOneWidget);
    expect(find.byKey(const Key('ir_vender')), findsOneWidget);
    expect(find.text('Vender'), findsOneWidget);
  });

  testWidgets('letra al 200 % en 360×800 no se corta', (tester) async {
    await tester.runAsync(() async {
      ahora = DateTime(2026, 12, 17, 8, 10).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(
        10000,
        momento: MomentoCaja.abrir,
        billetes: {5000: 1, 2000: 2, 500: 2},
      );
      ahora = DateTime(2026, 12, 17, 10).millisecondsSinceEpoch;
      final p = await libro.crearProducto(
        'Gaseosa sabor naranja de dos litros',
        estado: EstadoProducto.activo,
      );
      await libro.nuevoPrecio(p, esVenta: true, centavos: 3100);
      final g = await libro.registrarVentaVarios({p: 1});
      await libro.registrarPagoVenta(g, 10000);
      ahora = DateTime(2026, 12, 17, 20, 15).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(13000, momento: MomentoCaja.cerrar);
      ahora = DateTime(2026, 12, 17, 20, 40).millisecondsSinceEpoch;
      await libro.registrarMontoSuelto(500);
    });
    await montar(tester, const PantallaCajaHoy(), grande: true);
    await sinCorte(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('abrir_caja')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await sinCorte(tester);
    expect(find.text('Abrir otra vez'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('ver_historial')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await sinCorte(tester);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaInicio(), grande: true);
    await sinCorte(tester);
    expect(
      tester.getSize(find.byKey(const Key('estado_tienda'))).height,
      greaterThanOrEqualTo(120),
    );
    expect(find.byKey(const Key('ir_vender')), findsOneWidget);
  });
}
