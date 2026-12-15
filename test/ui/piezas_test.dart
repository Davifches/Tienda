import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/ui/piezas/cartelito_precio.dart';
import 'package:tienda/ui/piezas/foto_producto.dart';
import 'package:tienda/ui/piezas/teclado_grande.dart';

Widget _en(Widget w) => MaterialApp(home: Scaffold(body: Center(child: w)));

void main() {
  testWidgets('cartelito: confirmado, falta confirmar y sin precio se leen sin el color', (t) async {
    await t.pumpWidget(_en(const CartelitoPrecio(centavos: 1250, confirmado: true)));
    expect(find.text('Bs 12,50'), findsOneWidget);
    expect(find.text('confirmado'), findsOneWidget);
    await t.pumpWidget(_en(const CartelitoPrecio(centavos: 1250, confirmado: false)));
    expect(find.text('falta confirmar'), findsOneWidget);
    await t.pumpWidget(_en(const CartelitoPrecio(centavos: null, confirmado: false)));
    expect(find.text('Poner precio'), findsOneWidget);
  });

  testWidgets('teclado grande: escribe 12,5 → 1250 centavos; máximo 2 decimales; borrar', (t) async {
    int? ultimo;
    await t.pumpWidget(_en(TecladoGrande(alCambiar: (c) => ultimo = c)));
    for (final k in ['1', '2', ',', '5', '7', '9']) {
      await t.tap(find.byKey(Key('tecla_$k')));
    }
    expect(ultimo, 1257); // el tercer decimal se ignora
    await t.tap(find.byKey(const Key('tecla_borrar')));
    await t.tap(find.byKey(const Key('tecla_borrar')));
    expect(ultimo, 1200);
    await t.pump();
    expect(find.text('Bs 12,'), findsOneWidget);
  });

  testWidgets('foto: sin foto ni catálogo muestra el dibujo del estante, nunca un hueco', (t) async {
    await t.pumpWidget(_en(const FotoProducto(codigoOrigen: 'T-001', estante: 'Bebidas')));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.local_drink), findsOneWidget);
    await t.pumpWidget(_en(const FotoProducto(fotoRuta: 'no_existe.jpg', estante: 'Helados')));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.icecream), findsOneWidget);
  });
}
