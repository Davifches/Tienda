import 'dart:ui' show Size;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/main.dart';
import 'package:tienda/ui/proveedores.dart';

void main() {
  testWidgets('la app abre en el inicio con Vender y los botones de siempre', (
    tester,
  ) async {
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    // Pantalla alta de celular: la lista de Inicio arma solo lo que se ve.
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [baseDatosProvider.overrideWithValue(db)],
        child: const MainApp(),
      ),
    );
    expect(find.text('Vender'), findsOneWidget);
    expect(find.text('Caja de hoy'), findsOneWidget);
    expect(find.text('Guardar copia'), findsOneWidget);
  });
}
