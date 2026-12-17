// «Cuesta 53, me dio 100 y 3 más: le doy 50». Datos INVENTADOS.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = DateTime(2026, 12, 17, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 17, 12).millisecondsSinceEpoch;
    libro = Libro(db, reloj: () => ahora++);
  });
  tearDown(() => db.close());

  Future<void> hastaElVuelto(WidgetTester tester, {double escala = 1}) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.runAsync(() async {
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
      final id = await libro.crearProducto('Combo', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(id, esVenta: true, centavos: 5300);
      await libro.marcarFavorito(id, true);
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora++),
        ],
        child: MaterialApp(theme: temaTienda(), home: const PantallaVender()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Combo'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cobrar')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('cobrar_cuenta')));
    await tester.tap(find.byKey(const Key('cobrar_cuenta')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('billete_10000')));
    await tester.tap(find.byKey(const Key('billete_10000')));
    await tester.pumpAndSettle();
  }

  String monto(WidgetTester t) => t.widget<Text>(find.byKey(const Key('monto_vuelto'))).data!;

  Future<({int recibido, int vuelto})?> pago(WidgetTester tester) async => tester.runAsync<({int recibido, int vuelto})?>(() async {
    final g = await db.customSelect("SELECT grupo_id AS g FROM movimientos WHERE tipo = 'venta'").getSingle();
    return libro.pagoDeVenta(g.read<String>('g'));
  });

  Future<void> tocar(WidgetTester tester, String clave) async {
    await tester.ensureVisible(find.byKey(Key(clave)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(clave)));
    await tester.pumpAndSettle();
  }

  testWidgets('me dio Bs 3 más: el vuelto pasa a 50, queda anotado y la caja sube 53', (tester) async {
    await hastaElVuelto(tester);
    expect(monto(tester), 'Bs 47,00');
    expect(find.text('Me dio Bs 3 más: le doy Bs 50'), findsOneWidget);
    await tocar(tester, 'me_dio_mas_300');
    expect(monto(tester), 'Bs 50,00');
    expect(find.text('Te pagó Bs 103,00'), findsOneWidget);
    expect(await pago(tester), (recibido: 10300, vuelto: 5000));
    await tester.tap(find.byKey(const Key('siguiente_venta')));
    await tester.pumpAndSettle();
    expect(find.text('Vuelto: Bs 50,00'), findsOneWidget);
    expect(await tester.runAsync(() => libro.cajaEsperada()), 15300);
    quitarAviso(tester.element(find.byType(PantallaVender)));
    await tester.pumpAndSettle();
  });

  testWidgets('se arrepiente: vuelve a lo primero; y puede escribir otro monto', (tester) async {
    await hastaElVuelto(tester);
    await tocar(tester, 'me_dio_mas_300');
    await tocar(tester, 'me_dio_lo_primero');
    expect(monto(tester), 'Bs 47,00');
    expect(await pago(tester), (recibido: 10000, vuelto: 4700));
    await tocar(tester, 'me_dio_otro');
    expect(find.text('¿Cuánto te dio en total?'), findsOneWidget);
    for (final t in ['1', '1', '3']) {
      await tester.tap(find.byKey(Key('tecla_$t')));
      await tester.pump();
    }
    await tocar(tester, 'listo_me_dio');
    expect(monto(tester), 'Bs 60,00');
    expect(await pago(tester), (recibido: 11300, vuelto: 6000));
  });

  testWidgets('letra al 200 %: nada se desborda', (tester) async {
    await hastaElVuelto(tester, escala: 2);
    await tocar(tester, 'me_dio_mas_300');
    expect(tester.takeException(), isNull);
    expect(monto(tester), 'Bs 50,00');
    await tocar(tester, 'me_dio_otro');
    expect(tester.takeException(), isNull);
  });
}
