// Inicio (copia mandada, Excel del mes) y Restaurar con «Buscar la copia».
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/respaldo.dart';
import 'package:tienda/main.dart';
import 'package:tienda/ui/copia.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late Directory carpeta;
  late File base;
  var ahora = 0;
  var seManda = true;
  final mandados = <String>[];
  File? elegido;

  setUp(() async {
    carpeta = await Directory.systemTemp.createTemp('pantalla_copia_');
    base = File('${carpeta.path}${Platform.pathSeparator}tienda.sqlite');
    ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
    seManda = true;
    mandados.clear();
    elegido = null;
  });
  tearDown(() async {
    try {
      await carpeta.delete(recursive: true);
    } catch (_) {}
  });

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

  Future<void> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          carpetaRespaldosProvider.overrideWith((ref) => carpeta),
          relojProvider.overrideWithValue(() => ahora),
          compartirProvider.overrideWithValue((archivo, texto) async {
            mandados.add(archivo.path);
            return seManda;
          }),
          elegirArchivoProvider.overrideWithValue(() async => elegido),
          baseDatosProvider.overrideWith((ref) {
            final d = BaseDatos(NativeDatabase(base));
            ref.onDispose(d.close);
            return d;
          }),
        ],
        child: MaterialApp(theme: temaTienda(), home: const PantallaInicio()),
      ),
    );
    await esperar(tester);
  }

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await esperar(tester);
  }

  /// Una venta; si [copiar], una copia; y después otra venta.
  Future<void> preparar({bool copiar = false}) async {
    final db = BaseDatos(NativeDatabase(base));
    final libro = Libro(db, reloj: () => ahora);
    final p = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
    await libro.registrarSalida(p, 2);
    if (copiar) {
      elegido = await exportarCopia(
        db,
        carpeta,
        ahora: DateTime(2026, 12, 14, 9),
      );
    }
    await libro.registrarSalida(p, 1);
    await db.close();
  }

  testWidgets('mandar la copia cuenta; cancelar no; pasados 7 días se nota', (
    tester,
  ) async {
    await tester.runAsync(preparar);
    await abrir(tester);
    expect(find.text('Todavía no mandaste ninguna copia'), findsOneWidget);
    expect(find.byKey(const Key('copia_atrasada')), findsOneWidget);

    seManda = false; // cerró la ventana de compartir sin elegir
    await tocar(tester, find.byKey(const Key('ir_guardar')));
    expect(mandados.single, endsWith('.zip'));
    expect(find.text('Todavía no mandaste ninguna copia'), findsOneWidget);

    seManda = true;
    ahora += 1000;
    await tocar(tester, find.byKey(const Key('ir_guardar')));
    expect(find.text('Última copia mandada: hoy'), findsOneWidget);
    expect(find.byKey(const Key('copia_atrasada')), findsNothing);
  });

  testWidgets('hace 8 días: aviso', (tester) async {
    await tester.runAsync(() async {
      final db = BaseDatos(NativeDatabase(base));
      await marcarCopiaMandada(
        db,
        DateTime(2026, 12, 7, 20).millisecondsSinceEpoch,
      );
      await db.close();
    });
    await abrir(tester);
    expect(find.text('Última copia mandada: hace 8 días'), findsOneWidget);
    expect(find.byKey(const Key('copia_atrasada')), findsOneWidget);
    final handle = tester.ensureSemantics();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('Excel del mes: elige el mes y lo comparte', (tester) async {
    await tester.runAsync(preparar);
    await abrir(tester);
    await tocar(tester, find.byKey(const Key('ir_excel')));
    await tocar(tester, find.text('Diciembre 2026 (este mes)'));
    expect(mandados.single, endsWith('tienda-2026-12.xlsx'));
    expect(File(mandados.single).existsSync(), isTrue);
    // Compartir el Excel no es mandar la copia.
    expect(find.text('Todavía no mandaste ninguna copia'), findsOneWidget);
  });

  testWidgets(
    'buscar la copia: dice qué trae, avisa que tiene menos y restaura',
    (tester) async {
      await tester.runAsync(() => preparar(copiar: true));
      await abrir(tester);
      await tocar(tester, find.byKey(const Key('ir_restaurar')));
      await tocar(tester, find.byKey(const Key('buscar_copia')));
      expect(find.text('Copia del 14/12/2026  09:00'), findsOneWidget);
      expect(
        find.text(
          'La copia trae 1 apunte de la tienda.\n'
          'Ahora tenés 2 apuntes de la tienda.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('copia_con_menos')), findsOneWidget);
      await tocar(tester, find.byKey(const Key('confirmar_restaurar')));
      await esperar(tester);
      expect(find.text('Listo: copia restaurada'), findsOneWidget);
      final c = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      final n = await tester.runAsync(
        () => contarAnotaciones(c.read(baseDatosProvider)),
      );
      expect(n, 1);
      quitarAviso(tester.element(find.byType(MaterialApp)));
    },
  );

  testWidgets('un archivo cualquiera se rechaza; no elegir nada no hace nada', (
    tester,
  ) async {
    await tester.runAsync(preparar);
    await abrir(tester);
    await tocar(tester, find.byKey(const Key('ir_restaurar')));
    await tocar(tester, find.byKey(const Key('buscar_copia')));
    expect(find.byType(AlertDialog), findsNothing);
    elegido = File('${carpeta.path}${Platform.pathSeparator}foto.jpg')
      ..writeAsStringSync('no soy copia');
    await tocar(tester, find.byKey(const Key('buscar_copia')));
    expect(
      find.text('Este archivo no es una copia de la tienda.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    quitarAviso(tester.element(find.byType(MaterialApp)));
  });

  testWidgets(
    'al abrir se hacen solos la copia del día y el Excel del mes que terminó',
    (tester) async {
      await tester.runAsync(preparar);
      ahora = DateTime(2027, 1, 2, 8).millisecondsSinceEpoch;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            carpetaRespaldosProvider.overrideWith((ref) => carpeta),
            relojProvider.overrideWithValue(() => ahora),
            catalogoInicialProvider.overrideWith((ref) async {}),
            baseDatosProvider.overrideWith((ref) {
              final d = BaseDatos(NativeDatabase(base));
              ref.onDispose(d.close);
              return d;
            }),
          ],
          child: const MainApp(),
        ),
      );
      await esperar(tester);
      final nombres = carpeta
          .listSync(recursive: true)
          .map((e) => e.uri.pathSegments.last);
      expect(nombres, contains('tienda-auto-2027-01-02_080000.sqlite'));
      expect(nombres, contains('tienda-2026-12.xlsx'));
      expect(nombres.where((n) => n.endsWith('.parcial')), isEmpty);
    },
  );
}
