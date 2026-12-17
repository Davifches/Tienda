// Hallazgo de la revisión 032: lo pasado del cuaderno no es un fiado de hoy.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  test('el cuaderno no suma en ningún total del historial; un fiado de hoy sí', () async {
    final db = BaseDatos(NativeDatabase.memory());
    addTearDown(db.close);
    var t = DateTime(2026, 12, 16, 10).millisecondsSinceEpoch;
    final libro = Libro(db, reloj: () => t);
    final est = Estadisticas(libro, reloj: () => t);
    final ana = await libro.crearCuenta('Ana');
    await libro.registrarDelCuaderno(ana, montoSuelto: 3000);
    t += 1000;
    final desde = DateTime(2026, 12, 16).millisecondsSinceEpoch;
    final hasta = DateTime(2026, 12, 17).millisecondsSinceEpoch;
    var tot = Estadisticas.totalesPorForma(await est.historialEntre(desde, hasta));
    expect(tot, {'todo': 0, 'billetes': 0, 'qr': 0, 'fiado': 0});

    await libro.registrarFiado(ana, montoSuelto: 700);
    tot = Estadisticas.totalesPorForma(await est.historialEntre(desde, hasta));
    expect(tot, {'todo': 700, 'billetes': 0, 'qr': 0, 'fiado': 700});
    expect(await libro.saldoCuenta(ana), 3700);
  });
}
