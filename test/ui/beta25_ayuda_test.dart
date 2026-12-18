// Cada «?» abre y cierra en 360×800 con la letra al 200 %.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/ui/piezas/ayuda.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  int palabras(String s) =>
      s.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).length;

  testWidgets('cada ayuda abre y cierra sin desbordar', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final ayuda in Ayuda.values) {
      expect(ayuda.pasos.length, inInclusiveRange(1, 4), reason: ayuda.titulo);
      for (final paso in ayuda.pasos) {
        expect(palabras(paso), lessThan(12), reason: '${ayuda.titulo}: $paso');
      }

      await tester.pumpWidget(
        MaterialApp(
          theme: temaTienda(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2),
            ),
            child: child!,
          ),
          home: Scaffold(body: Center(child: BotonAyuda(ayuda))),
        ),
      );
      await tester.pumpAndSettle();

      final boton = tester.getSize(find.byKey(const Key('ayuda')));
      expect(boton.width, 60, reason: ayuda.titulo);
      expect(boton.height, 60, reason: ayuda.titulo);

      await tester.tap(find.byKey(const Key('ayuda')));
      await tester.pumpAndSettle();

      expect(find.text(ayuda.titulo), findsWidgets, reason: ayuda.titulo);
      expect(find.text('Entendí'), findsOneWidget, reason: ayuda.titulo);
      for (var i = 0; i < ayuda.pasos.length; i++) {
        expect(find.text('${i + 1}. ${ayuda.pasos[i]}'), findsOneWidget);
      }
      if (ayuda.ejemplo != null) {
        expect(find.text('Ejemplo: ${ayuda.ejemplo}'), findsOneWidget);
      }
      expect(tester.takeException(), isNull, reason: ayuda.titulo);

      final ancho = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      for (final r in tester.renderObjectList(find.byType(Text))) {
        if (r is! RenderBox || !r.hasSize || !r.attached) continue;
        final caja = r.localToGlobal(Offset.zero) & r.size;
        if (caja.right > ancho + 1 || caja.left < -1) {
          fail(
            '${ayuda.titulo} se sale a los lados '
            '${caja.left.toStringAsFixed(0)}..${caja.right.toStringAsFixed(0)}',
          );
        }
      }

      final entendido = find.text('Entendí');
      await tester.ensureVisible(entendido);
      await tester.pumpAndSettle();
      await tester.tap(entendido);
      await tester.pumpAndSettle();
      expect(find.text('Entendí'), findsNothing, reason: ayuda.titulo);
      expect(tester.takeException(), isNull, reason: ayuda.titulo);
    }
  });
}
