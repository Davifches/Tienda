// Etapa 2 (D-27): importador de CSV. Todos los datos son ejemplos inventados.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/importador.dart';
import 'package:tienda/datos/libro.dart';

const _productos = '''codigo_origen,nombre,unidad,estado
P-0001,Arroz 1 kg,kg,activo
P-0002|T-010,Aceite 1 L,unidad,
T-011,"Galletas ""Dulces"", paquete",paquete,pendiente_verificar
''';

const _precios = '''codigo_origen,tipo,centavos,confianza,fuente
P-0001,venta,900,alta,lista_ejemplo.xlsx
P-0001,compra,700,media,lista_ejemplo.xlsx
T-010,venta,1850,baja,lista_ejemplo.xlsx
''';

const _compras =
    '''fecha,revisar_fecha,codigo_origen,cantidad,monto_centavos,fuente
2025-03-10,0,P-0001,10,7000,cuaderno_ejemplo.jpg
,1,P-0001,5,3500,cuaderno_ejemplo.jpg
2025-03-12,0,,,12000,cuaderno_ejemplo.jpg
''';

void main() {
  late BaseDatos db;
  late Libro libro;
  late Importador imp;
  var ahora = 1765000000000;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
    imp = Importador(libro);
  });
  tearDown(() => db.close());

  Future<int> contar(String tabla) async =>
      (await db.customSelect('SELECT count(*) AS n FROM $tabla').getSingle())
          .read<int>('n');

  test(
    'importa productos, precios y compras con usuario importacion',
    () async {
      final r = await imp.importar(
        productosCsv: _productos,
        preciosCsv: _precios,
        comprasCsv: _compras,
      );
      expect(r.productos.entraron, 3);
      expect(r.precios.entraron, 3);
      expect(r.compras.entraron, 3);
      expect(r.errores, isEmpty);
      expect(await contar('productos'), 3);
      expect(await contar('precios'), 3);
      expect(await contar('movimientos'), 3);
      expect(
        (await db
                .customSelect(
                  "SELECT count(*) AS n FROM movimientos WHERE usuario <> 'importacion'",
                )
                .getSingle())
            .read<int>('n'),
        0,
      );
      expect(
        (await db
                .customSelect(
                  "SELECT count(*) AS n FROM precios WHERE usuario <> 'importacion'",
                )
                .getSingle())
            .read<int>('n'),
        0,
      );
      // El nombre con comillas y coma se leyó entero; estado vacío = pendiente de verificar.
      final galletas = await libro.buscarProductos('galletas');
      expect(galletas.single.nombre, 'Galletas "Dulces", paquete');
      final aceite = (await libro.buscarProductos('aceite')).single;
      expect(aceite.estado, 'pendiente_verificar');
      expect(aceite.codigoOrigen, 'P-0002|T-010');
      // El precio de T-010 se asoció al producto fusionado.
      expect(await libro.precioActual(aceite.id, esVenta: true), 1850);
    },
  );

  test('importar dos veces no duplica nada', () async {
    await imp.importar(
      productosCsv: _productos,
      preciosCsv: _precios,
      comprasCsv: _compras,
    );
    final r2 = await imp.importar(
      productosCsv: _productos,
      preciosCsv: _precios,
      comprasCsv: _compras,
    );
    expect(r2.productos.entraron, 0);
    expect(r2.productos.repetidos, 3);
    expect(r2.precios.entraron, 0);
    expect(r2.precios.repetidos, 3);
    expect(r2.compras.entraron, 0);
    expect(r2.compras.repetidos, 3);
    expect(r2.errores, isEmpty);
    expect(await contar('productos'), 3);
    expect(await contar('precios'), 3);
    expect(await contar('movimientos'), 3);
  });

  test('una fila mala no frena el resto y se explica por qué', () async {
    const malos = '''codigo_origen,nombre,unidad,estado
P-0001,Arroz 1 kg,kg,activo
P-0002,,unidad,activo
P-0003,Fideo,unidad,raro
P-0004,Sal 1 kg,kg,activo
''';
    final r = await imp.importar(productosCsv: malos);
    expect(r.productos.entraron, 2);
    expect(r.productos.errores.map((e) => e.fila), [3, 4]);
    expect(r.productos.errores[0].motivo, contains('nombre'));
    expect(r.productos.errores[1].motivo, contains('raro'));
  });

  test('centavos con decimales es error de esa fila, el resto entra', () async {
    const csv = '''codigo_origen,tipo,centavos,confianza,fuente
P-0001,venta,4.35,alta,x
P-0001,venta,4,35,alta,x
P-0001,compra,700,alta,x
''';
    await imp.importar(
      productosCsv: 'codigo_origen,nombre\nP-0001,Arroz 1 kg\n',
    );
    final r = await imp.importar(preciosCsv: csv);
    expect(r.precios.entraron, 1);
    expect(r.precios.errores.length, 2);
    expect(r.precios.errores.first.motivo, contains('decimales'));
    expect(await contar('precios'), 1);
  });

  test(
    'compras: monto con decimales, monto 0 y producto desconocido son errores',
    () async {
      const csv =
          '''fecha,revisar_fecha,codigo_origen,cantidad,monto_centavos,fuente
2025-03-10,0,,,70.50,x
2025-03-10,0,,,0,x
2025-03-10,0,P-9999,2,500,x
2025-02-30,0,,,500,x
2025-03-10,0,,,500,x
''';
      final r = await imp.importar(comprasCsv: csv);
      expect(r.compras.entraron, 1);
      expect(r.compras.errores.map((e) => e.fila), [2, 3, 4, 5]);
      expect(r.compras.errores[0].motivo, contains('decimales'));
      expect(r.compras.errores[2].motivo, contains('P-9999'));
    },
  );

  test('compra con fecha dudosa entra con fecha NULL y no cuenta en la caja', () async {
    await imp.importar(productosCsv: _productos, comprasCsv: _compras);
    final r = await imp.importar(comprasCsv: _compras);
    expect(r.compras.repetidos, 3);
    expect(await libro.porRevisarFecha(), 1);
    final nulas = await db
        .customSelect(
          'SELECT revisar_fecha, usuario FROM movimientos WHERE fecha IS NULL',
        )
        .get();
    expect(nulas.length, 1);
    expect(nulas.single.read<int>('revisar_fecha'), 1);
    expect(nulas.single.read<String>('usuario'), 'importacion');
    // Caja de todo el año 2025: solo las 2 compras con fecha (7000 + 12000), no la dudosa (3500).
    final desde = DateTime.utc(2025).millisecondsSinceEpoch;
    final hasta = DateTime.utc(2026).millisecondsSinceEpoch;
    expect(await libro.cajaEntre(desde, hasta), -(7000 + 12000));
  });

  test('fecha vacía sin marca de revisar tampoco se adivina', () async {
    const csv =
        '''fecha,revisar_fecha,codigo_origen,cantidad,monto_centavos,fuente
,0,,,500,x
''';
    final r = await imp.importar(comprasCsv: csv);
    expect(r.compras.entraron, 1);
    expect(r.comprasConFechaDudosa, 1);
    expect(await libro.porRevisarFecha(), 1);
  });

  test('lo importado no inventa stock: sin conteo sigue NULL', () async {
    await imp.importar(productosCsv: _productos, comprasCsv: _compras);
    final arroz = (await libro.buscarProductos('arroz')).single;
    expect(await libro.stockEstimado(arroz.id), isNull);
  });

  test('faltan columnas obligatorias: se avisa y no se importa', () async {
    final r = await imp.importar(productosCsv: 'nombre\nArroz\n');
    expect(r.productos.entraron, 0);
    expect(r.productos.errores.single.motivo, contains('codigo_origen'));
  });

  test('acepta CRLF y BOM', () async {
    final r = await imp.importar(
      productosCsv:
          '﻿codigo_origen,nombre\r\nP-0001,Arroz 1 kg\r\nP-0002,Sal 1 kg\r\n',
    );
    expect(r.productos.entraron, 2);
  });
}
