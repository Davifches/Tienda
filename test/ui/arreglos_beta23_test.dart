// Una prueba por arreglo de pantalla (6, 7, 10, 12, 13, 14, 15, 16 y 17).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';
import 'package:tienda/ui/cobrar.dart';
import 'package:tienda/ui/contar.dart';
import 'package:tienda/ui/gasto.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/mercaderia.dart';
import 'package:tienda/ui/monto.dart';
import 'package:tienda/ui/numeros.dart';
import 'package:tienda/ui/producto.dart';
import 'package:tienda/ui/productos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/repaso.dart';
import 'package:tienda/ui/restaurar.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';
import 'package:tienda/ui/venta_guardada.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = DateTime(2026, 12, 15, 12);

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 15, 12);
    libro = Libro(db, reloj: () => ahora.millisecondsSinceEpoch);
  });
  tearDown(() => db.close());

  Future<void> esperar(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    BaseDatos? base,
    AlmacenVenta? almacen,
    double escala = 1,
    Size tamano = const Size(1080, 2340),
    double pixel = 2.75,
    int Function()? reloj,
  }) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = pixel;
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          baseDatosProvider.overrideWithValue(base ?? db),
          relojProvider.overrideWithValue(
            reloj ?? () => ahora.millisecondsSinceEpoch,
          ),
          if (almacen != null) almacenVentaProvider.overrideWithValue(almacen),
        ],
        child: MaterialApp(theme: temaTienda(), home: pantalla),
      ),
    );
    await esperar(tester);
  }

  /// Empuja la pantalla sobre un botón, para que «Salir» tenga a dónde volver.
  Future<void> entrar(
    WidgetTester tester,
    Widget Function() pantalla, {
    AlmacenVenta? almacen,
  }) async {
    await abrir(
      tester,
      Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: FilledButton(
              onPressed: () => Navigator.of(ctx).push(
                MaterialPageRoute<void>(builder: (_) => pantalla()),
              ),
              child: const Text('entrar'),
            ),
          ),
        ),
      ),
      almacen: almacen,
    );
    await tester.tap(find.text('entrar'));
    await esperar(tester);
  }

  Future<String> producto(
    String nombre, {
    int? precio,
    EstadoProducto estado = EstadoProducto.activo,
    bool favorito = false,
  }) async {
    final id = await libro.crearProducto(nombre, estado: estado);
    if (precio != null) {
      await libro.nuevoPrecio(id, esVenta: true, centavos: precio);
    }
    if (favorito) await libro.marcarFavorito(id, true);
    return id;
  }

  Future<void> teclas(WidgetTester tester, List<String> ts) async {
    for (final t in ts) {
      await tester.ensureVisible(find.byKey(Key('tecla_$t')));
      await tester.tap(find.byKey(Key('tecla_$t')));
      await tester.pump();
    }
  }

  Future<int> conteos() async {
    final fila = await db
        .customSelect('SELECT count(*) AS n FROM conteos')
        .getSingle();
    return fila.read<int>('n');
  }

  testWidgets('6 el precio real se ve y Guardar solo si cambió', (tester) async {
    late String barato;
    late String arroz;
    await tester.runAsync(() async {
      barato = await producto('Caramelo', precio: 20);
      arroz = await producto('Arroz', precio: 120);
    });

    await abrir(tester, PantallaProducto(id: barato));
    expect(find.text('Bs 0,20'), findsOneWidget);
    expect(find.text('Bs 0,50'), findsNothing);
    expect(find.textContaining('Guardar Bs'), findsNothing);
    expect(find.text('Este precio está bien'), findsOneWidget);
    expect(
      await tester.runAsync(() => libro.historialPrecios(barato, esVenta: true)),
      [20],
    );

    await abrir(tester, PantallaProducto(id: arroz));
    await tester.ensureVisible(find.byKey(const Key('escribir_precio')));
    await tester.tap(find.byKey(const Key('escribir_precio')));
    await esperar(tester);
    await teclas(tester, ['1', ',', '3', '0']);
    await tester.tap(find.byKey(const Key('usar_precio')));
    await esperar(tester);
    expect(find.text('Guardar Bs 1,30'), findsOneWidget);
    expect(
      await tester.runAsync(() => libro.historialPrecios(arroz, esVenta: true)),
      [120],
    );
    ahora = DateTime(2026, 12, 15, 13);
    await tester.tap(find.byKey(const Key('guardar_precio')));
    await esperar(tester);
    expect(
      await tester.runAsync(() => libro.historialPrecios(arroz, esVenta: true)),
      [130, 120],
    );
  });

  testWidgets('7 restaurar dice que se reemplaza todo lo anotado', (
    tester,
  ) async {
    final carpeta = await Directory.systemTemp.createTemp('arr23_');
    addTearDown(() async {
      try {
        await carpeta.delete(recursive: true);
      } catch (_) {}
    });
    final archivo = File('${carpeta.path}${Platform.pathSeparator}tienda.sqlite');
    final propia = BaseDatos(NativeDatabase(archivo));
    addTearDown(propia.close);
    final otro = Libro(propia, reloj: () => ahora.millisecondsSinceEpoch);
    await otro.crearProducto('Pan', estado: EstadoProducto.activo);
    await exportarRespaldo(
      propia,
      carpeta,
      ahora: DateTime(2026, 12, 15, 20, 30),
    );

    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          carpetaRespaldosProvider.overrideWith((ref) => carpeta),
          relojProvider.overrideWithValue(() => ahora.millisecondsSinceEpoch),
          baseDatosProvider.overrideWithValue(propia),
        ],
        child: MaterialApp(
          theme: temaTienda(),
          home: const PantallaRestaurar(),
        ),
      ),
    );
    await esperar(tester);
    await tester.tap(find.text('15/12/2026  20:30'));
    await esperar(tester);
    expect(
      find.textContaining('ventas, fiados, caja y precios'),
      findsOneWidget,
    );
    expect(find.textContaining('las cuentas de este teléfono'), findsNothing);
  });

  testWidgets('10 al volver se conserva la cantidad; stock negativo pide el total', (
    tester,
  ) async {
    final id = (await tester.runAsync(() => producto('Arroz', precio: 1000)))!;
    await abrir(tester, PantallaLlegada(productoId: id));
    await tester.tap(find.byKey(const Key('cant_1')));
    await tester.tap(find.byKey(const Key('cant_2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('cant_listo')));
    await esperar(tester);
    expect(find.text('¿Cuánto pagaste?'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    expect(
      tester.widget<Text>(find.byKey(const Key('cantidad_escrita'))).data,
      '12',
    );

    await tester.runAsync(() async {
      final antes = ahora;
      ahora = DateTime(2026, 12, 15, 8);
      await libro.registrarConteo(id, 2);
      ahora = DateTime(2026, 12, 15, 10);
      await libro.registrarSalida(id, 5);
      ahora = antes;
    });
    expect(await tester.runAsync(() => libro.stock(id)), -3);
    await abrir(tester, PantallaLlegada(productoId: id));
    await tester.tap(find.byKey(const Key('cant_2')));
    await tester.tap(find.byKey(const Key('cant_listo')));
    await esperar(tester);
    await tester.tap(find.byKey(const Key('no_se')));
    await esperar(tester);
    expect(find.byKey(const Key('stock_negativo')), findsOneWidget);
    expect(find.textContaining('Hay menos de cero'), findsOneWidget);
    expect(await tester.runAsync(() => libro.stock(id)), -3);
  });

  testWidgets('12 no guarda un conteo que ella no hizo', (tester) async {
    final id = (await tester.runAsync(() async {
      final p = await producto('Arroz', precio: 1000);
      final antes = ahora;
      ahora = DateTime(2026, 12, 1, 8);
      await libro.registrarConteo(p, 8);
      ahora = DateTime(2026, 12, 15, 9);
      await libro.registrarSalida(p, 1);
      ahora = antes;
      return p;
    }))!;

    await entrar(tester, () => const PantallaContar());
    expect(tester.widget<Text>(find.byKey(const Key('cantidad'))).data, '?');
    final antes = await tester.runAsync(conteos);
    await tester.tap(find.byKey(const Key('anotar_conteo')));
    await esperar(tester);
    expect(find.textContaining('Escribí cuántos quedan'), findsOneWidget);
    expect(await tester.runAsync(conteos), antes);

    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    await tester.tap(find.text('entrar'));
    await esperar(tester);
    expect(find.text('Sí, hay 7'), findsOneWidget);
    expect(find.byKey(const Key('aviso_calculo')), findsOneWidget);
    await tester.tap(find.byKey(const Key('aceptar_calculo')));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('cantidad'))).data, '7');
    expect(await tester.runAsync(conteos), antes);
    await tester.tap(find.byKey(const Key('anotar_conteo')));
    await esperar(tester);
    expect(await tester.runAsync(() => libro.stock(id)), 7);
    expect(await tester.runAsync(conteos), antes! + 1);
  });

  testWidgets('13 fiado pregunta si el cliente nuevo ya está', (tester) async {
    await tester.runAsync(() async {
      await producto('Coca', precio: 1300, favorito: true);
      await libro.crearCuenta('Ana Pérez');
    });
    await abrir(tester, const PantallaVender());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('fiado')));
    await esperar(tester);
    expect(find.text('¿A quién le fiás?'), findsOneWidget);
    expect(find.byKey(const Key('buscar_cliente')), findsNothing);
    await tester.tap(find.byKey(const Key('cliente_nuevo')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Ana Perez',
    );
    await tester.tap(find.text('Listo'));
    await esperar(tester);
    expect(find.text('Ya está Ana Pérez'), findsOneWidget);
    expect(find.text('¿Es la misma persona?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('es_la_misma')));
    await esperar(tester);
    final cuentas = await tester.runAsync(
      () => db
          .customSelect(
            "SELECT count(*) AS n FROM cuentas WHERE tipo = 'cliente'",
          )
          .getSingle(),
    );
    expect(cuentas!.read<int>('n'), 1);

    await tester.runAsync(() async {
      for (var i = 0; i < 8; i++) {
        await libro.crearCuenta('Vecina $i');
      }
    });
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('fiado')));
    await esperar(tester);
    expect(find.byKey(const Key('buscar_cliente')), findsOneWidget);
  });

  testWidgets('14 salir con un monto pregunta, y un fallo no frena la venta', (
    tester,
  ) async {
    await entrar(tester, () => const PantallaGasto());
    await tester.tap(find.byKey(const Key('tecla_5')));
    await tester.pump();
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('seguir_aca')));
    await tester.pumpAndSettle();
    expect(find.text('Gasté'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salir_igual')));
    await esperar(tester);
    expect(find.text('entrar'), findsOneWidget);

    final id = (await tester.runAsync(() => producto('Arroz', precio: 1000)))!;
    await entrar(tester, () => PantallaLlegada(productoId: id));
    await tester.tap(find.byKey(const Key('cant_3')));
    await tester.tap(find.byKey(const Key('cant_listo')));
    await esperar(tester);
    await tester.tap(find.byKey(const Key('tecla_4')));
    await tester.pump();
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('seguir_aca')));
    await tester.pumpAndSettle();
    expect(find.text('¿Cuánto pagaste?'), findsOneWidget);

    await entrar(tester, () => const PantallaPagoSuelto());
    await tester.tap(find.byKey(const Key('tecla_2')));
    await tester.pump();
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.text('¿Salir sin guardar?'), findsOneWidget);

    final coca = (await tester.runAsync(
      () => producto('Coca', precio: 500, favorito: true),
    ))!;
    final lento = _AlmacenLento(
      jsonEncode({
        'version': 1,
        'grupo': 'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee',
        'cantidades': {id: 2},
        'sueltos': <int>[],
      }),
    );
    await abrir(tester, const PantallaVender(), almacen: lento);
    await tester.tap(find.text('Coca'));
    await tester.pump();
    lento.espera.complete();
    await esperar(tester);
    final venta = ProviderScope.containerOf(
      tester.element(find.byType(PantallaVender)),
    ).read(ventaProvider);
    expect(venta.cantidades[id], 2);
    expect(venta.cantidades[coca], 1);

    await abrir(tester, const PantallaVender(), almacen: _AlmacenFalla());
    await tester.tap(find.text('Coca'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.textContaining('No pude guardar la venta en el teléfono'),
      findsOneWidget,
    );
    await tester.tap(find.text('Coca'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.textContaining('No pude guardar la venta en el teléfono'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('total')), findsOneWidget);
  });

  testWidgets('15 sin texto técnico, y Cobrar suelta los botones si falla', (
    tester,
  ) async {
    final rota = BaseDatos(NativeDatabase.memory());
    await rota.close();
    await abrir(tester, const PantallaProductos(), base: rota);
    expect(
      find.text('No pude leer esto. Cerrá la pantalla y abrila de nuevo.'),
      findsOneWidget,
    );
    expect(find.textContaining('Error:'), findsNothing);
    expect(find.textContaining('Sqlite'), findsNothing);

    await abrir(tester, const PantallaRepaso(), base: rota);
    expect(
      find.text('No pude leer esto. Cerrá la pantalla y abrila de nuevo.'),
      findsOneWidget,
    );
    expect(find.textContaining('Error:'), findsNothing);

    var veces = 0;
    await abrir(
      tester,
      PantallaCobrar(
        totalCentavos: 1300,
        anotar: () async {
          veces++;
          throw Exception('sql');
        },
        anular: (_) async {},
      ),
    );
    await tester.tap(find.byKey(const Key('me_dio_justo')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('No se anotó. Probá otra vez.'), findsOneWidget);
    expect(find.textContaining('sql'), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('me_dio_justo'))).onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('me_dio_justo')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(veces, 2);
  });

  testWidgets('16 letra al 200 % en 360×800 no revienta', (tester) async {
    const chico = Size(360, 800);
    await tester.runAsync(
      () => producto(
        'Gaseosa cola retornable de dos litros y medio',
        precio: 1300,
        favorito: true,
      ),
    );
    await abrir(
      tester,
      const PantallaInicio(),
      escala: 2,
      tamano: chico,
      pixel: 1,
    );
    expect(tester.takeException(), isNull);

    await abrir(
      tester,
      const PantallaVender(),
      escala: 2,
      tamano: chico,
      pixel: 1,
    );
    await tester.tap(find.textContaining('Gaseosa'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('ver_cuenta')));
    await esperar(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    await tester.tap(find.byKey(const Key('cobrar')));
    await esperar(tester);
    expect(find.text('¿Con cuánto te paga?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Volver'));
    await esperar(tester);
    await tester.tap(find.byKey(const Key('ir_monto')));
    await esperar(tester);
    expect(find.text('¿Cuánto es?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('17 estados con palabras claras y No se vendió solo lo ya vendido', (
    tester,
  ) async {
    await abrir(tester, const PantallaProductos());
    expect(find.text('Todavía no hay productos.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('buscar')), 'zzz');
    await esperar(tester);
    expect(find.text('No hay productos con ese nombre.'), findsOneWidget);

    await tester.runAsync(() async {
      await producto('Pan', estado: EstadoProducto.activo);
      await producto('Azúcar', estado: EstadoProducto.inactivo);
      await producto('Fideo', estado: EstadoProducto.pendienteVerificar);
      await producto('Vela', estado: EstadoProducto.descontinuado);
      await producto('Nunca');
      final viejo = await producto('Viejo');
      await libro.nuevoPrecio(viejo, esVenta: true, centavos: 100);
      final antes = ahora;
      ahora = DateTime(2026, 12, 1, 9);
      await libro.registrarSalida(viejo, 1);
      ahora = antes;
    });
    await abrir(tester, const PantallaProductos());
    expect(find.textContaining('Lo vendo'), findsWidgets);
    expect(find.textContaining('Ahora no'), findsOneWidget);
    expect(find.textContaining('Falta mirar'), findsOneWidget);
    expect(find.textContaining('Ya no lo traigo'), findsNothing);
    await tester.tap(find.byKey(const Key('ver_descontinuados')));
    await esperar(tester);
    expect(find.textContaining('Ya no lo traigo'), findsOneWidget);
    expect(find.text('descontinuado'), findsNothing);
    expect(find.text('activo'), findsNothing);

    await abrir(tester, const PantallaNumeros());
    expect(find.text('Viejo'), findsOneWidget);
    expect(find.text('Nunca'), findsNothing);
  });
}

/// Lee el archivo cuando se lo pide. Lo que se toca mientras tanto no lo pisa.
class _AlmacenLento implements AlmacenVenta {
  _AlmacenLento(this.contenido);
  String? contenido;
  final espera = Completer<void>();

  @override
  Future<String?> leer() async {
    final texto = contenido;
    await espera.future;
    return texto;
  }

  @override
  Future<bool> escribir(String? c) async {
    contenido = c;
    return true;
  }
}

class _AlmacenFalla implements AlmacenVenta {
  @override
  Future<String?> leer() async => null;

  @override
  Future<bool> escribir(String? c) async => false;
}
