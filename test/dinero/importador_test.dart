// Etapa 2: importador de datos limpios (F03; reglas 4, 5, 8, 10). Datos INVENTADOS en test/datos_ejemplo/.
// Protegido por el hook: no se edita para que pase.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/importador.dart';
import 'package:tienda/datos/libro.dart';

String _leer(String nombre) =>
    File('test/datos_ejemplo/$nombre').readAsStringSync();

void main() {
  late BaseDatos db;
  late Importador imp;
  late Libro libro;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    imp = Importador(db, reloj: () => 5000);
    libro = Libro(db, reloj: () => 6000);
  });
  tearDown(() => db.close());

  Future<InformeImportacion> importarTodo() => imp.importar(
    productosCsv: _leer('productos.csv'),
    preciosCsv: _leer('precios_iniciales.csv'),
    comprasCsv: _leer('compras.csv'),
  );

  test('importa lo bueno y manda lo dudoso a revisión, con motivo', () async {
    final inf = await importarTodo();
    expect(inf.productosNuevos, 4);
    expect(inf.preciosNuevos, 4);
    expect(inf.comprasNuevas, 3);
    final motivos = inf.rechazos.map((r) => '${r.archivo}:${r.fila}').toList();
    expect(motivos, [
      'productos.csv:6', // código malo
      'productos.csv:7', // nombre vacío
      'productos.csv:8', // estado malo
      'productos.csv:9', // columnas de más
      'precios_iniciales.csv:6', // 4.35 no es entero
      'precios_iniciales.csv:7', // producto inexistente
      'precios_iniciales.csv:8', // tipo malo
      'precios_iniciales.csv:9', // confianza mala
      'compras.csv:5', // 2026-02-30
      'compras.csv:6', // monto 0
      'compras.csv:7', // monto 12.5
      'compras.csv:8', // producto inexistente
    ]);
    expect(inf.rechazos.every((r) => r.motivo.isNotEmpty), isTrue);
  });

  test('importar dos veces no duplica nada', () async {
    await importarTodo();
    final inf = await importarTodo();
    expect(inf.productosNuevos, 0);
    expect(inf.productosYaEstaban, 4);
    expect(inf.preciosNuevos, 0);
    expect(inf.preciosYaEstaban, 4);
    expect(inf.comprasNuevas, 0);
    expect(inf.comprasYaEstaban, 3);
    for (final t in ['productos', 'precios', 'movimientos']) {
      final n = await db
          .customSelect('SELECT count(*) AS n FROM $t')
          .getSingle();
      expect(
        n.read<int>('n'),
        {'productos': 4, 'precios': 4, 'movimientos': 3}[t],
        reason: t,
      );
    }
  });

  test('estado vacío entra como pendiente de verificar; comas entre comillas se respetan', () async {
    await importarTodo();
    final arroz = (await libro.buscarProductos('arroz')).single;
    expect(arroz.nombre, 'Arroz, bolsa 1 kg');
    expect(arroz.estado, EstadoProducto.pendienteVerificar);
    expect(arroz.codigoOrigen, 'P-0002');
    expect(arroz.precioVenta, 1200);
  });

  test('los precios entran como "importacion" con confianza y fuente, en centavos enteros', () async {
    await importarTodo();
    final r = await db
        .customSelect(
          "SELECT usuario, confianza, fuente, typeof(centavos) AS t FROM precios "
          "WHERE centavos = 350",
        )
        .getSingle();
    expect(r.read<String>('usuario'), 'importacion');
    expect(r.read<String>('confianza'), 'media');
    expect(r.read<String>('fuente'), 'ejemplo');
    expect(r.read<String>('t'), 'integer');
  });

  test(
    'stock queda desconocido (NULL) después de importar (regla 4)',
    () async {
      await importarTodo();
      for (final p in await libro.buscarProductos(
        '',
        estados: EstadoProducto.values.toSet(),
      )) {
        expect(await libro.stock(p.id), isNull, reason: p.nombre);
      }
    },
  );

  test(
    'fechas dudosas quedan NULL y marcadas para revisar (regla 8)',
    () async {
      await importarTodo();
      final filas = await db
          .customSelect(
            "SELECT fecha, revisar_fecha FROM movimientos WHERE tipo = 'compra' ORDER BY monto_centavos",
          )
          .get();
      // 2000 (marcada dudosa), 5000 (sin fecha), 8400 (fecha buena)
      expect(filas[0].read<int?>('fecha'), isNull);
      expect(filas[0].read<int>('revisar_fecha'), 1);
      expect(filas[1].read<int?>('fecha'), isNull);
      expect(filas[1].read<int>('revisar_fecha'), 1);
      expect(
        filas[2].read<int?>('fecha'),
        DateTime.utc(2026, 11, 3, 16).millisecondsSinceEpoch,
      );
      expect(filas[2].read<int>('revisar_fecha'), 0);
      expect(await libro.porRevisarFecha(), 2);
    },
  );

  test(
    'un archivo sin las columnas esperadas no importa nada y lo dice',
    () async {
      final inf = await imp.importar(
        productosCsv: 'codigo,nombre\nP-0001,Pan\n',
      );
      expect(inf.productosNuevos, 0);
      expect(inf.rechazos.single.motivo, contains('faltan columnas'));
    },
  );

  test('CSV con BOM, CRLF y comillas escapadas', () {
    final f = leerCsv('﻿a,b\r\n"x ""y""",z\r\n');
    expect(f, [
      ['a', 'b'],
      ['x "y"', 'z'],
    ]);
  });
}
