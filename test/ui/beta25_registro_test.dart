import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/elegir_varios.dart';
import 'package:tienda/ui/historial.dart';
import 'package:tienda/ui/piezas/ordenar.dart';
import 'package:tienda/ui/productos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/todo_vendido.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late int ahora;

  int hora(int dia, int h, [int m = 0]) => DateTime(2026, 12, dia, h, m).millisecondsSinceEpoch;

  setUp(() {
    olvidarOrdenes();
    db = BaseDatos(NativeDatabase.memory());
    ahora = hora(17, 15);
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pumpAndSettle();
    }
  }

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    bool enorme = false,
  }) async {
    tester.view.physicalSize = enorme ? const Size(360, 800) : const Size(1080, 2340);
    tester.view.devicePixelRatio = enorme ? 1 : 2.75;
    tester.platformDispatcher.textScaleFactorTestValue = enorme ? 2 : 1;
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
    await esperar(tester);
  }

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await esperar(tester);
  }

  Finder llave(String k) => find.byKey(Key(k));
  String texto(WidgetTester tester, String k) => tester.widget<Text>(llave(k)).data!;

  testWidgets('el registro agrupa por período y la venta se abre como factura', (tester) async {
    await tester.runAsync(() async {
      // El precio vale desde antes de la primera venta: si no, el 15 no tiene precio.
      ahora = hora(15, 8);
      final coca = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(coca, esVenta: true, centavos: 1300);
      final arroz = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1000);
      final ana = await libro.crearCuenta('Ana');
      ahora = hora(15, 9);
      await libro.registrarVentaVarios({arroz: 1});
      ahora = hora(17, 10, 35);
      final g = await libro.registrarVentaVarios({coca: 2});
      await libro.registrarPagoVenta(g, 3000);
      ahora = hora(17, 11);
      await libro.registrarVentaVarios({arroz: 1}, tipo: TipoSalida.fiado, cuentaId: ana);
      ahora = hora(17, 15);
    });

    await abrir(tester, const PantallaHistorial());
    expect(texto(tester, 'dia_historial'), 'Hoy, jueves 17');
    expect(texto(tester, 'promedio_ventas'), '2 ventas · en promedio Bs 18,00');
    expect(texto(tester, 'total_todo'), 'Bs 36,00');
    expect(find.text('Venta 2 · '), findsOneWidget);
    expect(find.text('10:35'), findsOneWidget);

    await tocar(tester, llave('periodo_semana'));
    expect(texto(tester, 'dia_historial'), 'Del 14 al 20 de diciembre');
    expect(texto(tester, 'promedio_ventas'), '3 ventas · en promedio Bs 15,33');
    final jueves = find.textContaining('Jueves 17 · 2 ventas · Bs 36,00');
    final martes = find.textContaining('Martes 15 · 1 venta · Bs 10,00');
    await tester.scrollUntilVisible(jueves, 200);
    await tester.scrollUntilVisible(martes, 200);
    expect(jueves, findsOneWidget);
    expect(martes, findsOneWidget);

    await tocar(tester, llave('periodo_mes'));
    expect(texto(tester, 'dia_historial'), 'Diciembre de 2026');
    await tocar(tester, llave('periodo_dia'));

    await tocar(tester, find.text('10:35'));
    expect(find.text('Venta 2'), findsOneWidget);
    expect(texto(tester, 'fecha_venta'), 'Jueves 17 de diciembre de 2026 · 10:35');
    expect(find.text('2 × Bs 13,00 = Bs 26,00'), findsOneWidget);
    expect(texto(tester, 'como_pago'), '10:35 · Billetes');
    expect(texto(tester, 'pago_y_vuelto'), 'Te pagó Bs 30,00 · le diste Bs 4,00 de vuelto');
    expect(texto(tester, 'total_venta'), 'Bs 26,00');

    await tocar(tester, find.byTooltip('Volver'));
    await tocar(tester, llave('ver_lo_vendido'));
    expect(find.byType(PantallaTodoVendido), findsOneWidget);
    expect(
      tester.widgetList<Text>(llave('total_todo')).map((t) => t.data),
      everyElement('Bs 36,00'),
    );
  });

  testWidgets('letra al 200 % en 360×800: el registro no se corta', (tester) async {
    await tester.runAsync(() async {
      final coca = await libro.crearProducto(
        'Gaseosa de cola de dos litros retornable',
        estado: EstadoProducto.activo,
      );
      await libro.nuevoPrecio(coca, esVenta: true, centavos: 1300);
      await libro.registrarVentaVarios({coca: 2});
    });
    await abrir(tester, const PantallaHistorial(), enorme: true);
    expect(tester.takeException(), isNull);
    final venta = find.textContaining('Venta 1');
    await tester.scrollUntilVisible(venta, 200);
    await tocar(tester, venta);
    final eq = find.textContaining('×');
    await tester.scrollUntilVisible(
      eq,
      200,
      scrollable: find.descendant(
        of: find.byType(PantallaVentaHecha),
        matching: find.byType(Scrollable),
      ),
    );
    expect(eq, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('al buscar Coca-Cola, el más grande queda arriba', (tester) async {
    late String grande, chica;
    await tester.runAsync(() async {
      grande = await libro.crearProducto('Coca-Cola 2 L', estado: EstadoProducto.activo);
      chica = await libro.crearProducto('Coca-Cola 500 ml', estado: EstadoProducto.activo);
      await libro.crearProducto('Inca Kola 3 L', estado: EstadoProducto.activo);
    });
    await abrir(tester, const PantallaProductos());
    await tester.enterText(llave('buscar'), 'Coca');
    await esperar(tester);
    expect(
      tester.getTopLeft(find.text('Coca-Cola 2 L')).dy,
      lessThan(tester.getTopLeft(find.text('Coca-Cola 500 ml')).dy),
    );
    expect(llave('fila_$grande'), findsOneWidget);
    expect(llave('fila_$chica'), findsOneWidget);

    await tocar(tester, llave('ordenar_productos'));
    await tocar(tester, llave('orden_precio'));
    expect(find.text('Ordenar: Del más barato al más caro'), findsOneWidget);
  });

  testWidgets('tocar el número escribe la cantidad, y en un pedido se puede no saber', (tester) async {
    final id = await tester.runAsync(
      () async {
        final p = await libro.crearProducto('Coca-Cola', estado: EstadoProducto.activo);
        await libro.nuevoPrecio(p, esVenta: true, centavos: 1000);
        return p;
      },
    );
    await abrir(tester, PantallaElegirVarios(libro: libro));
    await tocar(tester, llave('producto_$id'));
    expect(texto(tester, 'cant_$id'), '1');
    await tocar(tester, llave('cant_$id'));
    await tocar(tester, llave('cant_borrar'));
    await tocar(tester, llave('cant_2'));
    await tocar(tester, llave('cant_4'));
    await tocar(tester, llave('listo_cantidad'));
    expect(texto(tester, 'cant_$id'), '24');
    expect(llave('menos_$id'), findsOneWidget);
    expect(llave('mas_$id'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await abrir(tester, PantallaElegirVarios(libro: libro, permiteNoSaber: true));
    await tocar(tester, llave('producto_$id'));
    await tocar(tester, llave('cant_$id'));
    await tocar(tester, llave('no_se_cantidad'));
    expect(texto(tester, 'cant_$id'), '?');
    expect(llave('duda_$id'), findsOneWidget);
  });
}
