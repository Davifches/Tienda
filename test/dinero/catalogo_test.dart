// Etapa 2: catálogo, estados, precios con historial, conteos y stock (F02, F04, F05, F06; reglas 2, 4, 7).
// Protegido por el hook: no se edita para que pase.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = 1000;

  setUp(() {
    ahora = 1000;
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Matcher rompeAppendOnly() => throwsA(
    isA<SqliteException>().having(
      (e) => e.message,
      'mensaje',
      contains('solo-agregar'),
    ),
  );

  group('F05 · agregar producto', () {
    test(
      'nace "pendiente de verificar", sin precio y sin stock conocido',
      () async {
        final p = await libro.crearProducto('  Fideo 400 g ');
        final lista = await libro.buscarProductos('fideo');
        expect(lista.single.nombre, 'Fideo 400 g');
        expect(lista.single.estado, EstadoProducto.pendienteVerificar);
        expect(lista.single.precioVenta, isNull);
        expect(await libro.stock(p), isNull);
      },
    );

    test('nombre vacío no se acepta', () async {
      await expectLater(
        libro.crearProducto('   '),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('F02 · búsqueda rápida', () {
    test(
      'sin importar mayúsculas, favoritos primero, sin descontinuados',
      () async {
        final a = await libro.crearProducto(
          'Gaseosa naranja',
          estado: EstadoProducto.activo,
        );
        final b = await libro.crearProducto(
          'gaseosa limón',
          estado: EstadoProducto.activo,
        );
        final c = await libro.crearProducto(
          'Gaseosa vieja',
          estado: EstadoProducto.descontinuado,
        );
        await libro.marcarFavorito(b, true);
        final lista = await libro.buscarProductos('GASEOSA');
        expect(lista.map((p) => p.id).toList(), [b, a]);
        expect(lista.first.favorito, isTrue);
        final todos = await libro.buscarProductos(
          'gaseosa',
          estados: EstadoProducto.values.toSet(),
        );
        expect(todos.map((p) => p.id), contains(c));
      },
    );

    test('texto vacío lista todo; % y _ no rompen la búsqueda', () async {
      await libro.crearProducto('Pan');
      await libro.crearProducto('Leche');
      expect((await libro.buscarProductos('')).length, 2);
      expect(await libro.buscarProductos('%'), hasLength(2));
      expect(await libro.buscarProductos('_x_'), isEmpty);
    });

    test('muestra el precio de venta vigente', () async {
      final p = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
      await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
      ahora += 10;
      await libro.nuevoPrecio(p, esVenta: true, centavos: 60);
      expect((await libro.buscarProductos('pan')).single.precioVenta, 60);
    });
  });

  group('F06 · estados (regla 7)', () {
    test('cambiar entre los 4 estados', () async {
      final p = await libro.crearProducto('Pan');
      for (final e in EstadoProducto.values) {
        await libro.cambiarEstado(p, e);
        final todos = await libro.buscarProductos(
          'pan',
          estados: EstadoProducto.values.toSet(),
        );
        expect(todos.single.estado, e);
      }
    });

    test('cambiar algo de un producto que no existe avisa', () async {
      await expectLater(
        libro.cambiarEstado(
          '00000000-0000-4000-8000-000000000000',
          EstadoProducto.activo,
        ),
        throwsA(isA<ReglaRota>()),
      );
      final p = await libro.crearProducto('Pan');
      await expectLater(libro.renombrar(p, ' '), throwsA(isA<ReglaRota>()));
    });

    test('renombrar y poner foto no tocan el historial de precios', () async {
      final p = await libro.crearProducto('Pan');
      await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
      await libro.renombrar(p, 'Pan de batalla');
      await libro.ponerFoto(p, 'fotos/pan.jpg');
      final x = (await libro.buscarProductos('batalla')).single;
      expect(x.fotoRuta, 'fotos/pan.jpg');
      expect(await libro.historialPrecios(p, esVenta: true), [50]);
    });
  });

  group('F04 · cambiar precio guardando historial (reglas 2 y 3)', () {
    test(
      'cada precio nuevo es una fila más; el historial queda completo',
      () async {
        final p = await libro.crearProducto('Pan');
        await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
        ahora += 10;
        await libro.nuevoPrecio(p, esVenta: true, centavos: 60);
        ahora += 10;
        await libro.nuevoPrecio(p, esVenta: true, centavos: 70);
        await libro.nuevoPrecio(p, esVenta: false, centavos: 40);
        expect(await libro.historialPrecios(p, esVenta: true), [70, 60, 50]);
        expect(await libro.historialPrecios(p, esVenta: false), [40]);
        expect(await libro.precioActual(p, esVenta: true), 70);
      },
    );

    test(
      'vender no cambia el precio de venta (la app nunca lo cambia sola)',
      () async {
        final p = await libro.crearProducto('Pan');
        await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
        await libro.registrarSalida(p, 5);
        expect(await libro.historialPrecios(p, esVenta: true), [50]);
      },
    );
  });

  group('conteos y stock (regla 4)', () {
    test('sin conteo el stock es NULL aunque haya ventas y compras', () async {
      final p = await libro.crearProducto('Pan');
      await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
      await libro.registrarSalida(p, 3);
      await libro.registrarCompra(1000, productoId: p, cantidad: 20);
      expect(await libro.stock(p), isNull);
    });

    test(
      'stock = conteo + compras − salidas posteriores, sin anulados',
      () async {
        final p = await libro.crearProducto('Pan');
        final c = await libro.crearCuenta('Cliente 1');
        final propia = await libro.crearCuenta('Abuela', propia: true);
        await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
        await libro.registrarSalida(p, 4); // antes del conteo: no cuenta
        ahora += 10;
        await libro.registrarConteo(p, 10);
        expect(await libro.stock(p), 10);
        ahora += 10;
        await libro.registrarSalida(p, 2); // 8
        ahora += 10;
        await libro.registrarSalida(
          p,
          1,
          tipo: TipoSalida.fiado,
          cuentaId: c,
        ); // 7
        ahora += 10;
        await libro.registrarSalida(
          p,
          1,
          tipo: TipoSalida.consumoPropio,
          cuentaId: propia,
        ); // 6
        ahora += 10;
        await libro.registrarCompra(1000, productoId: p, cantidad: 20); // 26
        ahora += 10;
        await libro.registrarCompra(
          500,
          productoId: p,
        ); // sin cantidad: no cambia el stock
        ahora += 10;
        final v = await libro.registrarSalida(p, 5); // 21
        ahora += 10;
        await libro.anular(v, 'se anotó mal'); // vuelve a 26
        expect(await libro.stock(p), 26);
      },
    );

    test('un conteo nuevo manda sobre el anterior', () async {
      final p = await libro.crearProducto('Pan');
      await libro.nuevoPrecio(p, esVenta: true, centavos: 50);
      await libro.registrarConteo(p, 10);
      ahora += 10;
      await libro.registrarSalida(p, 3);
      ahora += 10;
      await libro.registrarConteo(p, 5); // contó y había menos
      expect(await libro.stock(p), 5);
    });

    test('contar 0 es un dato (hay 0), distinto de no saber (NULL)', () async {
      final p = await libro.crearProducto('Pan');
      await libro.registrarConteo(p, 0);
      expect(await libro.stock(p), 0);
      final q = await libro.crearProducto('Leche');
      expect(await libro.stock(q), isNull);
    });

    test('conteo negativo avisa', () async {
      final p = await libro.crearProducto('Pan');
      await expectLater(
        libro.registrarConteo(p, -1),
        throwsA(isA<ReglaRota>()),
      );
    });

    test(
      'los conteos no se modifican, no se borran ni se reemplazan',
      () async {
        final p = await libro.crearProducto('Pan');
        final k = await libro.registrarConteo(p, 10);
        await expectLater(
          db.customStatement("UPDATE conteos SET nota = 'x'"),
          rompeAppendOnly(),
        );
        await expectLater(
          db.customStatement('DELETE FROM conteos'),
          rompeAppendOnly(),
        );
        await expectLater(
          db.customStatement(
            "INSERT OR REPLACE INTO conteos (id, producto_id, cantidad, fecha, usuario, creado_en) "
            "VALUES ('$k', '$p', 99, 0, 'abuela', 0)",
          ),
          rompeAppendOnly(),
        );
        expect(await libro.stock(p), 10);
      },
    );

    test('un REAL en cantidad de conteo falla (STRICT)', () async {
      final p = await libro.crearProducto('Pan');
      await expectLater(
        db.customStatement(
          "INSERT INTO conteos (id, producto_id, cantidad, fecha, usuario, creado_en) "
          "VALUES ('00000000-0000-4000-8000-000000000009', '$p', 1.5, 0, 'abuela', 0)",
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  test('productos: código de origen no se repite', () async {
    await libro.crearProducto('Pan', codigoOrigen: 'P-0001');
    await expectLater(
      libro.crearProducto('Otro pan', codigoOrigen: 'P-0001'),
      throwsA(isA<SqliteException>()),
    );
    final n = await db
        .customSelect('SELECT count(*) AS n FROM productos')
        .getSingle();
    expect(n.read<int>('n'), 1);
  });
}
