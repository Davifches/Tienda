// Beta 2.4: abrir y cerrar la caja, conteo por billete, paso del día.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/caja_hoy.dart';
import 'package:tienda/ui/contar_caja.dart';
import 'package:tienda/ui/gasto.dart';
import 'package:tienda/ui/historial.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/piezas/estilo.dart';
import 'package:tienda/ui/piezas/paso_caja.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = DateTime(2026, 12, 15, 9).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 15, 9).millisecondsSinceEpoch;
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

  Future<int> conteos() async {
    final f = await db.customSelect('SELECT count(*) AS n FROM conteos_caja').getSingle();
    return f.read<int>('n');
  }

  Future<int> gastos() async {
    final f = await db
        .customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'gasto'")
        .getSingle();
    return f.read<int>('n');
  }

  Future<void> mas(WidgetTester tester, int denominacion, [int veces = 1]) async {
    final boton = find.byKey(Key('mas_$denominacion'));
    await tester.ensureVisible(boton);
    await tester.pumpAndSettle();
    for (var i = 0; i < veces; i++) {
      await tester.tap(boton);
      await tester.pump();
    }
  }

  testWidgets('contar por billete suma y abrir guarda los billetes', (tester) async {
    await montar(tester, const PantallaContarCaja(momento: MomentoCaja.abrir));
    final billete = tester.widget<Container>(find.byKey(const Key('dibujo_20000')));
    final moneda = tester.widget<Container>(find.byKey(const Key('dibujo_50')));
    expect((billete.decoration as BoxDecoration).shape, BoxShape.rectangle);
    expect((moneda.decoration as BoxDecoration).shape, BoxShape.circle);

    await mas(tester, 5000); // Bs 50
    await mas(tester, 2000); // Bs 20
    await mas(tester, 1000); // Bs 10
    await mas(tester, 500); // Bs 5
    expect(tester.widget<Text>(find.byKey(const Key('subtotal_5000'))).data, 'Bs 50,00');
    expect(tester.widget<Text>(find.byKey(const Key('total_conteo'))).data, 'Bs 85,00');
    // El total sigue a la vista aunque se baje hasta la última moneda.
    await tester.ensureVisible(find.byKey(const Key('mas_10')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('total_conteo')), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('total_conteo'))).top, greaterThanOrEqualTo(0));

    await tester.tap(find.byKey(const Key('anotar_conteo')));
    await tester.pumpAndSettle();
    expect(find.text('Caja abierta con Bs 85,00'), findsOneWidget);
    final filas = await tester.runAsync(
      () => db.customSelect(
        'SELECT momento FROM conteos_caja',
      ).get(),
    );
    expect(filas!.single.read<String>('momento'), 'abrir');
    final billetes = await tester.runAsync(
      () => db.customSelect(
        'SELECT denominacion_centavos AS d, cantidad AS n FROM conteo_billetes ORDER BY d',
      ).get(),
    );
    expect(
      {for (final f in billetes!) f.read<int>('d'): f.read<int>('n')},
      {5000: 1, 2000: 1, 1000: 1, 500: 1},
    );
    await tester.pump(const Duration(seconds: 11));
    expect(find.text('Caja abierta con Bs 85,00'), findsNothing);
  });

  testWidgets('se puede escribir la cantidad y el total', (tester) async {
    await montar(tester, const PantallaContarCaja(momento: MomentoCaja.otro));
    await tester.ensureVisible(find.byKey(const Key('cantidad_20000')));
    await tester.tap(find.byKey(const Key('cantidad_20000')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo_cantidad')), '2');
    await tester.tap(find.byKey(const Key('listo_cantidad')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total_conteo'))).data, 'Bs 400,00');

    await tester.tap(find.text('Escribir el total nomás'));
    await tester.pumpAndSettle();
    for (final t in ['8', '5']) {
      await tester.ensureVisible(find.byKey(Key('tecla_$t')));
      await tester.tap(find.byKey(Key('tecla_$t')));
      await tester.pump();
    }
    expect(tester.widget<Text>(find.byKey(const Key('total_conteo'))).data, 'Bs 85,00');
    await tester.tap(find.byKey(const Key('anotar_conteo')));
    await tester.pumpAndSettle();
    final n = await tester.runAsync(
      () => db.customSelect('SELECT count(*) AS n FROM conteo_billetes').getSingle(),
    );
    expect(n!.read<int>('n'), 0);
    expect(await tester.runAsync(conteos), 1);
  });

  testWidgets('cerrar compara antes de guardar y no anota la diferencia', (tester) async {
    await tester.runAsync(() async {
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 1300);
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
      ahora = DateTime(2026, 12, 15, 11).millisecondsSinceEpoch;
      await libro.registrarVentaVarios({p: 1});
    });
    await montar(tester, const PantallaCajaHoy());
    expect(tester.widget<Text>(find.byKey(const Key('empece'))).data, 'Bs 100,00');
    expect(tester.widget<Text>(find.byKey(const Key('vendi'))).data, '+ Bs 13,00');
    expect(tester.widget<Text>(find.byKey(const Key('caja_esperada'))).data, 'Bs 113,00');

    await tester.tap(find.byKey(const Key('cerrar_caja')));
    await tester.pumpAndSettle();
    await mas(tester, 10000);
    await tester.tap(find.byKey(const Key('anotar_conteo')));
    await tester.pumpAndSettle();
    expect(find.text('Faltan Bs 13,00'), findsOneWidget);
    expect(await tester.runAsync(conteos), 1);
    expect(await tester.runAsync(gastos), 0);

    await tester.tap(find.byKey(const Key('ver_lo_anotado')));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaHistorial), findsOneWidget);
    Navigator.of(tester.element(find.byType(PantallaHistorial))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Faltan Bs 13,00'), findsOneWidget);
    expect(await tester.runAsync(conteos), 1);

    await tester.tap(find.byKey(const Key('contar_otra_vez')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('total_conteo'))).data, 'Bs 0,00');
    expect(await tester.runAsync(conteos), 1);

    await mas(tester, 10000);
    await tester.tap(find.byKey(const Key('anotar_conteo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('guardar_asi')));
    await tester.pumpAndSettle();
    expect(find.text('Faltan Bs 13,00'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('resumen_vendiste'))).data, 'Bs 13,00');
    expect(tester.widget<Text>(find.byKey(const Key('resumen_billetes'))).data, 'Bs 13,00');
    expect(tester.widget<Text>(find.byKey(const Key('resumen_gastos'))).data, 'Bs 0,00');
    expect(await tester.runAsync(conteos), 2);
    expect(await tester.runAsync(gastos), 0);
    final cierre = await tester.runAsync(() async {
      final lista = await libro.conteosCajaEntre(0, ahora + 1);
      return lista.last;
    });
    expect(cierre!.momento, MomentoCaja.cerrar);
    expect(cierre.centavos, 10000);
    expect(cierre.deberiaHaber, 11300);
    expect(cierre.diferencia, -1300);

    await tester.tap(find.byKey(const Key('listo_cierre')));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const Key('caja_esperada'))).data, 'Bs 100,00');
  });

  testWidgets('si cuadra, lo dice en verde y resume el día', (tester) async {
    await tester.runAsync(() async {
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 1300);
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
      ahora = DateTime(2026, 12, 15, 11).millisecondsSinceEpoch;
      await libro.registrarVentaVarios({p: 1});
      final cliente = await libro.crearCuenta('Cliente 1');
      await libro.registrarVentaVarios(
        {p: 1},
        tipo: TipoSalida.fiado,
        cuentaId: cliente,
      );
      await libro.registrarVentaVarios({p: 1}, medio: MedioPago.qr);
      await libro.registrarGasto(300, nota: 'Luz');
    });
    await montar(tester, const PantallaContarCaja(momento: MomentoCaja.cerrar));
    await tester.tap(find.text('Escribir el total nomás'));
    await tester.pumpAndSettle();
    // 100 + 13 − 3 = 110. El fiado y el QR no están en el cajón.
    for (final t in ['1', '1', '0']) {
      await tester.ensureVisible(find.byKey(Key('tecla_$t')));
      await tester.tap(find.byKey(Key('tecla_$t')));
    }
    await tester.tap(find.byKey(const Key('anotar_conteo')));
    await tester.pumpAndSettle();
    final cuadra = tester.widget<Text>(find.byKey(const Key('cuadra')));
    expect(cuadra.data, '¡Cuadra!');
    expect(cuadra.style!.color, Estilo.cobrar);
    expect(tester.widget<Text>(find.byKey(const Key('resumen_vendiste'))).data, 'Bs 26,00');
    expect(tester.widget<Text>(find.byKey(const Key('resumen_billetes'))).data, 'Bs 13,00');
    expect(tester.widget<Text>(find.byKey(const Key('resumen_qr'))).data, 'Bs 13,00');
    expect(tester.widget<Text>(find.byKey(const Key('resumen_fiado'))).data, 'Bs 13,00');
    expect(tester.widget<Text>(find.byKey(const Key('resumen_gastos'))).data, 'Bs 3,00');
    expect(await tester.runAsync(gastos), 1);
  });

  testWidgets('un toque doble no guarda dos veces', (tester) async {
    await montar(tester, const PantallaContarCaja(momento: MomentoCaja.abrir));
    await mas(tester, 1000);
    final boton = find.byKey(const Key('anotar_conteo'));
    await tester.tap(boton);
    await tester.tap(boton, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(await tester.runAsync(conteos), 1);
  });

  testWidgets('salir con algo contado pregunta', (tester) async {
    await montar(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: FilledButton(
            key: const Key('entrar'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const PantallaContarCaja(momento: MomentoCaja.abrir),
              ),
            ),
            child: const Text('entrar'),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('entrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsNothing);
    expect(find.byKey(const Key('entrar')), findsOneWidget);

    await tester.tap(find.byKey(const Key('entrar')));
    await tester.pumpAndSettle();
    await mas(tester, 2000);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('seguir_aca')));
    await tester.pumpAndSettle();
    expect(find.text('¿Con cuánto empezás hoy?'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salir_igual')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('entrar')), findsOneWidget);
    expect(await tester.runAsync(conteos), 0);
  });

  testWidgets('la caja suma, explica un conteo del medio y no inventa la mañana', (tester) async {
    await tester.runAsync(() async {
      final p = await libro.crearProducto('Coca', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 1000);
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
      ahora = DateTime(2026, 12, 15, 10).millisecondsSinceEpoch;
      await libro.registrarVentaVarios({p: 1});
      ahora = DateTime(2026, 12, 15, 15).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(11000, momento: MomentoCaja.otro);
      ahora = DateTime(2026, 12, 15, 16).millisecondsSinceEpoch;
      await libro.registrarVentaVarios({p: 1});
      await libro.registrarGasto(200, nota: 'Bolsas');
    });
    await montar(tester, const PantallaCajaHoy());
    expect(tester.widget<Text>(find.byKey(const Key('empece'))).data, 'Bs 100,00');
    expect(tester.widget<Text>(find.byKey(const Key('vendi'))).data, '+ Bs 10,00');
    expect(find.text('+ Bs 10,00'), findsNWidgets(2));
    expect(find.text('Contaste Bs 110,00 a las 15:00'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('gastos'))).data, '− Bs 2,00');
    // 110 contados a las 15:00 + 10 − 2.
    expect(tester.widget<Text>(find.byKey(const Key('caja_esperada'))).data, 'Bs 118,00');

    await tester.pumpWidget(const SizedBox());
    ahora = DateTime(2026, 12, 16, 10).millisecondsSinceEpoch;
    libro = Libro(db, reloj: () => ahora);
    await montar(tester, const PantallaCajaHoy());
    expect(find.text('No contaste a la mañana'), findsOneWidget);
    expect(find.byKey(const Key('empece')), findsNothing);
    expect(find.textContaining('Desde que contaste el'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('base_conteo'))).data, 'Bs 110,00');
    expect(tester.widget<Text>(find.byKey(const Key('vendi'))).data, '+ Bs 10,00');
    expect(tester.widget<Text>(find.byKey(const Key('gastos'))).data, '− Bs 2,00');
    expect(tester.widget<Text>(find.byKey(const Key('caja_esperada'))).data, 'Bs 118,00');
  });

  testWidgets('si al cerrar faltó, se ve cuánto y la columna suma «Debería haber»', (tester) async {
    await tester.runAsync(() async {
      await libro.registrarConteoCaja(10000, momento: MomentoCaja.abrir);
      ahora = DateTime(2026, 12, 15, 10).millisecondsSinceEpoch;
      await libro.registrarMontoSuelto(5000);
      ahora = DateTime(2026, 12, 15, 18).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(14000, momento: MomentoCaja.cerrar);
      ahora = DateTime(2026, 12, 15, 18, 5).millisecondsSinceEpoch;
    });
    await montar(tester, const PantallaCajaHoy());
    // 100 + 50 − 10 = 140
    expect(tester.widget<Text>(find.byKey(const Key('empece'))).data, 'Bs 100,00');
    expect(tester.widget<Text>(find.byKey(const Key('vendi'))).data, '+ Bs 50,00');
    expect(find.text('Faltaban'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('diferencia'))).data, '− Bs 10,00');
    expect(tester.widget<Text>(find.byKey(const Key('caja_esperada'))).data, 'Bs 140,00');
  });

  testWidgets('cerró sin abrir y después vendió: arranca de lo que contó', (tester) async {
    await tester.runAsync(() async {
      ahora = DateTime(2026, 12, 15, 18).millisecondsSinceEpoch;
      await libro.registrarConteoCaja(8000, momento: MomentoCaja.cerrar);
      ahora = DateTime(2026, 12, 15, 19).millisecondsSinceEpoch;
      await libro.registrarMontoSuelto(500);
      ahora += 1000;
    });
    await montar(tester, const PantallaCajaHoy());
    expect(tester.widget<Text>(find.byKey(const Key('conteo_medio'))).data, 'Bs 80,00');
    expect(tester.widget<Text>(find.byKey(const Key('vendi'))).data, '+ Bs 5,00');
    expect(tester.widget<Text>(find.byKey(const Key('caja_esperada'))).data, 'Bs 85,00');
  });

  testWidgets('el paso es abrir, cerrar desde las 18:00, o nada', (tester) async {
    var volvio = 0;
    Future<void> ver() => montar(
      tester,
      Scaffold(body: TarjetaPasoCaja(alVolver: () => volvio++)),
    );

    await ver();
    expect(find.text('Abrir la caja'), findsOneWidget);
    expect(find.text('Cerrar la caja'), findsNothing);

    await tester.runAsync(
      () => libro.registrarConteoCaja(5000, momento: MomentoCaja.abrir),
    );
    ahora = DateTime(2026, 12, 15, 17, 59).millisecondsSinceEpoch;
    await tester.pumpWidget(const SizedBox());
    await ver();
    expect(find.text('Abrir la caja'), findsNothing);
    expect(find.text('Cerrar la caja'), findsNothing);

    ahora = DateTime(2026, 12, 15, 18).millisecondsSinceEpoch;
    await tester.pumpWidget(const SizedBox());
    await ver();
    expect(find.text('Cerrar la caja'), findsOneWidget);
    await tester.tap(find.byKey(const Key('paso_caja')));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaContarCaja), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(volvio, 0);

    await tester.runAsync(
      () => libro.registrarConteoCaja(5000, momento: MomentoCaja.cerrar),
    );
    await tester.pumpWidget(const SizedBox());
    await ver();
    expect(find.text('Abrir la caja'), findsNothing);
    expect(find.text('Cerrar la caja'), findsNothing);
  });

  testWidgets('letra al 200 % en 360×800: nada se corta ni desborda', (tester) async {
    Future<void> sinCorte() async {
      expect(tester.takeException(), isNull);
      final ancho = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final alto = tester.view.physicalSize.height / tester.view.devicePixelRatio;
      for (final r in tester.renderObjectList(find.byType(Text))) {
        if (r is! RenderBox || !r.hasSize) continue;
        final caja = r.localToGlobal(Offset.zero) & r.size;
        if (caja.right > ancho + 1 || caja.left < -1) {
          final texto = (r as dynamic).text?.toPlainText() ?? '${r.runtimeType}';
          fail('$texto se sale ${caja.left.toStringAsFixed(0)}..${caja.right.toStringAsFixed(0)}');
        }
        // Puede quedar abajo del pliegue: se llega scrolleando, no se sale por el costado.
        expect(caja.top.isFinite, isTrue);
      }
      expect(alto, 800);
    }

    await montar(tester, const Scaffold(body: TarjetaPasoCaja()), grande: true);
    await sinCorte();
    expect(tester.getRect(find.text('Abrir la caja')).right, lessThanOrEqualTo(360));

    await tester.runAsync(() async {
      final p = await libro.crearProducto(
        'Gaseosa sabor naranja de dos litros',
        estado: EstadoProducto.activo,
      );
      await libro.nuevoPrecio(p, esVenta: true, centavos: 123450);
      await libro.registrarConteoCaja(20000, momento: MomentoCaja.abrir);
      ahora = DateTime(2026, 12, 15, 18).millisecondsSinceEpoch;
      await libro.registrarVentaVarios({p: 1}, medio: MedioPago.qr);
      await libro.registrarGasto(500, nota: 'Luz');
    });
    await tester.pumpWidget(const SizedBox());
    await montar(tester, const Scaffold(body: TarjetaPasoCaja()), grande: true);
    await sinCorte();
    expect(tester.getRect(find.text('Cerrar la caja')).right, lessThanOrEqualTo(360));

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaContarCaja(momento: MomentoCaja.cerrar), grande: true);
    await sinCorte();
    expect(tester.getRect(find.byKey(const Key('total_conteo'))).bottom, lessThanOrEqualTo(800));
    expect(tester.getRect(find.byKey(const Key('anotar_conteo'))).right, lessThanOrEqualTo(360));
    await tester.scrollUntilVisible(
      find.byKey(const Key('mas_10')),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await sinCorte();

    await tester.pumpWidget(const SizedBox());
    await montar(tester, const PantallaCajaHoy(), grande: true);
    await sinCorte();
    await tester.scrollUntilVisible(
      find.byKey(const Key('ver_historial')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await sinCorte();

  });

  testWidgets('gasté avisa arriba si falta el monto', (tester) async {
    await montar(tester, const PantallaGasto());
    await tester.tap(find.byKey(const Key('motivo_Luz')));
    await tester.pumpAndSettle();
    expect(find.text('Poné cuánto es.'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    expect(await tester.runAsync(gastos), 0);
    quitarAviso(tester.element(find.byType(PantallaGasto)));
  });
}
