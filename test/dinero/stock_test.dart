// Etapa 2 (D-26): conteos solo-agregar y stock estimado. Stock desconocido = NULL (regla 4).
import 'package:drift/drift.dart' hide isNull, isNotNull;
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
    final p = await libro.crearProducto(
      'Arroz 1 kg',
      estado: EstadoProducto.activo,
    );
    await libro.nuevoPrecio(p, esVenta: true, centavos: 900);
    return p;
  }

  Matcher rompeAppendOnly() => throwsA(
    isA<SqliteException>().having(
      (e) => e.message,
      'mensaje',
      contains('solo-agregar'),
    ),
  );

  group('conteos son solo-agregar', () {
    test('UPDATE falla', () async {
      final p = await producto();
      final c = await libro.registrarConteo(p, 10);
      expect(
        db.customStatement('UPDATE conteos SET cantidad = 99 WHERE id = ?', [
          c,
        ]),
        rompeAppendOnly(),
      );
    });

    test('DELETE falla', () async {
      final p = await producto();
      final c = await libro.registrarConteo(p, 10);
      expect(
        db.customStatement('DELETE FROM conteos WHERE id = ?', [c]),
        rompeAppendOnly(),
      );
    });

    test('INSERT OR REPLACE falla y el conteo original sigue', () async {
      final p = await producto();
      final c = await libro.registrarConteo(p, 10);
      expect(
        db.customStatement(
          'INSERT OR REPLACE INTO conteos (id, producto_id, cantidad, fecha, usuario, creado_en) '
          "VALUES (?, ?, 77, 1, 'abuela', 1)",
          [c, p],
        ),
        rompeAppendOnly(),
      );
      expect(await libro.stockEstimado(p), 10);
    });

    test('cantidad negativa se rechaza (en Dart y en la base)', () async {
      final p = await producto();
      expect(libro.registrarConteo(p, -1), throwsA(isA<ReglaRota>()));
      expect(
        db.customStatement(
          'INSERT INTO conteos (id, producto_id, cantidad, fecha, usuario, creado_en) '
          "VALUES ('11111111-1111-4111-8111-111111111111', ?, -1, 1, 'abuela', 1)",
          [p],
        ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('un conteo contado en 0 es 0, no desconocido', () async {
      final p = await producto();
      await libro.registrarConteo(p, 0);
      expect(await libro.stockEstimado(p), 0);
    });
  });

  group('stock estimado', () {
    test('sin conteo es NULL aunque haya compras y ventas', () async {
      final p = await producto();
      ahora += 1000;
      await libro.registrarCompra(5000, productoId: p, cantidad: 6);
      ahora += 1000;
      await libro.registrarSalida(p, 2);
      expect(await libro.stockEstimado(p), isNull);
    });

    test('producto sin ningún movimiento: NULL, no 0', () async {
      expect(await libro.stockEstimado(await producto()), isNull);
    });

    test(
      'conteo + compras - ventas, fiados y consumo propio posteriores',
      () async {
        final p = await producto();
        final cliente = await libro.crearCuenta('Cliente de ejemplo');
        final propia = await libro.crearCuenta('Consumo propio', propia: true);
        ahora += 1000;
        await libro.registrarSalida(p, 4); // antes del conteo: no cuenta
        ahora += 1000;
        await libro.registrarConteo(p, 10);
        ahora += 1000;
        await libro.registrarCompra(5000, productoId: p, cantidad: 5);
        ahora += 1000;
        await libro.registrarSalida(p, 2);
        ahora += 1000;
        await libro.registrarSalida(
          p,
          1,
          tipo: TipoSalida.fiado,
          cuentaId: cliente,
        );
        ahora += 1000;
        await libro.registrarSalida(
          p,
          1,
          tipo: TipoSalida.consumoPropio,
          cuentaId: propia,
        );
        expect(await libro.stockEstimado(p), 10 + 5 - 2 - 1 - 1);
      },
    );

    test(
      'una venta anulada vuelve a sumar; una compra anulada deja de sumar',
      () async {
        final p = await producto();
        await libro.registrarConteo(p, 10);
        ahora += 1000;
        final venta = await libro.registrarSalida(p, 3);
        ahora += 1000;
        final compra = await libro.registrarCompra(
          4000,
          productoId: p,
          cantidad: 8,
        );
        expect(await libro.stockEstimado(p), 15);
        ahora += 1000;
        await libro.anular(venta, 'me equivoqué');
        expect(await libro.stockEstimado(p), 18);
        await libro.anular(compra, 'no llegó');
        expect(await libro.stockEstimado(p), 10);
      },
    );

    test('usa el último conteo: lo anterior ya no cuenta', () async {
      final p = await producto();
      await libro.registrarConteo(p, 10);
      ahora += 1000;
      await libro.registrarSalida(p, 4);
      ahora += 1000;
      await libro.registrarConteo(p, 5);
      ahora += 1000;
      await libro.registrarSalida(p, 1);
      expect(await libro.stockEstimado(p), 4);
    });

    test('dos conteos con la misma fecha: gana el cargado último', () async {
      final p = await producto();
      await libro.registrarConteo(p, 10);
      await libro.registrarConteo(p, 7);
      expect(await libro.stockEstimado(p), 7);
    });

    test('no mezcla productos', () async {
      final a = await producto();
      final b = await producto();
      await libro.registrarConteo(a, 10);
      ahora += 1000;
      await libro.registrarSalida(b, 3);
      expect(await libro.stockEstimado(a), 10);
      expect(await libro.stockEstimado(b), isNull);
    });
  });

  group('editar productos (D-22)', () {
    test('cambiarEstado y editarProducto solo tocan lo permitido', () async {
      final p = await producto();
      await libro.cambiarEstado(p, EstadoProducto.inactivo);
      await libro.editarProducto(
        p,
        nombre: '  Arroz 5 kg ',
        fotoRuta: 'fotos/arroz.jpg',
        favorito: true,
      );
      final r = await db
          .customSelect(
            'SELECT * FROM productos WHERE id = ?',
            variables: [Variable.withString(p)],
          )
          .getSingle();
      expect(r.read<String>('estado'), 'inactivo');
      expect(r.read<String>('nombre'), 'Arroz 5 kg');
      expect(r.read<String>('foto_ruta'), 'fotos/arroz.jpg');
      expect(r.read<int>('favorito'), 1);
      expect(r.read<String>('unidad'), 'unidad');
      await libro.editarProducto(p, quitarFoto: true);
      final r2 = await db
          .customSelect(
            'SELECT foto_ruta FROM productos WHERE id = ?',
            variables: [Variable.withString(p)],
          )
          .getSingle();
      expect(r2.read<String?>('foto_ruta'), isNull);
    });

    test('nombre vacío y producto inexistente se rechazan', () async {
      final p = await producto();
      expect(libro.editarProducto(p, nombre: '  '), throwsA(isA<ReglaRota>()));
      expect(
        libro.cambiarEstado(
          '22222222-2222-4222-8222-222222222222',
          EstadoProducto.activo,
        ),
        throwsA(isA<ReglaRota>()),
      );
    });

    test('los productos siguen sin poder borrarse', () async {
      final p = await producto();
      expect(
        db.customStatement('DELETE FROM productos WHERE id = ?', [p]),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('buscar productos', () {
    test(
      'ignora acentos y mayúsculas; favoritos primero, luego nombre',
      () async {
        final a = await libro.crearProducto('Azúcar 1 kg');
        final b = await libro.crearProducto('AZUCARERA de mesa');
        final c = await libro.crearProducto('Arroz 1 kg');
        await libro.editarProducto(b, favorito: true);
        final r = await libro.buscarProductos('azucar');
        expect(r.map((p) => p.id), [b, a]);
        final r2 = await libro.buscarProductos('AZÚCAR');
        expect(r2.map((p) => p.id), [b, a]);
        final todos = await libro.buscarProductos('');
        expect(todos.map((p) => p.id), [b, c, a]);
      },
    );

    test('excluye descontinuados salvo que se pidan', () async {
      final a = await libro.crearProducto('Fideo corto');
      final b = await libro.crearProducto('Fideo largo');
      await libro.cambiarEstado(b, EstadoProducto.descontinuado);
      expect((await libro.buscarProductos('fideo')).map((p) => p.id), [a]);
      expect(
        (await libro.buscarProductos(
          'fideo',
          incluirDescontinuados: true,
        )).map((p) => p.id),
        [a, b],
      );
    });

    test('ñ y acentos en el nombre se encuentran sin escribirlos', () async {
      final a = await libro.crearProducto('Piña en lata');
      expect((await libro.buscarProductos('pina')).map((p) => p.id), [a]);
    });
  });
}
