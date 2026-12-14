import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/main.dart';

void main() {
  testWidgets('la app abre', (tester) async {
    await tester.pumpWidget(const MainApp());
    expect(find.byType(MainApp), findsOneWidget);
  });
}
