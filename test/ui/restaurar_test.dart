// Pantalla «Restaurar una copia» y los botones nuevos de Inicio.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';
import 'package:tienda/ui/fiado.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/restaurar.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late Directory carpeta;
  late File base;
  late String cliente;
  final ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;

  setUp(() async {
    carpeta = await Directory.systemTemp.createTemp('pantalla_restaurar_');
    base = File('${carpeta.path}${Platform.pathSeparator}tienda.sqlite');
  });
  tearDown(() async {
    try {
      await carpeta.delete(recursive: true);
    } catch (_) {}
  });

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          carpetaRespaldosProvider.overrideWith((ref) => carpeta),
          relojProvider.overrideWithValue(() => ahora),
          baseDatosProvider.overrideWith((ref) {
            final d = BaseDatos(NativeDatabase(base));
            ref.onDispose(d.close);
            return d;
          }),
        ],
        child: MaterialApp(theme: temaTienda(), home: const PantallaInicio()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> esperar(WidgetTester tester) async {
    // La base y los archivos son de verdad: se alterna tiempo real y tiempo del test.
    // Cada paso de archivo necesita una vuelta: se sigue mientras algo esté trabajando.
    for (var i = 0; i < 600; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 5));
      final ocupado =
          find.byType(CircularProgressIndicator).evaluate().isNotEmpty ||
          find.textContaining('…').evaluate().isNotEmpty;
      if (i >= 120 && !ocupado) break;
    }
    await tester.pumpAndSettle();
  }

  // Una base con 30 Bs de fiado, un respaldo, y después un pago de 25 Bs.
  Future<void> preparar({bool conRespaldo = true}) async {
    final db = BaseDatos(NativeDatabase(base));
    final libro = Libro(db, reloj: () => ahora);
    final p = await libro.crearProducto(
      'Arroz 1 kg',
      estado: EstadoProducto.activo,
    );
    await libro.nuevoPrecio(p, esVenta: true, centavos: 1000);
    cliente = await libro.crearCuenta('Cliente 1');
    await libro.registrarSalida(
      p,
      3,
      tipo: TipoSalida.fiado,
      cuentaId: cliente,
    );
    if (conRespaldo) {
      await exportarRespaldo(
        db,
        carpeta,
        ahora: DateTime(2026, 12, 15, 20, 30),
      );
    }
    await libro.registrarCobro(cliente, 2500);
    await db.close();
  }

  testWidgets('Inicio tiene los botones de Fiado, Productos y Restaurar', (
    tester,
  ) async {
    await abrir(tester);
    expect(find.byKey(const Key('ir_fiado')), findsOneWidget);
    expect(find.byKey(const Key('ir_productos')), findsOneWidget);
    expect(find.byKey(const Key('ir_restaurar')), findsOneWidget);
    await tester.tap(find.byKey(const Key('ir_fiado')));
    await esperar(tester);
    expect(find.byType(PantallaFiado), findsOneWidget);
  });

  testWidgets('restaurar: confirma, y vuelven los saldos del respaldo', (
    tester,
  ) async {
    await tester.runAsync(preparar);
    await abrir(tester);
    await tester.ensureVisible(find.byKey(const Key('ir_restaurar')));
    await tester.tap(find.byKey(const Key('ir_restaurar')));
    await esperar(tester);
    expect(find.text('15/12/2026  20:30'), findsOneWidget);

    await tester.tap(find.text('15/12/2026  20:30'));
    await esperar(tester);
    expect(
      find.text(
        'Vas a ver la tienda de ese día. '
        'Lo de ahora queda guardado, para poder volver atrás.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('confirmar_restaurar')));
    await esperar(tester);
    expect(find.text('Listo: copia restaurada'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final saldo = await tester.runAsync(
      () => container.read(libroProvider).saldoCuenta(cliente),
    );
    expect(saldo, 3000); // sin el pago de 25 Bs que vino después del respaldo
    quitarAviso(tester.element(find.byType(MaterialApp)));
  });

  testWidgets('cancelar no cambia nada', (tester) async {
    await tester.runAsync(preparar);
    await abrir(tester);
    await tester.ensureVisible(find.byKey(const Key('ir_restaurar')));
    await tester.tap(find.byKey(const Key('ir_restaurar')));
    await esperar(tester);
    await tester.tap(find.text('15/12/2026  20:30'));
    await esperar(tester);
    await tester.ensureVisible(find.text('No, cancelar'));
    await tester.tap(find.text('No, cancelar'));
    await esperar(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    final saldo = await tester.runAsync(
      () => container.read(libroProvider).saldoCuenta(cliente),
    );
    expect(saldo, 500);
  });

  testWidgets('sin copias avisa; y cumple la guía de accesibilidad', (
    tester,
  ) async {
    await abrir(tester);
    final handle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await tester.ensureVisible(find.byKey(const Key('ir_restaurar')));
    await tester.tap(find.byKey(const Key('ir_restaurar')));
    await esperar(tester);
    expect(
      find.text('No hay copias guardadas en este teléfono.'),
      findsOneWidget,
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('letra al 200 % en 360×800, sin cortes', (tester) async {
    await tester.runAsync(preparar);
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          carpetaRespaldosProvider.overrideWith((ref) => carpeta),
          relojProvider.overrideWithValue(() => ahora),
          baseDatosProvider.overrideWith((ref) {
            final d = BaseDatos(NativeDatabase(base));
            ref.onDispose(d.close);
            return d;
          }),
        ],
        child: MaterialApp(
          theme: temaTienda(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: const PantallaRestaurar(),
        ),
      ),
    );
    await esperar(tester);
    expect(find.text('Volver a una copia vieja'), findsOneWidget);
    expect(
      find.text('La que mandaste por WhatsApp, o ya está en el celular.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    final fecha = find.text('15/12/2026  20:30');
    await tester.scrollUntilVisible(
      fecha,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    final zona = tester
        .getRect(fecha)
        .intersect(const Rect.fromLTWH(4, 4, 352, 792));
    expect(zona.isEmpty, isFalse);
    await tester.tapAt(zona.center);
    await esperar(tester);
    expect(
      find.textContaining('Vas a ver la tienda de ese día.'),
      findsOneWidget,
    );
    expect(find.text('12 apuntes de la tienda'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('No, cancelar'));
    await esperar(tester);
    expect(tester.takeException(), isNull);
  });
}
