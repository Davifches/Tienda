// «Cómo va la tienda», «Qué comprar» y «Repasar cantidades».
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/comprar.dart';
import 'package:tienda/ui/contar.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/numeros.dart';
import 'package:tienda/ui/piezas/anillo_stock.dart';
import 'package:tienda/ui/piezas/estilo.dart';
import 'package:tienda/ui/producto.dart';
import 'package:tienda/ui/vender.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late DateTime ahora;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 15, 12); // martes
    libro = Libro(db, reloj: () => ahora.millisecondsSinceEpoch);
  });
  tearDown(() => db.close());

  Future<void> esperar(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    bool chico = false,
  }) async {
    tester.view.physicalSize = chico
        ? const Size(360, 800)
        : const Size(1080, 2340);
    tester.view.devicePixelRatio = chico ? 1 : 2.75;
    addTearDown(tester.view.reset);
    // Árbol nuevo = la app se cerró y se volvió a abrir.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora.millisecondsSinceEpoch),
        ],
        child: MaterialApp(
          theme: temaTienda(),
          builder: chico
              ? (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child!,
                )
              : null,
          home: pantalla,
        ),
      ),
    );
    await esperar(tester);
  }

  Future<T> en<T>(DateTime cuando, Future<T> Function() hacer) async {
    final antes = ahora;
    ahora = cuando;
    try {
      return await hacer();
    } finally {
      ahora = antes;
    }
  }

  Future<String> producto(String nombre, {int precio = 100}) async {
    final id = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    await en(
      DateTime(2026),
      () => libro.nuevoPrecio(id, esVenta: true, centavos: precio),
    );
    return id;
  }

  Future<void> vender(String id, int n, DateTime cuando) =>
      en(cuando, () => libro.registrarSalida(id, n));

  /// 6 productos vendidos: P6 es el que más sale.
  Future<List<String>> seis() async {
    final ids = <String>[];
    for (var i = 1; i <= 6; i++) {
      ids.add(await producto('P$i'));
      await vender(ids.last, i, DateTime(2026, 12, 15, 9));
    }
    return ids;
  }

  String texto(WidgetTester tester, String clave) =>
      tester.widget<Text>(find.byKey(Key(clave))).data!;

  Future<void> tocar(WidgetTester tester, String clave) async {
    await tester.ensureVisible(find.byKey(Key(clave)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(clave)));
    await esperar(tester);
  }

  testWidgets('Inicio → Cómo va: semana, mes y comparación', (tester) async {
    await tester.runAsync(() async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 11, 1, 8));
      await vender(
        pan,
        10,
        DateTime(2026, 12, 8, 9),
      ); // semana pasada, mismo tramo
      await vender(pan, 13, DateTime(2026, 12, 14, 9));
      await producto('Vela');
    });
    await abrir(tester, const PantallaInicio());
    await tocar(tester, 'ir_numeros');
    expect(find.byType(PantallaNumeros), findsOneWidget);
    expect(texto(tester, 'total_vendido'), 'Bs 13,00');
    expect(
      texto(tester, 'comparacion'),
      'Bs 3,00 más que la semana pasada a esta altura.',
    );
    expect(find.text('Pan'), findsOneWidget);
    expect(find.text('13'), findsOneWidget);
    // Vela nunca se vendió: no entra en «No se vendió».
    expect(find.byKey(const Key('no_vendidos')), findsNothing);
    expect(find.text('Vela'), findsNothing);

    await tocar(tester, 'periodo_mes');
    expect(texto(tester, 'total_vendido'), 'Bs 23,00');
    expect(
      texto(tester, 'comparacion'),
      'Bs 22,00 más que el mes pasado a esta altura.',
    );
    await tocar(tester, 'ir_comprar');
    expect(find.byType(PantallaComprar), findsOneWidget);
  });

  testWidgets('primer día: sin ventas, lo dice y no compara', (tester) async {
    await tester.runAsync(() => producto('Pan'));
    await abrir(tester, const PantallaNumeros());
    expect(texto(tester, 'total_vendido'), 'Bs 0,00');
    expect(texto(tester, 'comparacion'), 'Todavía hay pocos días anotados.');
    expect(
      find.text('Todavía no hay productos vendidos esta semana.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('no_vendidos')), findsNothing);
    await abrir(tester, const PantallaComprar());
    expect(find.textContaining('No hay ventas anotadas'), findsOneWidget);
    await abrir(tester, const PantallaContar());
    expect(texto(tester, 'contar_final'), 'Por hoy está bien');
  });

  testWidgets('menos que antes se dice con palabras, no solo en rojo', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final pan = await producto('Pan');
      await vender(pan, 1, DateTime(2026, 12, 1, 8));
      await vender(pan, 10, DateTime(2026, 12, 8, 9));
      await vender(pan, 4, DateTime(2026, 12, 14, 9));
    });
    await abrir(tester, const PantallaNumeros());
    expect(
      texto(tester, 'comparacion'),
      'Bs 6,00 menos que la semana pasada a esta altura.',
    );
    await tocar(tester, 'periodo_mes');
    expect(
      texto(tester, 'comparacion'),
      'Todavía no hay un mes pasado completo para comparar.',
    );
  });

  testWidgets('los que nunca se vendieron no entran en No se vendió', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await vender(await producto('Pan'), 1, DateTime(2026, 12, 15, 9));
      for (var i = 0; i < 8; i++) {
        await vender(
          await producto('Viejo $i'),
          1,
          DateTime(2026, 12, 1, 9),
        );
      }
      for (var i = 0; i < 340; i++) {
        await libro.crearProducto('N${i.toString().padLeft(3, '0')}');
      }
    });
    await abrir(tester, const PantallaNumeros());
    expect(texto(tester, 'no_vendidos'), '8 productos esta semana');
    expect(find.text('N000'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Viejo 4'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Viejo 4'), findsOneWidget);
    expect(find.text('Viejo 5'), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('ver_no_vendidos')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ver los 8'), findsOneWidget);
    await tocar(tester, 'ver_no_vendidos');
    await tester.scrollUntilVisible(
      find.text('Viejo 7'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Viejo 7'), findsOneWidget);
    expect(find.text('N000'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Qué comprar: lo contado alcanza para días; lo demás dice «?»', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final leche = await producto('Leche');
      final pan = await producto('Pan');
      final te = await producto('Té');
      final ocho = DateTime(2026, 12, 15, 8);
      await en(ocho, () => libro.registrarConteo(leche, 12));
      await en(ocho, () => libro.registrarConteo(te, 1));
      final nueve = DateTime(2026, 12, 15, 9);
      await vender(leche, 9, nueve); // quedan 3 de 12; 9 en 7 días → 2 días
      await vender(pan, 28, nueve);
      await vender(te, 4, nueve); // −3
    });
    await abrir(tester, const PantallaComprar());
    // Beta 2.3 (hallazgo 11): los días se cuentan desde que se cargó ESE producto y se avisa.
    expect(
      find.text('Alcanza para 2 días (recién lo cargaste, es aproximado)'),
      findsOneWidget,
    );
    expect(
      find.text('Vendiste 28 esta semana'),
      findsOneWidget,
    );
    expect(
      find.text('Salió más de lo contado. Contá de nuevo.'),
      findsOneWidget,
    );
    expect(find.text('?'), findsNothing);
    expect(find.text('0'), findsNothing);

    await tester.tap(find.text('Leche'));
    await esperar(tester);
    expect(find.byType(PantallaProducto), findsOneWidget);
    expect(find.byType(AnilloCantidad), findsOneWidget);
    expect(texto(tester, 'stock'), '3');
  });

  testWidgets('lunes temprano: no dice «Vendiste 0 esta semana»', (
    tester,
  ) async {
    ahora = DateTime(2026, 12, 14, 7);
    await tester.runAsync(
      () async => vender(await producto('Pan'), 6, DateTime(2026, 12, 12, 9)),
    );
    await abrir(tester, const PantallaComprar());
    expect(
      find.text('Vendiste 6 en 14 días'),
      findsOneWidget,
    );
  });

  testWidgets(
    'el anillo: número siempre, rojo en el 25 %, punteado sin contar',
    (tester) async {
      final handle = tester.ensureSemantics();
      Future<PintorAnillo> pintar(AnilloStock n) async {
        await tester.pumpWidget(
          MaterialApp(home: Center(child: AnilloCantidad(n))),
        );
        return tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(AnilloCantidad),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PintorAnillo;
      }

      var p = await pintar(AnilloStock(stock: 25, base: 100, fraccion: 0.25));
      expect((p.fraccion, p.color), (0.25, Estilo.deuda));
      expect(find.text('25'), findsOneWidget);
      expect(find.bySemanticsLabel('Quedan 25, queda poco'), findsOneWidget);

      p = await pintar(AnilloStock(stock: 26, base: 100, fraccion: 0.26));
      expect((p.fraccion, p.color), (0.26, Estilo.azul));

      p = await pintar(AnilloStock(stock: 0, base: 0, fraccion: 0));
      expect((p.fraccion, p.color), (0, Estilo.deuda));
      expect(find.text('0'), findsOneWidget); // contado de verdad

      p = await pintar(AnilloStock());
      expect(p.fraccion, isNull);
      expect(find.text('?'), findsOneWidget);
      expect(find.bySemanticsLabel('Sin contar'), findsOneWidget);

      p = await pintar(AnilloStock(stock: -3, base: 2, revisar: true));
      expect(p.fraccion, isNull);
      expect(find.text('?'), findsOneWidget);
      expect(find.bySemanticsLabel('Contá de nuevo'), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets('Repasar cantidades: contar, después y terminar', (tester) async {
    late List<String> ids;
    await tester.runAsync(() async {
      ids = await seis();
      // P5 ya se contó hace mucho: arranca en lo que debería quedar.
      await en(
        DateTime(2026, 12, 1, 8),
        () => libro.registrarConteo(ids[4], 12),
      );
    });
    await abrir(tester, const PantallaInicio());
    expect(
      find.text('Te conviene contar P6: vendiste 6 esta semana'),
      findsOneWidget,
    );
    await tocar(tester, 'inicio_contar');
    expect(texto(tester, 'contar_frase'), contains('contar P6: vendiste 6'));

    // P6, sin contar: «?» y no se puede anotar sin decir cuántos.
    await tocar(tester, 'contar_este');
    expect(find.text('P6'), findsOneWidget);
    expect(texto(tester, 'cantidad'), '?');
    await tocar(tester, 'anotar_conteo');
    expect(find.textContaining('Escribí cuántos quedan'), findsOneWidget);
    expect(await tester.runAsync(() => libro.stock(ids[5])), isNull);
    for (final t in ['2', '4']) {
      await tester.tap(find.byKey(Key('cant_$t')));
      await tester.pump();
    }
    expect(find.text('Quedan 24'), findsOneWidget);
    await tocar(tester, 'anotar_conteo');
    expect(await tester.runAsync(() => libro.stock(ids[5])), 24);

    // P5: quedan 12 − 5 = 7. Arranca en «?» hasta que ella acepta el cálculo.
    expect(texto(tester, 'contar_frase'), contains('contar P5: vendiste 5'));
    await tocar(tester, 'contar_este');
    expect(texto(tester, 'cantidad'), '?');
    expect(find.text('Sí, hay 7'), findsOneWidget);
    await tocar(tester, 'aceptar_calculo');
    expect(texto(tester, 'cantidad'), '7');
    await tocar(tester, 'uno_menos');
    expect(find.text('Quedan 6'), findsOneWidget);
    await tocar(tester, 'anotar_conteo');
    expect(await tester.runAsync(() => libro.stock(ids[4])), 6);

    // P4: Después, sigue sin contar.
    expect(texto(tester, 'contar_frase'), contains('contar P4'));
    await tocar(tester, 'despues_contar');
    expect(await tester.runAsync(() => libro.stock(ids[3])), isNull);

    // P3: «−» con «?» no inventa un 0. Ella baja de 1 a ninguno.
    await tocar(tester, 'contar_este');
    expect(texto(tester, 'cantidad'), '?');
    await tocar(tester, 'uno_menos');
    expect(texto(tester, 'cantidad'), '?');
    expect(await tester.runAsync(() => libro.stock(ids[2])), isNull);
    await tocar(tester, 'uno_mas');
    expect(texto(tester, 'cantidad'), '1');
    await tocar(tester, 'uno_menos');
    expect(find.text('No queda ninguno'), findsOneWidget);
    await tocar(tester, 'anotar_conteo');
    expect(await tester.runAsync(() => libro.stock(ids[2])), 0);

    await tocar(tester, 'despues_contar');
    await tocar(tester, 'despues_contar');
    expect(texto(tester, 'contar_final'), 'Por hoy está bien');
    await tester.enterText(find.byKey(const Key('buscar_contar')), 'P4');
    await esperar(tester);
    expect(find.text('P4'), findsWidgets);
    expect(await tester.runAsync(() => libro.stock(ids[3])), isNull);
    expect(await tester.runAsync(() => libro.stock(ids[1])), isNull);
  });

  testWidgets('Después en Inicio pasa al siguiente y vuelve al día siguiente', (
    tester,
  ) async {
    await tester.runAsync(seis);
    await abrir(tester, const PantallaInicio());
    expect(
      find.textContaining('contar P6: vendiste 6'),
      findsOneWidget,
    );
    await tocar(tester, 'inicio_despues');
    expect(find.textContaining('contar P5: vendiste 5'), findsOneWidget);
    expect(find.textContaining('contar P6'), findsNothing);

    ahora = DateTime(2026, 12, 15, 23, 59);
    await abrir(tester, const PantallaInicio());
    expect(find.textContaining('contar P6'), findsNothing);

    ahora = DateTime(2026, 12, 16); // mañana a las 0:00
    await abrir(tester, const PantallaInicio());
    expect(find.textContaining('contar P6: vendiste 6'), findsOneWidget);
  });

  testWidgets('contar sigue siendo opcional desde Qué comprar', (
    tester,
  ) async {
    await tester.runAsync(seis);
    await abrir(tester, const PantallaInicio());
    await tocar(tester, 'ir_numeros');
    await tocar(tester, 'ir_comprar');
    expect(find.text('Contar 5 productos'), findsNothing);
    await tocar(tester, 'ir_contar');
    expect(texto(tester, 'contar_frase'), contains('contar P6: vendiste 6'));
  });

  testWidgets('volver sin contar deja el mismo consejo; contar uno pasa al siguiente', (
    tester,
  ) async {
    late String p6;
    await tester.runAsync(() async {
      p6 = (await seis())[5];
    });
    await abrir(tester, const PantallaInicio());
    await tocar(tester, 'inicio_contar');
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    expect(find.textContaining('contar P6: vendiste 6'), findsOneWidget);
    await tocar(tester, 'inicio_contar');
    await tocar(tester, 'contar_este');
    await tocar(tester, 'uno_mas');
    expect(find.text('Queda 1'), findsOneWidget);
    await tocar(tester, 'anotar_conteo');
    expect(await tester.runAsync(() => libro.stock(p6)), 1);
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    expect(find.textContaining('contar P5: vendiste 5'), findsOneWidget);
    expect(find.textContaining('contar P6'), findsNothing);
  });

  testWidgets('con una sola venta, Inicio igual aconseja y no frena Vender', (
    tester,
  ) async {
    await tester.runAsync(
      () async => vender(await producto('Pan'), 1, DateTime(2026, 12, 15, 9)),
    );
    await abrir(tester, const PantallaInicio());
    expect(
      find.text('Te conviene contar Pan: vendiste 1 esta semana'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('ir_vender')), findsOneWidget);
    await tocar(tester, 'ir_vender');
    expect(find.byType(PantallaVender), findsOneWidget);
  });

  testWidgets('letra al 130 % en 360×800, botones y contraste', (tester) async {
    late String id;
    await tester.runAsync(() async {
      id = await producto(
        'Gaseosa cola retornable de dos litros y medio sin azúcar',
        precio: 123450,
      );
      final corto = await producto('Detergente concentrado antibacterial');
      await en(
        DateTime(2026, 12, 15, 8),
        () => libro.registrarConteo(id, 12345),
      );
      await vender(id, 1234, DateTime(2026, 12, 15, 9));
      await vender(corto, 5, DateTime(2026, 12, 15, 9));
      await vender(corto, 1, DateTime(2026, 12, 1, 9));
      // Vendida antes, no esta semana: entra en «No se vendió». Contada hoy, no se aconseja.
      final vela = await producto('Vela blanca de cumpleaños');
      await vender(vela, 1, DateTime(2026, 12, 1, 9));
      await en(DateTime(2026, 12, 15, 8), () => libro.registrarConteo(vela, 3));
    });
    final handle = tester.ensureSemantics();
    Future<void> revisar(String donde) async {
      expect(tester.takeException(), isNull, reason: donde);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await abrir(tester, const PantallaInicio(), chico: true);
    expect(
      find.textContaining('Detergente concentrado antibacterial'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('ir_restaurar')));
    await tester.pumpAndSettle();
    await revisar('Inicio');

    await abrir(tester, const PantallaNumeros(), chico: true);
    await revisar('Cómo va');
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Vela blanca de cumpleaños'), findsOneWidget);
    await revisar('Cómo va, abajo');

    await abrir(tester, const PantallaComprar(), chico: true);
    await revisar('Qué comprar');

    await abrir(tester, const PantallaContar(), chico: true);
    await revisar('Contar');
    await tocar(tester, 'contar_este');
    await tocar(tester, 'escribir_cantidad');
    for (var i = 0; i < 6; i++) {
      await tester.ensureVisible(find.byKey(const Key('cant_9')));
      await tester.tap(find.byKey(const Key('cant_9')));
    }
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('anotar_conteo')));
    await tester.pumpAndSettle();
    expect(find.text('Quedan 999999'), findsOneWidget);
    await revisar('Contar, escribiendo');

    await abrir(tester, PantallaProducto(id: id), chico: true);
    await tester.ensureVisible(find.byType(AnilloCantidad));
    await tester.pumpAndSettle();
    await revisar('Producto');
    handle.dispose();
  });
}
