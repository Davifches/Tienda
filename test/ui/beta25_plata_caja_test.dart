// Poner, sacar, prestar, salir un rato y la caja que avisa.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/caja_hoy.dart';
import 'package:tienda/ui/contar_caja.dart';
import 'package:tienda/ui/fiado.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/plata_caja.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';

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

  int plata(String s) {
    final neg = s.contains('−') || s.trimLeft().startsWith('-');
    final n = s.replaceAll(RegExp(r'[^0-9,]'), '');
    final p = n.split(',');
    final c = int.parse(p[0]) * 100 + (p.length > 1 ? int.parse(p[1]) : 0);
    return neg ? -c : c;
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

  Future<void> mas(WidgetTester tester, int d) async {
    final boton = find.byKey(Key('mas_$d'));
    await tester.ensureVisible(boton);
    await tester.pumpAndSettle();
    await tester.tap(boton);
    await tester.pump();
  }

  testWidgets('la columna suma con los cuatro tipos y con una anulación', (tester) async {
    String? saco;
    await tester.runAsync(() async {
      await libro.registrarConteoCaja(
        20000,
        momento: MomentoCaja.abrir,
        billetes: {20000: 1},
      );
      ahora = DateTime(2026, 12, 17, 9).millisecondsSinceEpoch;
      await libro.registrarPlataCajon(QuePlata.puso, 5000, billetes: {5000: 1});
      final ana = await libro.crearCuenta('Ana');
      ahora = DateTime(2026, 12, 17, 10).millisecondsSinceEpoch;
      await libro.registrarPlataCajon(QuePlata.presto, 3000, cuentaId: ana);
      ahora = DateTime(2026, 12, 17, 11).millisecondsSinceEpoch;
      await libro.registrarPlataCajon(QuePlata.devolvio, 1000, cuentaId: ana);
      ahora = DateTime(2026, 12, 17, 12).millisecondsSinceEpoch;
      saco = await libro.registrarPlataCajon(QuePlata.saco, 2000, nota: 'pan');
      ahora = DateTime(2026, 12, 17, 13).millisecondsSinceEpoch;
    });
    await montar(tester, const PantallaCajaHoy());
    expect(monto(tester, 'empece'), 'Bs 200,00');
    expect(monto(tester, 'puso'), '+ Bs 50,00');
    expect(monto(tester, 'devolvieron'), '+ Bs 10,00');
    expect(monto(tester, 'saco'), '− Bs 20,00');
    expect(monto(tester, 'presto'), '− Bs 30,00');
    final suma = plata(monto(tester, 'empece')) +
        plata(monto(tester, 'puso')) +
        plata(monto(tester, 'devolvieron')) +
        plata(monto(tester, 'saco')) +
        plata(monto(tester, 'presto'));
    expect(suma, plata(monto(tester, 'caja_esperada')));
    expect(monto(tester, 'caja_esperada'), 'Bs 210,00');
    expect(find.text('Sacaste plata · pan'), findsOneWidget);
    expect(find.text('Prestaste · Ana'), findsOneWidget);
    expect(find.textContaining('12:00'), findsWidgets);

    final anular = find.byKey(Key('anular_$saco'));
    await tester.scrollUntilVisible(anular, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(anular);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'me equivoqué');
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('saco')), findsNothing);
    expect(find.text('12:00 · anulado'), findsOneWidget);
    final otra = plata(monto(tester, 'empece')) +
        plata(monto(tester, 'puso')) +
        plata(monto(tester, 'devolvieron')) +
        plata(monto(tester, 'presto'));
    expect(otra, plata(monto(tester, 'caja_esperada')));
    expect(monto(tester, 'caja_esperada'), 'Bs 230,00');
    await tester.pump(const Duration(seconds: 11));
  });

  testWidgets('prestar y devolver no es fiado', (tester) async {
    await tester.runAsync(
      () => libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir, billetes: {10000: 1}),
    );
    await montar(tester, const PantallaPlataCaja());
    expect(find.text('Nadie te debe un préstamo'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const Key('devolvieron_plata'))).onPressed, isNull);

    await tester.tap(find.byKey(const Key('preste_plata')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('agregar_persona')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    await mas(tester, 1000);
    await tester.tap(find.byKey(const Key('anotar_plata')));
    await tester.pumpAndSettle();
    expect(find.text('Le prestaste a Ana Bs 10'), findsOneWidget);
    expect(find.text('Te deben de préstamos'), findsOneWidget);
    expect(find.text('Falta Bs 10'), findsOneWidget);

    final ana = await tester.runAsync(() async {
      final c = await libro.cuentasClientes();
      return c.single;
    });
    expect(await tester.runAsync(() => libro.saldoCuenta(ana!.id)), 0);
    expect(await tester.runAsync(() => libro.prestadoA(ana!.id)), 1000);

    quitarAviso(tester.element(find.byType(PantallaPlataCaja)));
    await tester.pumpWidget(const SizedBox());
    await montar(tester, PantallaCuenta(cuenta: ana!));
    expect(monto(tester, 'saldo'), 'Bs 0,00');
    expect(monto(tester, 'prestamo_aparte'), 'Además le prestaste Bs 10');
    expect(find.text('Debe'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaFiado());
    expect(find.text('No debe nada'), findsOneWidget);
    expect(find.textContaining('Debe Bs'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaInicio());
    expect(find.text('Nadie debe'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaPlataCaja());
    await tester.tap(find.byKey(Key('prestamo_${ana.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Todo: Bs 10'), findsOneWidget);
    await tester.tap(find.byKey(const Key('todo_devolucion')));
    await tester.pumpAndSettle();
    expect(monto(tester, 'total_plata'), 'Bs 10');
    await tester.tap(find.byKey(const Key('anotar_plata')));
    await tester.pumpAndSettle();
    expect(find.text('Ana te devolvió Bs 10'), findsOneWidget);
    expect(find.text('Nadie te debe un préstamo'), findsOneWidget);
    expect(await tester.runAsync(() => libro.prestadoA(ana.id)), 0);
    quitarAviso(tester.element(find.byType(PantallaPlataCaja)));
  });

  testWidgets('si saca más de lo que hay, pregunta una vez y se puede seguir', (tester) async {
    await tester.runAsync(
      () => libro.registrarConteoCaja(2000, momento: MomentoCaja.abrir, billetes: {2000: 1}),
    );
    await montar(tester, const PantallaPlataCaja());
    await tester.tap(find.byKey(const Key('saque_plata')));
    await tester.pumpAndSettle();
    await mas(tester, 5000);
    await tester.ensureVisible(find.byKey(const Key('nota_saco')));
    await tester.enterText(find.byKey(const Key('nota_saco')), 'pasaje');
    await tester.tap(find.byKey(const Key('anotar_plata')));
    await tester.pumpAndSettle();
    expect(find.text('En la caja debería haber Bs 20. ¿Anotar igual?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('anotar_igual')));
    await tester.pumpAndSettle();
    expect(find.text('Anoté que sacaste Bs 50'), findsOneWidget);
    quitarAviso(tester.element(find.byType(PantallaPlataCaja)));
    await tester.pump(const Duration(seconds: 11));
  });

  testWidgets('salir y volver dos veces, y vender no se frena', (tester) async {
    await tester.runAsync(() async {
      ahora = DateTime(2026, 12, 17, 8, 10).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
    });
    ahora = DateTime(2026, 12, 17, 9).millisecondsSinceEpoch;
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('Abriste 08:10'), findsOneWidget);
    ahora = DateTime(2026, 12, 17, 12, 30).millisecondsSinceEpoch;
    await tester.tap(find.byKey(const Key('salgo_un_rato')));
    await tester.pumpAndSettle();
    expect(find.text('CERRADO UN RATO desde las 12:30'), findsOneWidget);
    expect(find.text('No hace falta contar la plata.'), findsOneWidget);
    expect(find.byKey(const Key('ya_volvi')), findsOneWidget);
    expect(find.byKey(const Key('cerrar_caja')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaInicio());
    expect(find.text('Cerrado un rato desde las 12:30'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ir_vender')));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaVender), findsOneWidget);
    Navigator.of(tester.element(find.byType(PantallaVender))).pop();
    await tester.pumpAndSettle();

    ahora = DateTime(2026, 12, 17, 15).millisecondsSinceEpoch;
    await tester.tap(find.byKey(const Key('ya_volvi')));
    await tester.pumpAndSettle();
    expect(find.text('Abierto desde las 08:10'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaCajaHoy());
    ahora = DateTime(2026, 12, 17, 16).millisecondsSinceEpoch;
    await tester.tap(find.byKey(const Key('salgo_un_rato')));
    await tester.pumpAndSettle();
    expect(find.text('CERRADO UN RATO desde las 16:00'), findsOneWidget);
    ahora = DateTime(2026, 12, 17, 17).millisecondsSinceEpoch;
    await tester.tap(find.byKey(const Key('ya_volvi')));
    await tester.pumpAndSettle();
    expect(find.text('ABIERTO desde las 08:10'), findsOneWidget);
    expect(
      find.text('Abriste 08:10 · Saliste 12:30 · Volviste 15:00 · Saliste 16:00 · Volviste 17:00'),
      findsOneWidget,
    );
  });

  testWidgets('abrir otra vez pregunta si hay lo mismo', (tester) async {
    await tester.runAsync(() async {
      ahora = DateTime(2026, 12, 17, 8).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(
        13000,
        momento: MomentoCaja.abrir,
        billetes: {10000: 1, 2000: 1, 1000: 1},
      );
      ahora = DateTime(2026, 12, 17, 20).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(
        13000,
        momento: MomentoCaja.cerrar,
        billetes: {10000: 1, 2000: 1, 1000: 1},
      );
    });
    ahora = DateTime(2026, 12, 17, 20, 30).millisecondsSinceEpoch;
    await montar(tester, const PantallaCajaHoy());
    await tester.tap(find.byKey(const Key('abrir_caja')));
    await tester.pumpAndSettle();
    expect(find.text('Al cerrar contaste Bs 130. ¿Hay lo mismo?'), findsOneWidget);
    expect(find.byType(PantallaContarCaja), findsNothing);
    await tester.tap(find.byKey(const Key('hay_lo_mismo')));
    await tester.pumpAndSettle();
    expect(find.text('ABIERTO desde las 20:30'), findsOneWidget);
    final bills = await tester.runAsync(() async {
      final lista = await libro.conteosCajaEntre(0, ahora + 1);
      return lista.last;
    });
    expect(bills!.momento, MomentoCaja.abrir);
    expect(bills.centavos, 13000);
    expect(bills.billetes, {10000: 1, 2000: 1, 1000: 1});
    quitarAviso(tester.element(find.byType(PantallaCajaHoy)));

    await tester.runAsync(() async {
      ahora = DateTime(2026, 12, 17, 21).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(13000, momento: MomentoCaja.cerrar);
      ahora = DateTime(2026, 12, 17, 21, 10).millisecondsSinceEpoch;
      await libro.registrarPlataCajon(QuePlata.puso, 1000);
    });
    ahora = DateTime(2026, 12, 17, 21, 20).millisecondsSinceEpoch;
    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaCajaHoy());
    await tester.tap(find.byKey(const Key('abrir_caja')));
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto empezás hoy?'), findsOneWidget);
    expect(find.textContaining('¿Hay lo mismo?'), findsNothing);
  });

  testWidgets('la caja baja se avisa en Inicio y en Caja', (tester) async {
    await tester.runAsync(
      () => libro.registrarConteoCaja(2000, momento: MomentoCaja.abrir, billetes: {2000: 1}),
    );
    ahora = DateTime(2026, 12, 17, 9).millisecondsSinceEpoch;
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('Queda poca plata en la caja: Bs 20.'), findsOneWidget);
    expect(find.text('Más o menos: si no coincide, contá la caja.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaInicio());
    expect(find.text('Queda poca plata en la caja: Bs 20.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('aviso_caja')));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaCajaHoy), findsOneWidget);
  });

  testWidgets('letra al 200 % en 360×800 no se corta', (tester) async {
    await tester.runAsync(
      () => libro.registrarConteoCaja(5000, momento: MomentoCaja.abrir, billetes: {5000: 1}),
    );
    await montar(tester, const PantallaPlataCaja(), grande: true);
    await sinCorte(tester);
    await tester.tap(find.byKey(const Key('puse_plata')));
    await tester.pumpAndSettle();
    await sinCorte(tester);
    await tester.tap(find.byKey(const Key('escribir_monto')));
    await tester.pumpAndSettle();
    await sinCorte(tester);
    expect(tester.getRect(find.byKey(const Key('anotar_plata'))).bottom, lessThanOrEqualTo(800));

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaCajaHoy(), grande: true);
    await sinCorte(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('salgo_un_rato')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await sinCorte(tester);

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaInicio(), grande: true);
    await sinCorte(tester);
  });
}
