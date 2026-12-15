// Contar, Llegaron más y Llegó mercadería.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/mercaderia.dart';
import 'package:tienda/ui/producto.dart';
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

  Future<void> esperar(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    int Function()? reloj,
    bool chico = false,
  }) async {
    tester.view.physicalSize = chico
        ? const Size(360, 800)
        : const Size(1080, 2340);
    tester.view.devicePixelRatio = chico ? 1 : 2.75;
    addTearDown(tester.view.reset);
    // Árbol limpio: si no, el Navigator conserva las rutas de la apertura anterior.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(reloj ?? () => ahora),
        ],
        child: MaterialApp(
          theme: temaTienda(),
          builder: chico
              ? (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child ?? const SizedBox.shrink(),
                )
              : null,
          home: pantalla,
        ),
      ),
    );
    await esperar(tester);
  }

  Future<String> producto(String nombre) async {
    final id = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    await libro.nuevoPrecio(id, esVenta: true, centavos: 1000);
    return id;
  }

  Future<void> digitos(WidgetTester tester, String numero) async {
    for (final d in numero.split('')) {
      await tester.ensureVisible(find.byKey(Key('cant_$d')));
      await tester.tap(find.byKey(Key('cant_$d')));
    }
    await tester.ensureVisible(find.byKey(const Key('cant_listo')));
    await tester.tap(find.byKey(const Key('cant_listo')));
    await esperar(tester);
  }

  Future<void> pagar(WidgetTester tester, List<String> teclas) async {
    for (final t in teclas) {
      await tester.ensureVisible(find.byKey(Key('tecla_$t')));
      await tester.tap(find.byKey(Key('tecla_$t')));
    }
    await tester.ensureVisible(find.byKey(const Key('anotar_pago')));
    await tester.tap(find.byKey(const Key('anotar_pago')));
    await esperar(tester);
  }

  Future<int> compras() async {
    final fila = await db
        .customSelect(
          "SELECT count(*) AS n FROM movimientos WHERE tipo = 'compra'",
        )
        .getSingle();
    return fila.read<int>('n');
  }

  testWidgets('Contar anota cuántos hay y no pregunta el pago', (tester) async {
    final id = await tester.runAsync(() => producto('Arroz'));
    await abrir(tester, PantallaProducto(id: id!));
    expect(find.text('Sin contar'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('contar')));
    await tester.tap(find.byKey(const Key('contar')));
    await esperar(tester);
    expect(find.text('¿Cuántos hay ahora?'), findsOneWidget);
    expect(find.text('¿Cuánto pagaste?'), findsNothing);

    await digitos(tester, '24');
    expect(find.text('Conteo anotado: 24.'), findsOneWidget);
    expect(find.textContaining('de la caja'), findsNothing);
    await tester.tap(find.byKey(const Key('listo')));
    await esperar(tester);
    expect(tester.widget<Text>(find.byKey(const Key('stock'))).data, '24');
    expect(await tester.runAsync(() => libro.stock(id)), 24);
    expect(await tester.runAsync(compras), 0);
  });

  testWidgets('con monto anota una compra y lo dice: sale de la caja', (
    tester,
  ) async {
    final id = await tester.runAsync(() async {
      final p = await producto('Arroz');
      await libro.registrarConteo(p, 5);
      return p;
    });
    await abrir(
      tester,
      PantallaProducto(id: id!),
      reloj: () => ahora + 60000,
    );
    await tester.ensureVisible(find.byKey(const Key('llegaron')));
    await tester.tap(find.byKey(const Key('llegaron')));
    await esperar(tester);
    expect(find.text('¿Cuántos llegaron?'), findsOneWidget);
    await digitos(tester, '2');
    expect(find.text('¿Cuánto pagaste?'), findsOneWidget);
    await pagar(tester, ['8', ',', '5']);

    expect(
      find.text('Anotado. Salieron Bs 8,50 de la caja.'),
      findsOneWidget,
    );
    final fila = await tester.runAsync(
      () => db
          .customSelect(
            'SELECT monto_centavos, cantidad, producto_id FROM movimientos '
            "WHERE tipo = 'compra'",
          )
          .getSingle(),
    );
    expect(fila!.read<int>('monto_centavos'), 850);
    expect(fila.read<int>('cantidad'), 2);
    expect(fila.read<String>('producto_id'), id);
    expect(
      await tester.runAsync(
        () => libro.cajaEntre(ahora, ahora + 120000),
      ),
      -850,
    );
    expect(await tester.runAsync(() => libro.stock(id)), 7);
  });

  testWidgets('No sé y ya contado: conteo nuevo = había + llegó, sin compra', (
    tester,
  ) async {
    final id = await tester.runAsync(() async {
      final p = await producto('Arroz');
      await libro.registrarConteo(p, 4);
      return p;
    });
    await abrir(tester, PantallaLlegada(productoId: id!));
    await digitos(tester, '3');
    await tester.tap(find.byKey(const Key('no_se')));
    await esperar(tester);

    expect(find.text('Conteo anotado: 7. No anoté un pago.'), findsOneWidget);
    expect(find.textContaining('de la caja'), findsNothing);
    expect(await tester.runAsync(() => libro.stock(id)), 7);
    expect(await tester.runAsync(compras), 0);
  });

  testWidgets('No sé y sin contar: pregunta el total y no asume 0', (
    tester,
  ) async {
    final id = await tester.runAsync(() => producto('Arroz'));
    await abrir(tester, PantallaLlegada(productoId: id!));
    await digitos(tester, '3');
    await tester.tap(find.byKey(const Key('no_se')));
    await esperar(tester);
    expect(find.text('¿Cuántos hay en total?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cant_listo')));
    await tester.pump();
    expect(find.text('Escribí cuántos hay en total.'), findsOneWidget);
    expect(await tester.runAsync(() => libro.stock(id)), isNull);

    await digitos(tester, '11');
    expect(find.text('Conteo anotado: 11. No anoté un pago.'), findsOneWidget);
    expect(await tester.runAsync(() => libro.stock(id)), 11);
    expect(await tester.runAsync(compras), 0);
  });

  testWidgets('desde Inicio: buscar y anotar, o solo el total', (tester) async {
    final azucar = await tester.runAsync(() async {
      await producto('Arroz');
      return producto('Azúcar');
    });
    await abrir(tester, const PantallaMercaderia());
    await tester.enterText(find.byKey(const Key('buscar')), 'AZUCAR');
    await esperar(tester);
    expect(find.textContaining('Arroz'), findsNothing);
    await tester.tap(find.textContaining('Azúcar'));
    await esperar(tester);
    expect(find.text('¿Cuántos llegaron?'), findsOneWidget);
    await digitos(tester, '1');
    await pagar(tester, ['1', '0']);
    expect(find.text('Anotado. Salieron Bs 10,00 de la caja.'), findsOneWidget);
    final compra = await tester.runAsync(
      () => db
          .customSelect(
            "SELECT producto_id, monto_centavos FROM movimientos WHERE tipo = 'compra'",
          )
          .getSingle(),
    );
    expect(compra!.read<String>('producto_id'), azucar);
    expect(compra.read<int>('monto_centavos'), 1000);

    await abrir(tester, const PantallaMercaderia());
    await tester.tap(find.byKey(const Key('solo_total')));
    await esperar(tester);
    expect(find.text('¿Cuánto pagaste en total?'), findsOneWidget);
    await pagar(tester, ['2', '0']);
    expect(find.text('Anotado. Salieron Bs 20,00 de la caja.'), findsOneWidget);
    final suelto = await tester.runAsync(
      () => db
          .customSelect(
            'SELECT producto_id, monto_centavos FROM movimientos '
            "WHERE tipo = 'compra' ORDER BY rowid DESC LIMIT 1",
          )
          .getSingle(),
    );
    expect(suelto!.read<String?>('producto_id'), isNull);
    expect(suelto.read<int>('monto_centavos'), 2000);
    expect(
      await tester.runAsync(() => libro.cajaEntre(0, ahora + 1)),
      -3000,
    );
  });

  testWidgets('letra al 130 % en 360×800, sin cortes', (tester) async {
    final id = await tester.runAsync(() => producto('Arroz'));
    await abrir(tester, const PantallaMercaderia(), chico: true);
    await tester.scrollUntilVisible(
      find.byKey(const Key('solo_total')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);

    await abrir(tester, const PantallaPagoSuelto(), chico: true);
    await tester.scrollUntilVisible(
      find.byKey(const Key('anotar_pago')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('tecla_1')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await abrir(tester, PantallaLlegada(productoId: id!), chico: true);
    await tester.scrollUntilVisible(
      find.byKey(const Key('cant_listo')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await digitos(tester, '1');
    await tester.scrollUntilVisible(
      find.byKey(const Key('no_se')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('tecla_borrar')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
