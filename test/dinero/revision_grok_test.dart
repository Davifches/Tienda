// Arreglos de la revisión de Grok a la etapa 1 (rev-01-etapa1). Cada test falla sin su arreglo.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = 1765000000000;

  setUp(() {
    ahora = 1765000000000;
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<String> producto() async {
    final p = await libro.crearProducto('Arroz 1 kg');
    await libro.nuevoPrecio(p, esVenta: true, centavos: 900);
    return p;
  }

  test(
    '(1) la caja excluye movimientos con revisar_fecha = 1 aunque tengan fecha',
    () async {
      await db.customStatement(
        'INSERT INTO movimientos (id, tipo, fecha, revisar_fecha, usuario, monto_centavos, creado_en) '
        "VALUES ('44444444-4444-4444-8444-444444444444', 'compra', 5000, 1, 'importacion', 700, 1)",
      );
      expect(await libro.cajaEntre(0, 10000), 0);
    },
  );

  test('(1) porRevisarFecha no cuenta movimientos ya anulados', () async {
    const id = '77777777-7777-4777-8777-777777777777';
    await db.customStatement(
      'INSERT INTO movimientos (id, tipo, fecha, revisar_fecha, usuario, monto_centavos, creado_en) '
      "VALUES ('$id', 'compra', NULL, 1, 'importacion', 500, 1)", // fecha dudosa
    );
    expect(await libro.porRevisarFecha(), 1);
    await libro.anular(id, 'duplicada');
    expect(await libro.porRevisarFecha(), 0);
  });

  test(
    '(2) precio con misma fecha de vigencia y de carga: gana el último cargado',
    () async {
      final p = await libro.crearProducto('Sal 1 kg');
      await libro.nuevoPrecio(
        p,
        esVenta: true,
        centavos: 300,
        vigenteDesde: 100,
      );
      await libro.nuevoPrecio(
        p,
        esVenta: true,
        centavos: 350,
        vigenteDesde: 100,
      );
      await libro.nuevoPrecio(
        p,
        esVenta: true,
        centavos: 400,
        vigenteDesde: 100,
      );
      expect(await libro.precioActual(p, esVenta: true), 400);
    },
  );

  test('(5) saldo de una cuenta que no existe avisa', () async {
    expect(
      libro.saldoCuenta('55555555-5555-4555-8555-555555555555'),
      throwsA(isA<ReglaRota>()),
    );
    final c = await libro.crearCuenta('Cliente de ejemplo');
    expect(await libro.saldoCuenta(c), 0);
  });

  test('(6) consumo propio solo contra la cuenta propia; fiado solo contra cliente', () async {
    final p = await producto();
    final cliente = await libro.crearCuenta('Cliente de ejemplo');
    final propia = await libro.crearCuenta('Consumo propio', propia: true);
    expect(
      libro.registrarSalida(
        p,
        1,
        tipo: TipoSalida.consumoPropio,
        cuentaId: cliente,
      ),
      throwsA(isA<ReglaRota>()),
    );
    expect(
      libro.registrarSalida(p, 1, tipo: TipoSalida.fiado, cuentaId: propia),
      throwsA(isA<ReglaRota>()),
    );
    expect(
      libro.registrarSalida(
        p,
        1,
        tipo: TipoSalida.fiado,
        cuentaId: '66666666-6666-4666-8666-666666666666',
      ),
      throwsA(isA<ReglaRota>()),
    );
    await libro.registrarSalida(
      p,
      1,
      tipo: TipoSalida.consumoPropio,
      cuentaId: propia,
    );
    await libro.registrarSalida(
      p,
      1,
      tipo: TipoSalida.fiado,
      cuentaId: cliente,
    );
  });
}
