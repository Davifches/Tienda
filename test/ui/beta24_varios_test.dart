// Varios productos juntos, como una factura, y los arreglos del conteo y el monto vacío.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/anotar_fiado.dart';
import 'package:tienda/ui/contar.dart';
import 'package:tienda/ui/del_cuaderno.dart';
import 'package:tienda/ui/elegir_varios.dart';
import 'package:tienda/ui/fiado.dart';
import 'package:tienda/ui/mercaderia.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  final ahora = DateTime(2026, 12, 17, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    Size tamano = const Size(1080, 2400),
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

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Finder llave(String k) => find.byKey(Key(k));

  Future<void> cerrarAviso(WidgetTester tester) async {
    quitarAviso(tester.element(find.byType(Scaffold).first));
    await tester.pump();
  }

  testWidgets('el buscador suma varios y un producto sin precio no entra', (tester) async {
    late String arroz, fideo, hilo;
    await tester.runAsync(() async {
      arroz = await libro.crearProducto('Arroz (por confirmar)', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(arroz, esVenta: true, centavos: 500);
      fideo = await libro.crearProducto('Fideo', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(fideo, esVenta: true, centavos: 700);
      hilo = await libro.crearProducto('Hilo', estado: EstadoProducto.activo);
    });
    await abrir(tester, PantallaElegirVarios(libro: libro));
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.textContaining('por confirmar'), findsNothing);
    expect(tester.widget<Text>(llave('resumen_varios')).data, '0 productos · Bs 0,00');

    await tocar(tester, llave('producto_$hilo'));
    expect(find.text('Todavía no tiene precio. Anotalo como monto.'), findsOneWidget);
    expect(llave('cant_$hilo'), findsNothing);
    await cerrarAviso(tester);

    await tocar(tester, llave('producto_$arroz'));
    await tocar(tester, llave('mas_$arroz'));
    await tocar(tester, llave('producto_$fideo'));
    expect(tester.widget<Text>(llave('cant_$arroz')).data, '2');
    expect(tester.widget<Text>(llave('resumen_varios')).data, '3 productos · Bs 17,00');
    expect(tester.getSize(llave('mas_$arroz')).shortestSide, greaterThanOrEqualTo(60));
    expect(tester.getSize(llave('menos_$arroz')).shortestSide, greaterThanOrEqualTo(60));

    await tester.enterText(llave('buscar_varios'), 'fideo');
    await tester.pumpAndSettle();
    expect(find.text('Fideo'), findsOneWidget);
    expect(find.text('Arroz'), findsNothing);

    await tester.enterText(llave('buscar_varios'), '');
    await tester.pumpAndSettle();
    expect(find.text('Arroz'), findsOneWidget);
    expect(tester.widget<Text>(llave('cant_$arroz')).data, '2');
  });

  testWidgets('volver con un cambio pregunta y no lo tira callado', (tester) async {
    late String arroz;
    await tester.runAsync(() async {
      arroz = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(arroz, esVenta: true, centavos: 500);
    });
    Map<ProductoVista, int>? vuelto;
    await abrir(
      tester,
      Builder(
        builder: (context) => FilledButton(
          onPressed: () async {
            vuelto = await elegirVarios(context, libro);
          },
          child: const Text('Abrir'),
        ),
      ),
    );
    await tocar(tester, find.text('Abrir'));
    await tocar(tester, llave('producto_$arroz'));
    expect(tester.widget<Text>(llave('resumen_varios')).data, '1 producto · Bs 5,00');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tocar(tester, llave('seguir_aca'));
    expect(tester.widget<Text>(llave('cant_$arroz')).data, '1');
    await tocar(tester, llave('listo_varios'));
    expect(vuelto, isNotNull);
    expect(vuelto!.values.single, 1);
    expect(vuelto!.keys.single.id, arroz);
    expect(vuelto!.keys.single.precioVenta, 500);
  });

  testWidgets('la deuda vieja guarda productos en un grupo y cada monto aparte', (tester) async {
    late String ana, arroz, aceite;
    int? cajaAntes;
    await tester.runAsync(() async {
      arroz = await libro.crearProducto(
        'Aceite vegetal familiar de la tienda (2 L)',
        estado: EstadoProducto.activo,
      );
      await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1250);
      aceite = await libro.crearProducto('Fideo largo', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(aceite, esVenta: true, centavos: 300);
      await libro.registrarConteo(arroz, 8);
      ana = await libro.crearCuenta('Ana Pérez');
      await libro.registrarFiado(ana, montoSuelto: 3500);
      await libro.registrarConteoCaja(8000);
      cajaAntes = await libro.cajaEsperada();
    });
    await abrir(
      tester,
      PantallaCuenta(cuenta: CuentaVista(ana, 'Ana Pérez', false)),
      tamano: const Size(1080, 6000),
      pixel: 1,
    );
    await tocar(tester, llave('del_cuaderno'));
    expect(find.text('Esto es deuda vieja: no cuenta como venta de hoy'), findsOneWidget);
    expect(find.textContaining('Renglón'), findsNothing);

    await tocar(tester, llave('agregar_productos'));
    await tocar(tester, llave('producto_$arroz'));
    await tocar(tester, llave('producto_$arroz'));
    await tocar(tester, llave('producto_$aceite'));
    expect(tester.widget<Text>(llave('resumen_varios')).data, '3 productos · Bs 28,00');
    await tocar(tester, llave('listo_varios'));
    expect(tester.widget<Text>(llave('linea_$arroz')).data, 'Bs 25,00');
    expect(tester.widget<Text>(llave('linea_$aceite')).data, 'Bs 3,00');

    await tocar(tester, llave('agregar_productos'));
    await tocar(tester, llave('mas_$arroz'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, llave('salir_igual'));
    expect(tester.widget<Text>(llave('linea_$arroz')).data, 'Bs 25,00');

    await tocar(tester, llave('agregar_monto'));
    await tester.enterText(llave('monto_0'), '15');
    await tester.pumpAndSettle();
    await tocar(tester, llave('agregar_monto'));
    await tester.enterText(llave('monto_1'), '4,50');
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(llave('total_cuaderno')).data, 'Total: Bs 47,50');

    await tester.tap(llave('guardar_cuaderno'));
    await tester.tap(llave('guardar_cuaderno'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(PantallaDelCuaderno), findsNothing);
    expect(find.text('Anoté la deuda vieja'), findsOneWidget);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 82,50');
    final movs = await tester.runAsync(() => libro.movimientosDeCuenta(ana));
    final viejos = movs!.where((m) => m.nota == notaDelCuaderno && !m.anulado).toList();
    final porGrupo = <String?, List<MovimientoVista>>{};
    for (final m in viejos) {
      porGrupo.putIfAbsent(m.grupoId, () => []).add(m);
    }
    expect(viejos.length, 4);
    expect(porGrupo.length, 3);
    final deProducto = porGrupo.values.singleWhere((g) => g.length == 2);
    final sueltos = porGrupo.values.where((g) => g.length == 1).expand((g) => g).toList();
    expect(sueltos.length, 2);
    expect(deProducto.fold<int>(0, (s, m) => s + (m.cantidad ?? 0)), 3);
    expect(deProducto.fold<int>(0, (s, m) => s + m.montoCentavos), 2800);
    expect(sueltos.fold<int>(0, (s, m) => s + m.montoCentavos), 1950);
    expect(viejos.fold<int>(0, (s, m) => s + m.montoCentavos), 4750);
    expect(await tester.runAsync(() => libro.saldoCuenta(ana)), 8250);
    expect(await tester.runAsync(() => libro.cajaEsperada()), cajaAntes);
    expect(await tester.runAsync(() => libro.stock(arroz)), 8);

    await tocar(tester, llave('me_equivoque_cuaderno'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => libro.saldoCuenta(ana)), 3500);
    expect(await tester.runAsync(() => libro.stock(arroz)), 8);
    await cerrarAviso(tester);
  });

  testWidgets('el fiado usa la misma pieza y anota los productos juntos', (tester) async {
    late String ana, arroz, fideo;
    await tester.runAsync(() async {
      arroz = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(arroz, esVenta: true, centavos: 500);
      fideo = await libro.crearProducto('Fideo', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(fideo, esVenta: true, centavos: 300);
      ana = await libro.crearCuenta('Ana');
    });
    await abrir(tester, PantallaAnotarFiado(cuentaFija: CuentaVista(ana, 'Ana', false)));
    await tocar(tester, llave('modo_productos'));
    expect(find.text('Agregar productos'), findsOneWidget);
    expect(find.text('Agregar un producto'), findsNothing);
    await tocar(tester, llave('agregar_producto'));
    await tocar(tester, llave('producto_$arroz'));
    await tocar(tester, llave('mas_$arroz'));
    await tocar(tester, llave('producto_$fideo'));
    await tocar(tester, llave('listo_varios'));
    expect(find.textContaining('Bs 13,00'), findsWidgets);
    await tocar(tester, llave('siguiente_cuanto'));
    await tester.tap(llave('guardar_fiado'));
    await tester.tap(llave('guardar_fiado'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Fiado anotado'), findsOneWidget);
    final movs = await tester.runAsync(() => libro.movimientosDeCuenta(ana));
    final vivos = movs!.where((m) => !m.anulado).toList();
    expect(vivos.length, 2);
    expect(vivos.map((m) => m.grupoId).toSet().length, 1);
    expect(vivos.fold<int>(0, (s, m) => s + m.montoCentavos), 1300);
    expect(await tester.runAsync(() => libro.saldoCuenta(ana)), 1300);
  });

  testWidgets('letra al 200 % en 360×800: factura y elegir, sin cortes', (tester) async {
    late String ana, arroz;
    await tester.runAsync(() async {
      arroz = await libro.crearProducto(
        'Aceite vegetal familiar de la tienda de la esquina (2 L)',
        estado: EstadoProducto.activo,
      );
      await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1890);
      ana = await libro.crearCuenta('María de los Ángeles Quispe Fernández');
    });
    const chico = Size(360, 800);
    await abrir(
      tester,
      PantallaCuenta(cuenta: CuentaVista(ana, 'María de los Ángeles Quispe Fernández', false)),
      tamano: chico,
      pixel: 1,
      escala: 2,
    );
    await tester.scrollUntilVisible(llave('del_cuaderno'), 120, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tocar(tester, llave('del_cuaderno'));
    await tester.scrollUntilVisible(llave('agregar_productos'), 200);
    await tester.pumpAndSettle();
    await tocar(tester, llave('agregar_productos'));
    expect(tester.takeException(), isNull);
    final listo = tester.getRect(llave('listo_varios'));
    final resumen = tester.getRect(llave('resumen_varios'));
    expect(listo.left, greaterThanOrEqualTo(0));
    expect(listo.right, lessThanOrEqualTo(360));
    expect(listo.bottom, lessThanOrEqualTo(800));
    expect(listo.height, greaterThanOrEqualTo(60));
    expect(resumen.right, lessThanOrEqualTo(360));
    expect(resumen.bottom, lessThanOrEqualTo(listo.top));
    final lista = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    final nombre = llave('nombre_$arroz');
    await tester.scrollUntilVisible(nombre, 80, scrollable: lista);
    await tester.pumpAndSettle();
    expect(find.text('Aceite vegetal familiar de la tienda de la esquina (2 L)'), findsWidgets);
    final cajaNombre = tester.getRect(nombre);
    expect(cajaNombre.left, greaterThanOrEqualTo(0));
    expect(cajaNombre.right, lessThanOrEqualTo(360));
    await tester.tapAt(Offset(cajaNombre.left + 8, cajaNombre.top + 8));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(llave('mas_$arroz'), 80, scrollable: lista);
    await tester.pumpAndSettle();
    var mas = tester.getRect(llave('mas_$arroz'));
    if (mas.bottom > resumen.top) {
      await tester.drag(lista, Offset(0, mas.bottom - resumen.top + 12));
      await tester.pumpAndSettle();
      mas = tester.getRect(llave('mas_$arroz'));
    }
    expect(mas.width, greaterThanOrEqualTo(60));
    expect(mas.height, greaterThanOrEqualTo(60));
    expect(mas.left, greaterThanOrEqualTo(0));
    expect(mas.right, lessThanOrEqualTo(360));
    expect(mas.top, greaterThanOrEqualTo(0));
    expect(mas.bottom, lessThanOrEqualTo(resumen.top));
    expect(tester.takeException(), isNull);
    await tocar(tester, llave('listo_varios'));

    final hoja = find.descendant(
      of: find.byType(PantallaDelCuaderno),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable &&
            (widget.axisDirection == AxisDirection.down ||
                widget.axisDirection == AxisDirection.up),
      ),
    );
    await tester.scrollUntilVisible(llave('agregar_monto'), 200, scrollable: hoja);
    await tester.pumpAndSettle();
    await tocar(tester, llave('agregar_monto'));
    await tester.scrollUntilVisible(llave('quitar_monto_0'), 200, scrollable: hoja);
    final quitar = tester.getRect(llave('quitar_monto_0'));
    expect(quitar.left, greaterThanOrEqualTo(0));
    expect(quitar.right, lessThanOrEqualTo(360));
    await tester.scrollUntilVisible(llave('guardar_cuaderno'), 200, scrollable: hoja);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final guardar = tester.getRect(llave('guardar_cuaderno'));
    expect(guardar.right, lessThanOrEqualTo(360));
    expect(guardar.bottom, lessThanOrEqualTo(800));
    expect(guardar.height, greaterThanOrEqualTo(60));
  });

  testWidgets('el monto vacío se muestra con raya, no como cero', (tester) async {
    await abrir(tester, const PantallaPagoSuelto());
    expect(tester.widget<Text>(llave('monto_escrito')).data, '—');
    expect(find.text('Bs 0'), findsNothing);
    await tester.tap(llave('tecla_1'));
    await tester.pump();
    expect(tester.widget<Text>(llave('monto_escrito')).data, 'Bs 1');
  });

  testWidgets('en el conteo, «−» con ? no pone 0 y ella sí puede anotar ninguno', (tester) async {
    late String id;
    await tester.runAsync(() async {
      id = await libro.crearProducto('Azúcar', estado: EstadoProducto.activo);
    });
    await abrir(tester, const PantallaContar());
    expect(find.text('Por hoy está bien'), findsOneWidget);
    await tester.enterText(llave('buscar_contar'), 'azucar');
    await tester.pumpAndSettle();
    await tocar(tester, llave('buscar_$id'));
    expect(tester.widget<Text>(llave('cantidad')).data, '?');
    await tocar(tester, llave('uno_menos'));
    expect(tester.widget<Text>(llave('cantidad')).data, '?');
    expect(await tester.runAsync(() => libro.stock(id)), isNull);
    await tocar(tester, llave('uno_mas'));
    expect(tester.widget<Text>(llave('cantidad')).data, '1');
    await tocar(tester, llave('uno_menos'));
    expect(find.text('No queda ninguno'), findsOneWidget);
    await tocar(tester, llave('anotar_conteo'));
    expect(await tester.runAsync(() => libro.stock(id)), 0);
  });
}
