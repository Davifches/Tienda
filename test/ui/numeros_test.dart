// «Cómo va la tienda», «Qué comprar», «Contar 5» y el ofrecimiento semanal de Inicio.
import 'dart:io';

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
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  late Directory carpeta;
  late DateTime ahora;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 15, 12); // martes
    libro = Libro(db, reloj: () => ahora.millisecondsSinceEpoch);
    carpeta = Directory.systemTemp.createTempSync('numeros_');
  });
  tearDown(() async {
    await db.close();
    carpeta.deleteSync(recursive: true);
  });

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
    Future<Directory> Function()? avisos,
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
          carpetaAvisosProvider.overrideWithValue(
            avisos ?? () async => carpeta,
          ),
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
    expect(texto(tester, 'no_vendidos'), '1 producto esta semana');
    expect(find.text('Vela'), findsOneWidget);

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
    expect(texto(tester, 'contar_final'), contains('No hay nada para contar'));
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

  testWidgets('340 sin vender: se ven 5 y después todos', (tester) async {
    await tester.runAsync(() async {
      await vender(await producto('Pan'), 1, DateTime(2026, 12, 15, 9));
      for (var i = 0; i < 340; i++) {
        await libro.crearProducto('N${i.toString().padLeft(3, '0')}');
      }
    });
    await abrir(tester, const PantallaNumeros());
    expect(texto(tester, 'no_vendidos'), '340 productos esta semana');
    await tester.scrollUntilVisible(
      find.byKey(const Key('ver_no_vendidos')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('N004'), findsOneWidget);
    expect(find.text('N005'), findsNothing);
    expect(find.text('Ver los 340'), findsOneWidget);
    await tocar(tester, 'ver_no_vendidos');
    await tester.scrollUntilVisible(
      find.text('N339'),
      1500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('N339'), findsOneWidget);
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
    expect(find.text('Alcanza para 2 días'), findsOneWidget);
    expect(
      find.text('Vendiste 28 esta semana. Fijate si queda.'),
      findsOneWidget,
    );
    expect(
      find.text('Salió más de lo contado. Contá de nuevo.'),
      findsOneWidget,
    );
    expect(find.text('3'), findsOneWidget); // en el anillo de la leche
    expect(find.text('?'), findsNWidgets(2));
    expect(find.text('0'), findsNothing);

    await tester.tap(find.text('Leche'));
    await esperar(tester);
    expect(find.byType(PantallaProducto), findsOneWidget);
    expect(find.byType(AnilloStock), findsOneWidget);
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
      find.text('Vendiste 6 en 14 días. Fijate si queda.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'el anillo: número siempre, rojo en el 25 %, punteado sin contar',
    (tester) async {
      final handle = tester.ensureSemantics();
      Future<PintorAnillo> pintar(NivelStock n) async {
        await tester.pumpWidget(
          MaterialApp(home: Center(child: AnilloStock(n))),
        );
        return tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(AnilloStock),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as PintorAnillo;
      }

      var p = await pintar(const NivelStock(queda: 25, habia: 100));
      expect((p.fraccion, p.color), (0.25, Estilo.deuda));
      expect(find.text('25'), findsOneWidget);
      expect(find.bySemanticsLabel('Quedan 25, queda poco'), findsOneWidget);

      p = await pintar(const NivelStock(queda: 26, habia: 100));
      expect((p.fraccion, p.color), (0.26, Estilo.azul));

      p = await pintar(const NivelStock(queda: 0, habia: 0));
      expect((p.fraccion, p.color), (0, Estilo.deuda));
      expect(find.text('0'), findsOneWidget); // contado de verdad

      p = await pintar(NivelStock.sinContar);
      expect(p.fraccion, isNull);
      expect(find.text('?'), findsOneWidget);
      expect(find.bySemanticsLabel('Sin contar'), findsOneWidget);

      p = await pintar(const NivelStock(queda: -3, habia: 2));
      expect(p.fraccion, isNull);
      expect(find.text('?'), findsOneWidget);
      expect(find.bySemanticsLabel('Contá de nuevo'), findsOneWidget);
      handle.dispose();
    },
  );

  testWidgets('Contar 5: contar, saltar, escribir y terminar', (tester) async {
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
    expect(find.text('¿Contamos 5 productos?'), findsOneWidget);
    await tocar(tester, 'inicio_contar');
    expect(texto(tester, 'contar_avance'), startsWith('Producto 1 de 5.'));

    // P6, sin contar: «?» y no se puede anotar sin decir cuántos.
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

    // P5: quedan 12 − 5 = 7, y encontró uno menos.
    expect(find.text('P5'), findsOneWidget);
    expect(texto(tester, 'cantidad'), '7');
    await tocar(tester, 'uno_menos');
    expect(find.text('Quedan 6'), findsOneWidget);
    await tocar(tester, 'anotar_conteo');
    expect(await tester.runAsync(() => libro.stock(ids[4])), 6);

    // P4: saltado, sigue sin contar.
    await tocar(tester, 'saltar');
    expect(await tester.runAsync(() => libro.stock(ids[3])), isNull);

    // P3: no queda ninguno. Es un 0 que dijo ella.
    await tocar(tester, 'uno_menos');
    expect(find.text('No queda ninguno'), findsOneWidget);
    await tocar(tester, 'anotar_conteo');
    expect(await tester.runAsync(() => libro.stock(ids[2])), 0);

    await tocar(tester, 'saltar');
    expect(texto(tester, 'contar_final'), 'Listo. Contaste 3 productos.');
    await tocar(tester, 'listo');
    expect(find.byType(PantallaInicio), findsOneWidget);
    expect(find.byKey(const Key('ofrecer_contar')), findsNothing);
  });

  testWidgets('«Ahora no» dura hasta el lunes, aunque se cierre la app', (
    tester,
  ) async {
    await tester.runAsync(seis);
    await abrir(tester, const PantallaInicio());
    await tocar(tester, 'inicio_ahora_no');
    expect(find.byKey(const Key('ofrecer_contar')), findsNothing);

    ahora = DateTime(2026, 12, 20, 23, 59); // domingo
    await abrir(tester, const PantallaInicio());
    expect(find.byKey(const Key('ofrecer_contar')), findsNothing);

    ahora = DateTime(2026, 12, 21); // lunes a las 0:00
    await abrir(tester, const PantallaInicio());
    expect(find.byKey(const Key('ofrecer_contar')), findsOneWidget);

    // Y desde adentro de Contar es lo mismo.
    await tocar(tester, 'inicio_contar');
    await tocar(tester, 'ahora_no');
    expect(find.byType(PantallaInicio), findsOneWidget);
    expect(find.byKey(const Key('ofrecer_contar')), findsNothing);
  });

  testWidgets('volver sin contar nada no lo esconde; con uno contado, sí', (
    tester,
  ) async {
    await tester.runAsync(seis);
    await abrir(tester, const PantallaInicio());
    await tocar(tester, 'inicio_contar');
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    expect(find.byKey(const Key('ofrecer_contar')), findsOneWidget);
    await tocar(tester, 'inicio_contar');
    await tocar(tester, 'uno_mas');
    expect(find.text('Queda 1'), findsOneWidget);
    await tocar(tester, 'anotar_conteo');
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    expect(find.byKey(const Key('ofrecer_contar')), findsNothing);
  });

  testWidgets('si el archivo no se puede escribir, igual se esconde', (
    tester,
  ) async {
    await tester.runAsync(seis);
    await abrir(
      tester,
      const PantallaInicio(),
      avisos: () async => throw const FileSystemException('sin lugar'),
    );
    await tocar(tester, 'inicio_ahora_no');
    await tocar(tester, 'ir_numeros');
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    expect(find.byKey(const Key('ofrecer_contar')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el primer día con una sola venta, Inicio no ofrece contar', (
    tester,
  ) async {
    await tester.runAsync(
      () async => vender(await producto('Pan'), 1, DateTime(2026, 12, 15, 9)),
    );
    await abrir(tester, const PantallaInicio());
    expect(find.byKey(const Key('ofrecer_contar')), findsNothing);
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
      await producto('Vela blanca de cumpleaños');
    });
    final handle = tester.ensureSemantics();
    Future<void> revisar(String donde) async {
      expect(tester.takeException(), isNull, reason: donde);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await abrir(tester, const PantallaInicio(), chico: true);
    expect(find.text('¿Contamos 1 producto?'), findsOneWidget);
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
    await tocar(tester, 'escribir_cantidad');
    for (var i = 0; i < 6; i++) {
      await tester.ensureVisible(find.byKey(const Key('cant_9')));
      await tester.tap(find.byKey(const Key('cant_9')));
    }
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('ahora_no')));
    await tester.pumpAndSettle();
    expect(find.text('Quedan 999999'), findsOneWidget);
    await revisar('Contar, escribiendo');

    await abrir(tester, PantallaProducto(id: id), chico: true);
    await tester.ensureVisible(find.byType(AnilloStock));
    await tester.pumpAndSettle();
    await revisar('Producto');
    handle.dispose();
  });
}
