// Pantalla «Fiado»: saldos calculados, ordenados por deuda, y «Me pagó» anota un cobro.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/anotar_fiado.dart';
import 'package:tienda/ui/fiado.dart';
import 'package:tienda/ui/fiado_piezas.dart';
import 'package:tienda/ui/piezas/avisos.dart';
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
    tester.view.physicalSize = const Size(1080, 4400);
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
    expect(find.text('Debe Bs 30,00'), findsOneWidget);
    expect(find.text('Debe Bs 10,00'), findsOneWidget);
    expect(find.byType(InicialPersona), findsNWidgets(2));
  });

  Future<void> tocar(WidgetTester tester, Finder f) async {
    if (f.evaluate().isEmpty) {
      await tester.scrollUntilVisible(f, 300, scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first);
    }
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pumpAndSettle();
  }

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pumpAndSettle();
    }
    // Vuelve arriba: lo de más abajo se había tocado con ensureVisible.
    final lista = find.byType(ListView);
    if (lista.evaluate().isNotEmpty) {
      await tester.drag(lista.first, const Offset(0, 3000));
      await tester.pumpAndSettle();
    }
  }

  Finder llave(String k) => find.byKey(Key(k));

  Future<void> cerrarAviso(WidgetTester tester) async {
    final s = find.byType(Scaffold);
    if (s.evaluate().isEmpty) return;
    quitarAviso(tester.element(s.first));
    await tester.pump();
  }

  testWidgets('con la lista vacía «Agregar persona» está a la vista', (tester) async {
    await abrir(tester, const PantallaFiado());
    expect(llave('agregar_persona'), findsOneWidget);
    expect(find.text('Agregar persona'), findsOneWidget);
    expect(find.text('Ahora nadie te debe nada.'), findsOneWidget);
  });

  testWidgets('quien no debe queda abajo y dice «No debe nada»', (tester) async {
    await tester.runAsync(datos);
    await tester.runAsync(() => libro.registrarCobro(c1, 1000));
    await abrir(tester, const PantallaFiado());
    expect(
      tester.getTopLeft(find.text('Cliente 2')).dy,
      lessThan(tester.getTopLeft(find.text('Cliente 1')).dy),
    );
    expect(find.text('No debe nada'), findsOneWidget);
    expect(find.text('Debe Bs 30,00'), findsOneWidget);
    expect(find.text('Ya pagaron'), findsNothing);
    expect(find.text('Al día'), findsNothing);
  });

  testWidgets('Agregar persona solo pide el nombre y desde ella se anota el fiado', (tester) async {
    await abrir(tester, const PantallaFiado());
    await tocar(tester, llave('agregar_persona'));
    await tester.enterText(llave('nombre_persona'), 'Juana Pérez');
    await tester.pumpAndSettle();
    await tocar(tester, llave('guardar_persona'));
    expect(find.text('No debe nada'), findsWidgets);
    expect(tester.widget<FilledButton>(llave('me_pago')).onPressed, isNull);
    await tocar(tester, llave('anotar_fiado_cuenta'));
    await tester.enterText(llave('monto_fiado'), '25,5');
    await tester.pumpAndSettle();
    await tocar(tester, llave('siguiente_cuanto'));
    await tocar(tester, llave('guardar_fiado'));
    await esperar(tester);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 25,50');
    expect(find.text('Anoté lo que se llevó Juana Pérez'), findsOneWidget);
    final cuentas = await tester.runAsync(() => libro.saldosClientes());
    final j = cuentas!.firstWhere((c) => c.cuenta.nombre == 'Juana Pérez');
    expect(j.saldoCentavos, 2550);
    await cerrarAviso(tester);
  });

  testWidgets('un nombre parecido avisa «Ya está…» antes de crear otro', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, const PantallaAnotarFiado());
    await tester.enterText(llave('buscar_persona'), 'cliente  1');
    await tester.pumpAndSettle();
    await tocar(tester, llave('persona_nueva'));
    expect(find.text('Ya está Cliente 1'), findsOneWidget);
    expect(find.text('¿Es la misma persona?'), findsOneWidget);
    await tocar(tester, llave('es_la_misma'));
    expect(find.text('Fiado de Cliente 1'), findsOneWidget);
    final n = await tester.runAsync(() async => (await libro.cuentasClientes()).length);
    expect(n, 2); // no se creó otra
  });

  testWidgets('«No me acuerdo» guarda la deuda con la fecha marcada para revisar', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, PantallaAnotarFiado(cuentaFija: CuentaVista(c1, 'Cliente 1', false)));
    await tester.enterText(llave('monto_fiado'), '40');
    await tester.pumpAndSettle();
    await tocar(tester, llave('siguiente_cuanto'));
    await tocar(tester, llave('dia_no_me_acuerdo'));
    await tocar(tester, llave('guardar_fiado'));
    expect(find.text('Fiado anotado'), findsOneWidget);
    final movs = await tester.runAsync(() => libro.movimientosDeCuenta(c1));
    expect(movs!.where((m) => m.fechaDudosa).length, 1);
    expect(await tester.runAsync(() => libro.saldoCuenta(c1)), 5000);
  });

  testWidgets('volver con algo escrito pregunta antes de perderlo', (tester) async {
    await abrir(tester, const PantallaAnotarFiado());
    await tester.enterText(llave('buscar_persona'), 'Pedro');
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tocar(tester, llave('seguir_aca'));
    expect(find.text('¿Quién se llevó la mercadería?'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tocar(tester, llave('salir_igual'));
    expect(find.text('¿Quién se llevó la mercadería?'), findsNothing);
  });

  testWidgets('Me pagó: marca solo un fiado, confirma, y baja solo ese', (tester) async {
    await tester.runAsync(datos);
    final antes = await tester.runAsync(() => libro.fiadosPendientes(c2));
    expect(antes!.length, 1);
    await tester.runAsync(() => libro.registrarFiado(c2, montoSuelto: 500, fecha: ahora - 86400000));
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(c2, 'Cliente 2', false)));
    await esperar(tester);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 35,00');
    await tocar(tester, llave('me_pago'));
    final pend = await tester.runAsync(() => libro.fiadosPendientes(c2));
    final chico = pend!.firstWhere((f) => f.montoCentavos == 500);
    await tocar(tester, llave('fiado_${chico.grupoId}'));
    expect(tester.widget<Text>(llave('suma_pago')).data, 'Bs 5,00');
    await tocar(tester, llave('pago_billetes'));
    expect(find.text('¿Anotar este pago?'), findsOneWidget);
    await tocar(tester, llave('confirmar_pago'));
    await esperar(tester);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 30,00');
    expect(find.text('Cliente 2 te pagó Bs 5,00'), findsOneWidget);
    expect(find.text('Todavía debe Bs 30,00'), findsOneWidget);
    final queda = await tester.runAsync(() => libro.fiadosPendientes(c2));
    expect(queda!.single.montoCentavos, 3000);
    await cerrarAviso(tester);
  });

  testWidgets('Me pagó: «Todo» y «Pagó una parte» con monto, por QR', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(c2, 'Cliente 2', false)));
    await esperar(tester);
    await tocar(tester, llave('me_pago'));
    await tocar(tester, llave('pago_todo'));
    expect(tester.widget<Text>(llave('suma_pago')).data, 'Bs 30,00');
    await tocar(tester, llave('pago_parte'));
    await tester.enterText(llave('monto_parte'), '12,5');
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(llave('suma_pago')).data, 'Bs 12,50');
    await tocar(tester, llave('pago_qr'));
    await tocar(tester, llave('confirmar_pago'));
    await esperar(tester);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 17,50');
    expect(find.text('Me pagó en QR'), findsOneWidget);
    expect(find.text('Cliente 2 te pagó Bs 12,50'), findsOneWidget);
    expect(find.text('Todavía debe Bs 17,50'), findsOneWidget);
    await cerrarAviso(tester);
  });

  testWidgets('Me pagó: más de lo que falta avisa y no anota nada', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(c1, 'Cliente 1', false)));
    await esperar(tester);
    await tocar(tester, llave('me_pago'));
    await tocar(tester, llave('pago_todo'));
    await tocar(tester, llave('pago_parte'));
    await tester.enterText(llave('monto_parte'), '99');
    await tester.pumpAndSettle();
    await tocar(tester, llave('pago_billetes'));
    expect(find.textContaining('más de lo que falta'), findsOneWidget);
    expect(await tester.runAsync(() => libro.saldoCuenta(c1)), 1000);
    await cerrarAviso(tester);
  });

  testWidgets('Me pagó: volver con algo marcado pregunta antes', (tester) async {
    await tester.runAsync(datos);
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(c1, 'Cliente 1', false)));
    await esperar(tester);
    await tocar(tester, llave('me_pago'));
    await tocar(tester, llave('pago_todo'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
  });

  testWidgets('Anular un pago desde la cuenta: pide motivo y el fiado vuelve a quedar pendiente', (tester) async {
    await tester.runAsync(datos);
    final cobro = await tester.runAsync(() => libro.registrarPago(c1));
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(c1, 'Cliente 1', false)));
    await esperar(tester);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 0,00');
    await tocar(tester, llave('anular_$cobro'));
    // Sin motivo no deja anular.
    expect(tester.widget<FilledButton>(llave('confirmar_anular')).onPressed, isNull);
    await tester.enterText(llave('motivo'), 'me equivoqué de persona');
    await tester.pumpAndSettle();
    await tocar(tester, llave('confirmar_anular'));
    await esperar(tester);
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 10,00');
    expect((await tester.runAsync(() => libro.fiadosPendientes(c1)))!.length, 1);
    await cerrarAviso(tester);
  });

  testWidgets('Anular un fiado de varios productos avisa y anula el grupo entero', (tester) async {
    await tester.runAsync(datos);
    final g = await tester.runAsync(() => libro.registrarFiado(c1, montoSuelto: 300));
    final p2 = await tester.runAsync(() => libro.crearProducto('Azúcar', estado: EstadoProducto.activo));
    await tester.runAsync(() => libro.nuevoPrecio(p2!, esVenta: true, centavos: 700));
    final g2 = await tester.runAsync(() => libro.registrarFiado(c1, cantidades: {p2!: 1}, montoSuelto: 200));
    final pend = await tester.runAsync(() => libro.fiadosPendientes(c1));
    final uno = pend!.firstWhere((f) => f.grupoId == g2);
    await abrir(tester, PantallaCuenta(cuenta: CuentaVista(c1, 'Cliente 1', false)));
    await esperar(tester);
    await tocar(tester, llave('anular_${uno.id}'));
    expect(find.textContaining('Esta venta tenía 2 productos'), findsOneWidget);
    await tester.enterText(llave('motivo'), 'mal anotado');
    await tester.pumpAndSettle();
    await tocar(tester, llave('confirmar_anular'));
    await esperar(tester);
    // Quedan el fiado de antes (10) y el primero suelto (3).
    expect(tester.widget<Text>(llave('saldo')).data, 'Bs 13,00');
    expect(g, isNotNull);
    await cerrarAviso(tester);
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
