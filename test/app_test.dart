import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/main.dart';
import 'package:tienda/ui/proveedores.dart';

void main() {
  testWidgets('la app abre en el inicio con los dos botones grandes', (
    tester,
  ) async {
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [baseDatosProvider.overrideWithValue(db)],
        child: const MainApp(),
      ),
    );
    expect(find.text('Vender'), findsOneWidget);
    expect(find.text('Caja de hoy'), findsOneWidget);
    expect(find.text('Guardar respaldo'), findsOneWidget);
  });
}
