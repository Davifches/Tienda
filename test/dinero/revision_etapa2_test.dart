// Arreglos de la revisión de la etapa 2 (revisor de Claude, 15-dic). Datos inventados.
// Protegido por el hook: no se edita para que pase.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/importador.dart';
import 'package:tienda/datos/libro.dart';

const _prod =
    'codigo_origen,nombre,unidad,estado\nP-0001,Gaseosa limón,unidad,activo\n';

void main() {
  late BaseDatos db;
  late Libro libro;
  late Importador imp;
  var ahora = 10000;

  setUp(() {
    ahora = 10000;
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
    imp = Importador(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<int> contar(String tabla) async =>
      (await db.customSelect('SELECT count(*) AS n FROM $tabla').getSingle())
          .read<int>('n');

  test('grave 1: un precio importado nunca pisa el precio que puso la abuela (regla 3)', () async {
    await imp.importar(productosCsv: _prod);
    final p = (await libro.buscarProductos('gaseosa')).single.id;
    await libro.nuevoPrecio(p, esVenta: true, centavos: 600);
    ahora += 1000;
    await imp.importar(
      preciosCsv: 'codigo_origen,tipo,centavos,confianza,fuente\nP-0001,venta,500,alta,otro archivo\n',
    );
    expect(await libro.precioActual(p, esVenta: true), 600);
    expect(await libro.historialPrecios(p, esVenta: true), [600, 500]);
  });

  test(
    'grave 2: reordenar el CSV de compras y reimportar no duplica',
    () async {
      await imp.importar(productosCsv: _prod);
      const cab =
          'fecha,revisar_fecha,codigo_origen,cantidad,monto_centavos,fuente\n';
      const a = '2026-11-03,0,P-0001,1,500,x\n';
      const b = '2026-11-04,0,P-0001,2,1000,x\n';
      await imp.importar(comprasCsv: cab + a + b);
      final inf = await imp.importar(comprasCsv: cab + b + a);
      expect(inf.comprasNuevas, 0);
      expect(inf.comprasYaEstaban, 2);
      expect(await contar('movimientos'), 2);
    },
  );

  test('grave 2b: dos compras idénticas legítimas en el mismo archivo entran las dos', () async {
    await imp.importar(productosCsv: _prod);
    const cab =
        'fecha,revisar_fecha,codigo_origen,cantidad,monto_centavos,fuente\n';
    const a = '2026-11-03,0,P-0001,1,500,x\n';
    final inf = await imp.importar(comprasCsv: cab + a + a);
    expect(inf.comprasNuevas, 2);
    final otra = await imp.importar(comprasCsv: cab + a + a);
    expect(otra.comprasNuevas, 0);
  });

  test(
    'grave 3: precios iguales con distinta confianza no se pierden',
    () async {
      await imp.importar(productosCsv: _prod);
      final inf = await imp.importar(
        preciosCsv:
            'codigo_origen,tipo,centavos,confianza,fuente\n'
            'P-0001,venta,500,alta,x\nP-0001,venta,500,baja,x\n',
      );
      expect(inf.preciosNuevos, 2);
    },
  );

  test('medio 6: buscar sin importar tildes ni mayúsculas', () async {
    await libro.crearProducto('Gaseosa LIMÓN');
    await libro.crearProducto('Piña en lata');
    expect(
      (await libro.buscarProductos('limon')).single.nombre,
      'Gaseosa LIMÓN',
    );
    expect((await libro.buscarProductos('PINA')).single.nombre, 'Piña en lata');
    expect((await libro.buscarProductos('limón')).length, 1);
  });

  test('medio 7: una comilla sin cerrar rechaza el archivo entero, sin importar a medias', () async {
    final inf = await imp.importar(
      productosCsv: 'codigo_origen,nombre,unidad,estado\nP-0001,"Pan,unidad,activo\nP-0002,Leche,unidad,activo\n',
    );
    expect(inf.productosNuevos, 0);
    expect(inf.rechazos.single.motivo, contains('comilla'));
  });

  test('medio 7b: una última fila con "" vacío no se pierde', () {
    expect(leerCsv('a,b\n""'), [
      ['a', 'b'],
      [''],
    ]);
  });

  test('medio 8: precio 0 y años absurdos se rechazan', () async {
    await imp.importar(productosCsv: _prod);
    final inf = await imp.importar(
      preciosCsv: 'codigo_origen,tipo,centavos,confianza,fuente\nP-0001,venta,0,alta,x\n',
      comprasCsv:
          'fecha,revisar_fecha,codigo_origen,cantidad,monto_centavos,fuente\n'
          '0001-01-01,0,P-0001,1,100,x\n',
    );
    expect(inf.preciosNuevos, 0);
    expect(inf.comprasNuevas, 0);
    expect(inf.rechazos, hasLength(2));
  });

  test(
    'stock: una compra anulada no suma; una compra con fecha dudosa no suma',
    () async {
      final p = await libro.crearProducto('Pan', codigoOrigen: 'P-0001');
      await libro.registrarConteo(p, 10);
      ahora += 10;
      final c = await libro.registrarCompra(500, productoId: p, cantidad: 5);
      ahora += 10;
      await libro.anular(c, 'era de otro producto');
      await imp.importar(
        comprasCsv: 'fecha,revisar_fecha,codigo_origen,cantidad,monto_centavos,fuente\n,1,P-0001,7,700,x\n',
      );
      expect(await libro.stock(p), 10);
    },
  );

  test(
    'stock: dos conteos en el mismo milisegundo, gana el último cargado',
    () async {
      final p = await libro.crearProducto('Pan');
      await libro.registrarConteo(p, 10);
      await libro.registrarConteo(p, 7);
      expect(await libro.stock(p), 7);
    },
  );
}
