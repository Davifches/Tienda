// Beta 2.4: fiado como contactos, deuda vieja del cuaderno y el pago en partes.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/del_cuaderno.dart';
import 'package:tienda/ui/fiado.dart';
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
    Size tamano = const Size(1080, 4400),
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

  late String ana, luis, arroz;
  Future<void> gente() async {
    arroz = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(arroz, esVenta: true, centavos: 500);
    ana = await libro.crearCuenta('Ana Pérez');
    luis = await libro.crearCuenta('Luis');
    await libro.registrarFiado(ana, montoSuelto: 3500);
  }

  testWidgets('el buscador ignora tildes y mayúsculas, y primero va quien debe', (tester) async {
    await tester.runAsync(gente);
    await abrir(tester, const PantallaFiado());
    expect(
      tester.getTopLeft(find.text('Ana Pérez')).dy,
      lessThan(tester.getTopLeft(find.text('Luis')).dy),
    );
    expect(find.text('Debe Bs 35,00'), findsOneWidget);
    expect(find.text('No debe nada'), findsOneWidget);

    await tester.enterText(llave('buscar_fiado'), 'PEREZ');
    await tester.pumpAndSettle();
    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.text('Luis'), findsNothing);

    await tester.enterText(llave('buscar_fiado'), 'luís');
    await tester.pumpAndSettle();
    expect(find.text('Luis'), findsOneWidget);
    expect(find.text('Ana Pérez'), findsNothing);
  });

  testWidgets('un nombre parecido pregunta, y «es otra» sí crea a la persona', (tester) async {
    await tester.runAsync(gente);
    await abrir(tester, const PantallaFiado());
    await tocar(tester, llave('agregar_persona'));
    await tester.enterText(llave('nombre_persona'), 'ana perez');
    await tester.pumpAndSettle();
    await tocar(tester, llave('guardar_persona'));
    expect(find.text('Ya está Ana Pérez'), findsOneWidget);
    expect(find.text('¿Es la misma persona?'), findsOneWidget);
    await tocar(tester, llave('es_la_misma'));
    expect(find.text('Ana Pérez'), findsWidgets);
    expect(await tester.runAsync(() async => (await libro.cuentasClientes()).length), 2);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, llave('agregar_persona'));
    await tester.enterText(llave('nombre_persona'), 'Ana Perez');
    await tester.pumpAndSettle();
    await tocar(tester, llave('guardar_persona'));
    await tocar(tester, llave('es_otra'));
    expect(find.text('Ana Perez'), findsWidgets);
    expect(await tester.runAsync(() async => (await libro.cuentasClientes()).length), 3);
    await cerrarAviso(tester);
  });

  testWidgets('dos toques al guardar una persona anotan una sola', (tester) async {
    await abrir(tester, const PantallaFiado());
    await tocar(tester, llave('agregar_persona'));
    await tester.enterText(llave('nombre_persona'), 'Nueva');
    await tester.pumpAndSettle();
    await tester.tap(llave('guardar_persona'));
    await tester.tap(llave('guardar_persona'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() async => (await libro.cuentasClientes()).length), 1);
    expect(find.text('No debe nada'), findsWidgets);
  });

  testWidgets('el cuaderno suma varios renglones de una vez y no es venta de hoy', (tester) async {
    int? cajaAntes;
    await tester.runAsync(() async {
      await gente();
      await libro.registrarConteoCaja(8000);
      cajaAntes = await libro.cajaEsperada();
    });
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(ana, 'Ana Pérez', false)));
    await tocar(tester, llave('del_cuaderno'));
    expect(
      find.text('Esto es deuda vieja: no cuenta como venta de hoy'),
      findsOneWidget,
    );
    expect(find.textContaining('Renglón'), findsNothing);
    await tocar(tester, llave('agregar_monto'));
    await tester.enterText(llave('monto_0'), '15');
    await tester.pumpAndSettle();
    await tocar(tester, llave('agregar_productos'));
    await tocar(tester, llave('producto_$arroz'));
    await tocar(tester, llave('mas_$arroz'));
    await tocar(tester, llave('listo_varios'));
    expect(tester.widget<Text>(llave('total_cuaderno')).data, 'Total: Bs 25,00');

    await tester.tap(llave('guardar_cuaderno'));
    await tester.tap(llave('guardar_cuaderno'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(PantallaDelCuaderno), findsNothing);
    expect(find.text('Anoté la deuda vieja'), findsOneWidget);
    expect(find.text('Ana Pérez debe Bs 60,00'), findsOneWidget);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 60,00');
    final movs = await tester.runAsync(() => libro.movimientosDeCuenta(ana));
    final viejos = movs!.where((m) => m.nota == notaDelCuaderno && !m.anulado);
    expect(viejos.length, 2);
    expect(viejos.fold<int>(0, (s, m) => s + m.montoCentavos), 2500);
    expect(await tester.runAsync(() => libro.cajaEsperada()), cajaAntes);
    expect(await tester.runAsync(() => libro.saldoCuenta(ana)), 6000);

    await tocar(tester, llave('me_equivoque_cuaderno'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => libro.saldoCuenta(ana)), 3500);
    await cerrarAviso(tester);
  });

  testWidgets('salir del cuaderno con un renglón pregunta', (tester) async {
    await tester.runAsync(gente);
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(ana, 'Ana Pérez', false)));
    await tocar(tester, llave('del_cuaderno'));
    await tocar(tester, llave('agregar_monto'));
    await tester.enterText(llave('monto_0'), '8');
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tocar(tester, llave('seguir_aca'));
    expect(find.text('Esto es deuda vieja: no cuenta como venta de hoy'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, llave('salir_igual'));
    expect(find.text('Esto es deuda vieja: no cuenta como venta de hoy'), findsNothing);
    expect(await tester.runAsync(() => libro.saldoCuenta(ana)), 3500);
  });

  testWidgets('una parte se lee antes de guardar y un doble toque anota un pago', (tester) async {
    await tester.runAsync(gente);
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(ana, 'Ana Pérez', false)));
    expect(tester.widget<FilledButton>(llave('me_pago')).onPressed, isNotNull);
    await tocar(tester, llave('me_pago'));
    expect(find.text('Todo (Bs 35,00)'), findsOneWidget);
    expect(find.text('Una parte'), findsOneWidget);
    await tocar(tester, llave('pago_parte'));
    await tester.enterText(llave('monto_parte'), '20');
    await tester.pumpAndSettle();
    expect(find.text('Paga Bs 20,00. Queda debiendo Bs 15,00.'), findsOneWidget);
    await tester.tap(llave('pago_billetes'));
    await tester.tap(llave('pago_billetes'), warnIfMissed: false);
    await tester.tap(llave('pago_qr'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.textContaining('Paga Bs 20,00. Queda debiendo Bs 15,00.'), findsWidgets);
    await tocar(tester, llave('confirmar_pago'));
    await tester.pumpAndSettle();
    expect(find.text('Ana Pérez te pagó Bs 20,00'), findsOneWidget);
    expect(find.text('Todavía debe Bs 15,00'), findsOneWidget);
    final n = await tester.runAsync(() async {
      final f = await db
          .customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'cobro'")
          .getSingle();
      return f.read<int>('n');
    });
    expect(n, 1);
    expect(await tester.runAsync(() => libro.saldoCuenta(ana)), 1500);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 15,00');

    await tocar(tester, llave('me_equivoque_pago'));
    await tester.pumpAndSettle();
    expect(await tester.runAsync(() => libro.saldoCuenta(ana)), 3500);
    await cerrarAviso(tester);
  });

  testWidgets('quien no debe tiene «Me pagó» apagado', (tester) async {
    await tester.runAsync(gente);
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(luis, 'Luis', false)));
    expect(tester.widget<FilledButton>(llave('me_pago')).onPressed, isNull);
    expect(find.text('No debe nada, así que este botón está apagado.'), findsOneWidget);
    expect(llave('del_cuaderno'), findsOneWidget);
    expect(llave('anotar_fiado_cuenta'), findsOneWidget);
  });

  testWidgets('letra al 200 % en 360×800: lista, persona, pago y cuaderno', (tester) async {
    await tester.runAsync(() async {
      await gente();
      await libro.crearCuenta('María de los Ángeles Quispe Fernández');
    });
    const chico = Size(360, 800);
    await abrir(tester, const PantallaFiado(), tamano: chico, pixel: 1, escala: 2);
    expect(tester.takeException(), isNull);
    expect(MediaQuery.textScalerOf(tester.element(llave('buscar_fiado'))).scale(1), 2);
    final buscar = tester.getRect(llave('buscar_fiado'));
    final agregar = tester.getRect(llave('agregar_persona'));
    expect(buscar.right, lessThanOrEqualTo(360));
    expect(agregar.right, lessThanOrEqualTo(360));
    expect(agregar.height, greaterThanOrEqualTo(60));

    await tocar(tester, find.text('María de los Ángeles Quispe Fernández'));
    expect(tester.takeException(), isNull);
    expect(find.text('María de los Ángeles Quispe Fernández'), findsOneWidget);
    final anotar = tester.getRect(llave('anotar_fiado_cuenta'));
    expect(anotar.right, lessThanOrEqualTo(360));
    expect(anotar.bottom, lessThanOrEqualTo(800));
    expect(anotar.height, greaterThanOrEqualTo(60));

    await tester.runAsync(() => libro.registrarFiado(ana, montoSuelto: 100));
    await tester.pumpWidget(const SizedBox());
    await abrir(
      tester,
      PantallaCuenta(cuenta: CuentaVista(ana, 'Ana Pérez', false)),
      tamano: chico,
      pixel: 1,
      escala: 2,
    );
    await tocar(tester, llave('me_pago'));
    expect(tester.takeException(), isNull);
    final todo = tester.getRect(llave('pago_todo'));
    expect(todo.right, lessThanOrEqualTo(360));
    expect(find.text('Una parte'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, llave('del_cuaderno'));
    expect(find.text('Esto es deuda vieja: no cuenta como venta de hoy'), findsOneWidget);
    await tester.scrollUntilVisible(
      llave('guardar_cuaderno'),
      200,
      scrollable: find.descendant(
        of: find.byType(PantallaDelCuaderno),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              (widget.axisDirection == AxisDirection.down ||
                  widget.axisDirection == AxisDirection.up),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final guardar = tester.getRect(llave('guardar_cuaderno'));
    expect(guardar.right, lessThanOrEqualTo(360));
    expect(guardar.bottom, lessThanOrEqualTo(800));
    expect(guardar.height, greaterThanOrEqualTo(60));
  });
}
