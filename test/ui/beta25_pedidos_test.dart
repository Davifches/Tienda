// Pedidos y llegadas de varios productos: la caja y el stock solo se mueven al llegar.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/llego.dart';
import 'package:tienda/ui/mercaderia.dart';
import 'package:tienda/ui/pedido.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var tick = 0;
  final ahora = DateTime(2026, 12, 17, 12).millisecondsSinceEpoch;

  setUp(() {
    tick = ahora;
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => tick);
  });
  tearDown(() => db.close());

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    double escala = 1,
    Size tamano = const Size(1080, 2400),
    double pixel = 2.75,
  }) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = pixel;
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora + 120000),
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

  /// La barra usa un botón propio, no el de atrás del sistema.
  Future<void> volver(WidgetTester tester) => tocar(tester, find.byTooltip('Volver').last);

  Future<void> soltarAviso(WidgetTester tester) async {
    final scaffolds = find.byType(Scaffold);
    if (scaffolds.evaluate().isEmpty) return;
    quitarAviso(tester.element(scaffolds.first));
    await tester.pump();
  }

  Future<String> cocaCola() async {
    final id = await libro.crearProducto('Coca-Cola', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(id, esVenta: true, centavos: 1000);
    return id;
  }

  Future<int> compras() async {
    final fila = await db
        .customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'compra'")
        .getSingle();
    return fila.read<int>('n');
  }

  Future<int> plata() => libro.cajaEntre(0, ahora + 300000);

  testWidgets('un pedido con ? no mueve la caja ni el stock', (tester) async {
    final id = await tester.runAsync(() async {
      final p = await cocaCola();
      await libro.registrarConteo(p, 4);
      await libro.registrarConteoCaja(20000);
      return p;
    });
    await abrir(tester, const PantallaMercaderia());
    await tocar(tester, find.byKey(const Key('anotar_pedido')));
    await tocar(tester, find.byKey(const Key('elegir_productos')));
    await tocar(tester, find.byKey(Key('producto_$id')));
    await tocar(tester, find.byKey(Key('duda_$id')));
    expect(tester.widget<Text>(find.byKey(Key('cant_$id'))).data, '?');
    await tocar(tester, find.byKey(const Key('listo_varios')));
    expect(find.textContaining('No dijo cuántos'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('proveedor')), 'Embol');
    await tester.pumpAndSettle();
    await tocar(tester, find.byKey(const Key('cuando_manana')));
    await tocar(tester, find.byKey(const Key('guardar_pedido')));

    expect(find.text('Embol'), findsOneWidget);
    expect(find.text('Mañana'), findsOneWidget);
    expect(find.textContaining('No dijo cuántos'), findsOneWidget);
    final pedidos = await tester.runAsync(() => libro.pedidos());
    expect(pedidos!.single.renglones.single.cantidad, isNull);
    expect(pedidos.single.proveedor, 'Embol');
    expect(await tester.runAsync(() => libro.stock(id!)), 4);
    expect(await tester.runAsync(plata), 0);
    expect(await tester.runAsync(compras), 0);
    expect(await tester.runAsync(() => libro.llegadasEntre(0, ahora + 300000)), isEmpty);
    await soltarAviso(tester);
  });

  testWidgets('llegó distinto de lo pedido y, si no se espera el resto, se cierra', (tester) async {
    late String id, pid;
    await tester.runAsync(() async {
      id = await cocaCola();
      await libro.registrarConteo(id, 2);
      await libro.registrarConteoCaja(20000);
      pid = await libro.registrarPedido({id: 12}, proveedor: 'Embol');
    });
    await abrir(tester, const PantallaMercaderia());
    await tocar(tester, find.byKey(Key('llego_$pid')));
    expect(tester.widget<Text>(find.byKey(Key('cant_$id'))).data, '12');
    await tocar(tester, find.byKey(Key('menos_$id')));
    await tocar(tester, find.byKey(Key('menos_$id')));
    expect(tester.widget<Text>(find.byKey(Key('cant_$id'))).data, '10');
    await tocar(tester, find.byKey(const Key('siguiente_llegada')));
    await tocar(tester, find.byKey(const Key('pague_caja')));
    await tocar(tester, find.byKey(const Key('tecla_9')));
    await tocar(tester, find.byKey(const Key('tecla_0')));
    await tocar(tester, find.byKey(const Key('ver_resumen')));
    expect(find.textContaining('Sale de la caja'), findsOneWidget);
    expect(find.textContaining('Coca-Cola: 10'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('guardar_llegada')));
    expect(find.textContaining('Faltaron 2 Coca-Cola'), findsOneWidget);
    expect(find.textContaining('¿Las seguís esperando?'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('no_esperar')));
    await tocar(tester, find.byKey(const Key('listo')));

    expect(await tester.runAsync(() => libro.stock(id)), 12);
    expect(await tester.runAsync(() => libro.pedidos()), isEmpty);
    expect(await tester.runAsync(plata), -9000);
    final llegadas = await tester.runAsync(() => libro.llegadasEntre(0, ahora + 300000));
    expect(llegadas!.single.renglones.single.cantidad, 10);
    expect(llegadas.single.pagadoCentavos, 9000);
    await soltarAviso(tester);
  });

  testWidgets('si faltó y se sigue esperando, queda un pedido nuevo con eso', (tester) async {
    late String id;
    await tester.runAsync(() async {
      id = await cocaCola();
      await libro.registrarConteo(id, 2);
      await libro.registrarPedido({id: 12}, proveedor: 'Embol');
    });
    await abrir(tester, const PantallaMercaderia());
    await tocar(tester, find.byKey(Key('llego_${(await tester.runAsync(() => libro.pedidos()))!.single.id}')));
    await tocar(tester, find.byKey(Key('menos_$id')));
    await tocar(tester, find.byKey(Key('menos_$id')));
    await tocar(tester, find.byKey(const Key('siguiente_llegada')));
    await tocar(tester, find.byKey(const Key('no_pague')));
    expect(find.textContaining('De la caja no sale nada'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('guardar_llegada')));
    await tocar(tester, find.byKey(const Key('seguir_esperando')));
    await tocar(tester, find.byKey(const Key('listo')));

    final abiertos = await tester.runAsync(() => libro.pedidos());
    expect(abiertos!.single.renglones.single.cantidad, 2);
    expect(abiertos.single.proveedor, 'Embol');
    expect(await tester.runAsync(() => libro.stock(id)), 12);
    expect(await tester.runAsync(plata), 0);
    expect(await tester.runAsync(compras), 0);
    final todos = await tester.runAsync(() => libro.pedidos(soloAbiertos: false));
    expect(todos!.length, 2);
    expect(todos.where((p) => p.llego).length, 1);
    await soltarAviso(tester);
  });

  testWidgets('sin pagar no baja la caja y lo nunca contado no se vuelve 0', (tester) async {
    final id = await tester.runAsync(cocaCola);
    await abrir(tester, const PantallaLlego());
    await tocar(tester, find.byKey(const Key('agregar_producto')));
    await tocar(tester, find.byKey(Key('producto_$id')));
    await tocar(tester, find.byKey(const Key('listo_varios')));
    await tocar(tester, find.byKey(const Key('siguiente_llegada')));
    await tocar(tester, find.byKey(const Key('no_pague')));
    await tocar(tester, find.byKey(const Key('guardar_llegada')));
    expect(find.textContaining('De estos no sé cuántos tenés: Coca-Cola'), findsOneWidget);
    expect(await tester.runAsync(() => libro.stock(id!)), isNull);
    await tocar(tester, find.byKey(Key('contar_$id')));
    expect(find.text('¿Cuántos hay ahora?'), findsOneWidget);
    await volver(tester);
    expect(await tester.runAsync(() => libro.stock(id!)), isNull);
    await tocar(tester, find.byKey(const Key('despues')));
    await tocar(tester, find.byKey(const Key('listo')));
    expect(await tester.runAsync(() => libro.stock(id!)), isNull);
    expect(await tester.runAsync(plata), 0);
    expect(await tester.runAsync(compras), 0);
    final llegadas = await tester.runAsync(() => libro.llegadasEntre(0, ahora + 300000));
    expect(llegadas!.single.pagadoCentavos, isNull);
    expect(llegadas.single.renglones.single.cantidad, 1);
    await soltarAviso(tester);
  });

  testWidgets('anular una llegada devuelve el stock, la plata y el pedido', (tester) async {
    late String id, lid;
    await tester.runAsync(() async {
      id = await cocaCola();
      await libro.registrarConteo(id, 4);
      await libro.registrarConteoCaja(20000);
      final pid = await libro.registrarPedido({id: 10}, proveedor: 'Embol');
      tick = ahora + 60000;
      lid = await libro.registrarLlegada(
        {id: 10},
        pedidoId: pid,
        pagadoCentavos: 9000,
      );
    });
    expect(await tester.runAsync(() => libro.stock(id)), 14);
    expect(await tester.runAsync(plata), -9000);
    await abrir(tester, const PantallaMercaderia());
    await tocar(tester, find.byKey(Key('llegada_$lid')));
    await tocar(tester, find.byKey(const Key('anular_llegada')));
    await tester.enterText(find.byKey(const Key('motivo')), 'mal');
    await tester.pumpAndSettle();
    await tocar(tester, find.byKey(const Key('confirmar_anular')));
    expect(find.byKey(const Key('anulada')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('anulada'))).style?.decoration,
      TextDecoration.lineThrough,
    );
    await volver(tester);
    final tachada = find.textContaining('Anulada');
    expect(tachada, findsOneWidget);
    expect(tester.widget<Text>(tachada).style?.decoration, TextDecoration.lineThrough);
    expect(await tester.runAsync(() => libro.stock(id)), 4);
    expect(await tester.runAsync(plata), 0);
    expect(await tester.runAsync(() => libro.cajaEsperada()), 20000);
    final abiertos = await tester.runAsync(() => libro.pedidos());
    expect(abiertos!.single.renglones.single.cantidad, 10);
    await soltarAviso(tester);
  });

  testWidgets('un doble toque al guardar no anota dos llegadas', (tester) async {
    final id = await tester.runAsync(() async {
      final p = await cocaCola();
      await libro.registrarConteo(p, 3);
      return p;
    });
    await abrir(tester, const PantallaLlego());
    await tocar(tester, find.byKey(const Key('agregar_producto')));
    await tocar(tester, find.byKey(Key('producto_$id')));
    await tocar(tester, find.byKey(Key('mas_$id')));
    await tocar(tester, find.byKey(const Key('listo_varios')));
    await tocar(tester, find.byKey(const Key('siguiente_llegada')));
    await tocar(tester, find.byKey(const Key('pague_caja')));
    await tocar(tester, find.byKey(const Key('tecla_5')));
    await tocar(tester, find.byKey(const Key('ver_resumen')));
    final guardar = find.byKey(const Key('guardar_llegada'));
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.tap(guardar, warnIfMissed: false);
    await tester.pumpAndSettle();
    final llegadas = await tester.runAsync(() => libro.llegadasEntre(0, ahora + 300000));
    expect(llegadas!.length, 1);
    expect(llegadas.single.renglones.single.cantidad, 2);
    expect(await tester.runAsync(compras), 1);
    expect(await tester.runAsync(() => libro.stock(id!)), 5);
    expect(await tester.runAsync(plata), -500);
    await soltarAviso(tester);
  });

  testWidgets('volver con algo puesto pregunta, y ya no viene cierra el pedido', (tester) async {
    late String id, pid;
    await tester.runAsync(() async {
      id = await cocaCola();
      pid = await libro.registrarPedido(
        {id: 3},
        proveedor: 'Embol',
        paraCuando: DateTime(2026, 12, 16).millisecondsSinceEpoch,
      );
    });
    await abrir(tester, const PantallaMercaderia());
    expect(find.text('Tenía que llegar ayer'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('anotar_pedido')));
    await tocar(tester, find.byKey(const Key('cuando_manana')));
    await volver(tester);
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('seguir_aca')));
    expect(find.textContaining('Mañana · elegido'), findsOneWidget);
    await volver(tester);
    await tocar(tester, find.byKey(const Key('salir_igual')));
    expect(find.byType(PantallaPedido), findsNothing);
    await tocar(tester, find.byKey(Key('ver_$pid')));
    await tocar(tester, find.byKey(const Key('ya_no_viene')));
    await tocar(tester, find.byKey(const Key('seguir_pedido')));
    expect(find.byType(PantallaPedido), findsOneWidget);
    await tocar(tester, find.byKey(const Key('ya_no_viene')));
    await tocar(tester, find.byKey(const Key('confirmar_no_viene')));
    expect(find.text('No estás esperando nada.'), findsOneWidget);
    expect(await tester.runAsync(() => libro.pedidos()), isEmpty);
    expect(await tester.runAsync(() => libro.stock(id)), isNull);
    await soltarAviso(tester);
  });

  testWidgets('letra al 200 % en 360×800 no se corta', (tester) async {
    late String id, pid;
    await tester.runAsync(() async {
      id = await cocaCola();
      pid = await libro.registrarPedido({id: 4}, proveedor: 'Embol');
    });
    const chico = Size(360, 800);
    await abrir(tester, const PantallaMercaderia(), escala: 2, tamano: chico, pixel: 1);
    await tester.scrollUntilVisible(
      find.byKey(const Key('anotar_pedido')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.getSize(find.byKey(const Key('anotar_pedido'))).height, greaterThanOrEqualTo(60));
    await tester.scrollUntilVisible(
      find.byKey(const Key('buscar')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);

    await abrir(tester, const PantallaPedido(), escala: 2, tamano: chico, pixel: 1);
    await tester.scrollUntilVisible(
      find.byKey(const Key('cuando_no_se')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);

    await abrir(tester, PantallaLlego(pedidoId: pid), escala: 2, tamano: chico, pixel: 1);
    expect(find.byKey(Key('cant_$id')), findsOneWidget);
    expect(tester.getSize(find.byKey(Key('mas_$id'))).shortestSide, greaterThanOrEqualTo(60));
    expect(tester.takeException(), isNull);

    await abrir(tester, const PantallaLlego(), escala: 2, tamano: chico, pixel: 1);
    expect(find.byKey(const Key('agregar_producto')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await soltarAviso(tester);
  });
}
