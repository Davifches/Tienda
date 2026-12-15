// Pantalla «Fiado»: saldos calculados, ordenados por deuda, y «Me pagó» anota un cobro.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/fiado.dart';
import 'package:tienda/ui/proveedores.dart';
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

  late String c1, c2, propia;
  Future<void> datos() async {
    final p = await libro.crearProducto(
      'Arroz 1 kg',
      estado: EstadoProducto.activo,
    );
    await libro.nuevoPrecio(p, esVenta: true, centavos: 1000);
    c1 = await libro.crearCuenta('Cliente 1');
    c2 = await libro.crearCuenta('Cliente 2');
    propia = await libro.cuentaPropia();
    await libro.registrarSalida(p, 1, tipo: TipoSalida.fiado, cuentaId: c1);
    await libro.registrarSalida(p, 3, tipo: TipoSalida.fiado, cuentaId: c2);
    await libro.registrarSalida(
      p,
      2,
      tipo: TipoSalida.consumoPropio,
      cuentaId: propia,
    );
  }

  testWidgets('lista por mayor deuda, con la cuenta propia aparte', (
    tester,
  ) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaFiado());
    expect(find.text('Lo que saqué para la casa'), findsOneWidget);
    expect(find.text('Bs 20,00'), findsOneWidget); // propia
    final y2 = tester.getTopLeft(find.text('Cliente 2')).dy;
    final y1 = tester.getTopLeft(find.text('Cliente 1')).dy;
    expect(y2, lessThan(y1)); // Cliente 2 debe 30, Cliente 1 debe 10
    expect(find.text('Bs 30,00'), findsOneWidget);
    expect(find.text('Bs 10,00'), findsOneWidget);
  });

  testWidgets('Me pagó: pide el monto, anota el cobro y baja el saldo', (
    tester,
  ) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaFiado());
    await tester.tap(find.text('Cliente 2'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('saldo'))).data,
      'Bs 30,00',
    );
    expect(find.textContaining('Fiado'), findsOneWidget);

    await tester.tap(find.byKey(const Key('me_pago')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '12,5');
    await tester.tap(find.text('Listo'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('saldo'))).data,
      'Bs 17,50',
    );
    expect(find.text('Me pagó'), findsNWidgets(2)); // botón + movimiento
    final saldo = await tester.runAsync(() => libro.saldoCuenta(c2));
    expect(saldo, 1750);
  });

  testWidgets('Me pagó: un monto ambiguo avisa y no anota nada', (
    tester,
  ) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaFiado());
    await tester.tap(find.text('Cliente 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('me_pago')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1.234');
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No entendí el monto'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('saldo'))).data,
      'Bs 10,00',
    );
    expect(await tester.runAsync(() => libro.saldoCuenta(c1)), 1000);
  });

  testWidgets('accesibilidad: lista y cuenta', (tester) async {
    await tester.runAsync(datos);
    final handle = tester.ensureSemantics();
    await abrir(tester, const PantallaFiado());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await tester.tap(find.text('Cliente 1'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
