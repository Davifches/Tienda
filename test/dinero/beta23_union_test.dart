import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db);
  });
  tearDown(() => db.close());

  test('fiado sin fecha y con nota propia no suma como venta en el historial', () async {
    final juana = await libro.crearCuenta('Juana');
    await libro.registrarFiado(
      juana,
      montoSuelto: 5000,
      fechaDudosa: true,
      nota: 'del cuaderno azul',
    );
    final ahora = DateTime.now().millisecondsSinceEpoch;
    final h = await Estadisticas(libro).historialEntre(ahora - 86400000, ahora + 86400000);
    expect(Estadisticas.totalesPorForma(h)['todo'], 0);
    expect(await libro.saldoCuenta(juana), 5000);
  });

  test('la misma venta no se anota dos veces', () async {
    const grupo = '0f8fad5b-d9cb-469f-a165-70867728950e';
    await libro.registrarVentaVarios({}, montosSueltos: [300], grupoId: grupo);
    expect(await libro.existeGrupo(grupo), isTrue);
    await expectLater(
      libro.registrarVentaVarios({}, montosSueltos: [300], grupoId: grupo),
      throwsA(isA<ReglaRota>()),
    );
  });
}
