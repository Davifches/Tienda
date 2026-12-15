// Tests de dinero (regla 5, D-02). Destino final: test/dinero/ (protegido), con OK del dueño.
// No se editan para que pasen: si fallan, se arregla lib/dinero/dinero.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/dinero/dinero.dart';

void main() {
  group('centavosDesdeTexto', () {
    test('el caso que rompe a double: 4,35 da 435 exacto', () {
      expect(centavosDesdeTexto('4,35'), 435);
      expect(centavosDesdeTexto('4.35'), 435);
    });

    test('enteros y un decimal', () {
      expect(centavosDesdeTexto('4'), 400);
      expect(centavosDesdeTexto('0'), 0);
      expect(centavosDesdeTexto('4,5'), 450);
      expect(centavosDesdeTexto('0,1'), 10);
      expect(centavosDesdeTexto(',5'), 50);
      expect(centavosDesdeTexto('12,'), 1200);
    });

    test('acepta el prefijo Bs y espacios', () {
      expect(centavosDesdeTexto(' Bs 12,50 '), 1250);
      expect(centavosDesdeTexto('Bs.3'), 300);
      expect(centavosDesdeTexto('bs 1,05'), 105);
    });

    test('más de 2 decimales no se adivina: puede ser miles (regla 10)', () {
      for (final dudoso in ['1.234', '1,234', '4,355', '0,995', '12.500']) {
        expect(
          () => centavosDesdeTexto(dudoso),
          throwsA(isA<MontoInvalido>()),
          reason: '"$dudoso" es ambiguo',
        );
      }
    });

    test('montos grandes sin perder precisión', () {
      expect(centavosDesdeTexto('999999999,99'), 99999999999);
    });

    test('lo que no se puede leer sin adivinar da error', () {
      for (final malo in [
        '',
        '  ',
        'abc',
        '-4',
        '4,3,5',
        '1.234,50',
        '4 35',
        'Bs',
        '1e3',
      ]) {
        expect(
          () => centavosDesdeTexto(malo),
          throwsA(isA<MontoInvalido>()),
          reason: '"$malo" no debería aceptarse',
        );
      }
    });

    test('demasiado grande da error', () {
      expect(
        () => centavosDesdeTexto('1234567890'),
        throwsA(isA<MontoInvalido>()),
      );
    });
  });

  group('textoDesdeCentavos', () {
    test('formato boliviano con coma', () {
      expect(textoDesdeCentavos(435), 'Bs 4,35');
      expect(textoDesdeCentavos(5), 'Bs 0,05');
      expect(textoDesdeCentavos(0), 'Bs 0,00');
      expect(textoDesdeCentavos(120000), 'Bs 1200,00');
      expect(textoDesdeCentavos(-250), '-Bs 2,50');
    });

    test('ida y vuelta', () {
      for (final c in [0, 1, 99, 100, 435, 1250, 99999]) {
        expect(centavosDesdeTexto(textoDesdeCentavos(c)), c);
      }
    });
  });

  group('montoLinea', () {
    test('precio por cantidad en enteros', () {
      expect(montoLinea(435, 3), 1305);
    });

    test('rechaza cantidad cero o negativa y precio negativo', () {
      expect(() => montoLinea(435, 0), throwsArgumentError);
      expect(() => montoLinea(435, -1), throwsArgumentError);
      expect(() => montoLinea(-1, 1), throwsArgumentError);
    });
  });
}
