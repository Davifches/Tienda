// Tests del libro y del esquema (reglas 1–9, D-03). Destino final: test/dinero/ (protegido).
// Cada test que "intenta" romper una regla tiene que FALLAR en la base, no solo en Dart.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  var ahora = 1765000000000; // fijo: los tests no dependen de la hora real

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<String> productoConPrecio({int venta = 500, int? compra = 350}) async {
    final p = await libro.crearProducto(
      'Gaseosa 500 ml',
      estado: EstadoProducto.activo,
    );
    await libro.nuevoPrecio(p, esVenta: true, centavos: venta);
    if (compra != null) {
      await libro.nuevoPrecio(p, esVenta: false, centavos: compra);
    }
    return p;
  }

  Matcher fallaEnLaBase() => throwsA(isA<SqliteException>());
  // Falla por el trigger, no por otro CHECK: el mensaje tiene que decir "solo-agregar".
  Matcher rompeAppendOnly() => throwsA(
    isA<SqliteException>().having(
      (e) => e.message,
      'mensaje',
      contains('solo-agregar'),
    ),
  );

  group('append-only (regla 1, D-03)', () {
    test('modificar un movimiento falla', () async {
      final p = await productoConPrecio();
      final v = await libro.registrarSalida(p, 1);
      await expectLater(
        db.customUpdate(
          "UPDATE movimientos SET nota = 'cambiada' WHERE id = ?",
          variables: [Variable.withString(v)],
        ),
        rompeAppendOnly(),
      );
    });

    test('borrar un movimiento falla', () async {
      final p = await productoConPrecio();
      final v = await libro.registrarSalida(p, 1);
      await expectLater(
        db.customUpdate(
          'DELETE FROM movimientos WHERE id = ?',
          variables: [Variable.withString(v)],
        ),
        rompeAppendOnly(),
      );
      await expectLater(
        db.customStatement('DELETE FROM movimientos'),
        rompeAppendOnly(),
      );
      final quedan = await db
          .customSelect('SELECT count(*) AS n FROM movimientos')
          .getSingle();
      expect(quedan.read<int>('n'), 1);
    });

    test('INSERT OR REPLACE / REPLACE / UPSERT no pisan un movimiento ni un precio', () async {
      final p = await productoConPrecio(venta: 500);
      final v = await libro.registrarSalida(p, 1);
      for (final verbo in ['INSERT OR REPLACE', 'REPLACE']) {
        await expectLater(
          db.customStatement(
            "$verbo INTO movimientos (id, tipo, fecha, usuario, monto_centavos, creado_en) "
            "VALUES ('$v', 'gasto', 0, 'abuela', 1, 0)",
          ),
          fallaEnLaBase(),
        );
      }
      await expectLater(
        db.customStatement(
          "INSERT INTO movimientos (id, tipo, fecha, usuario, monto_centavos, creado_en) "
          "VALUES ('$v', 'gasto', 0, 'abuela', 1, 0) "
          "ON CONFLICT (id) DO UPDATE SET monto_centavos = 1",
        ),
        fallaEnLaBase(),
      );
      final precioId =
          (await db.customSelect('SELECT id FROM precios LIMIT 1').getSingle())
              .read<String>('id');
      await expectLater(
        db.customStatement(
          "INSERT OR REPLACE INTO precios (id, producto_id, tipo, centavos, vigente_desde, usuario, creado_en) "
          "VALUES ('$precioId', '$p', 'venta', 1, 0, 'abuela', 0)",
        ),
        fallaEnLaBase(),
      );
      final fila = await db
          .customSelect(
            'SELECT monto_centavos FROM movimientos WHERE id = ?',
            variables: [Variable.withString(v)],
          )
          .getSingle();
      expect(fila.read<int>('monto_centavos'), 500);
      expect(await libro.precioActual(p, esVenta: true), 500);
    });

    test('REPLACE no puede borrar una anulación por el índice único y revivir el movimiento', () async {
      final p = await productoConPrecio(venta: 500);
      final c = await libro.crearCuenta('Cliente 1');
      final f = await libro.registrarSalida(
        p,
        1,
        tipo: TipoSalida.fiado,
        cuentaId: c,
      );
      await libro.anular(f, 'error');
      await expectLater(
        db.customStatement(
          "INSERT OR REPLACE INTO movimientos (id, tipo, fecha, usuario, monto_centavos, anula_id, motivo, creado_en) "
          "VALUES ('00000000-0000-4000-8000-0000000000aa', 'anulacion', 0, 'abuela', 500, '$f', 'otra', 0)",
        ),
        rompeAppendOnly(),
      );
      expect(await libro.saldoCuenta(c), 0);
    });

    test(
      'REPLACE no puede borrar la cuenta propia por el índice único',
      () async {
        await libro.crearCuenta('Abuela', propia: true);
        await expectLater(
          db.customStatement(
            "INSERT OR REPLACE INTO cuentas (id, nombre, tipo, creado_en) "
            "VALUES ('00000000-0000-4000-8000-0000000000bb', 'Otra', 'propia', 0)",
          ),
          fallaEnLaBase(),
        );
        final n = await db
            .customSelect('SELECT count(*) AS n FROM cuentas')
            .getSingle();
        expect(n.read<int>('n'), 1);
      },
    );

    test('el tipo de una cuenta no se cambia', () async {
      final c = await libro.crearCuenta('Cliente 1');
      await expectLater(
        db.customUpdate(
          "UPDATE cuentas SET tipo = 'propia' WHERE id = ?",
          variables: [Variable.withString(c)],
        ),
        fallaEnLaBase(),
      );
    });

    test('modificar o borrar un precio falla (regla 2)', () async {
      await productoConPrecio();
      await expectLater(
        db.customStatement("UPDATE precios SET fuente = 'otra'"),
        rompeAppendOnly(),
      );
      await expectLater(
        db.customStatement('DELETE FROM precios'),
        rompeAppendOnly(),
      );
    });

    test('borrar un producto o una cuenta falla', () async {
      await productoConPrecio();
      await libro.crearCuenta('Cliente 1');
      await expectLater(
        db.customStatement('DELETE FROM productos'),
        fallaEnLaBase(),
      );
      await expectLater(
        db.customStatement('DELETE FROM cuentas'),
        fallaEnLaBase(),
      );
    });
  });

  group('precios (reglas 2 y 3)', () {
    test('un precio nuevo es una fila nueva y gana el más reciente', () async {
      final p = await productoConPrecio(venta: 500);
      ahora += 1000;
      await libro.nuevoPrecio(p, esVenta: true, centavos: 550);
      expect(await libro.precioActual(p, esVenta: true), 550);
      final filas = await db
          .customSelect(
            "SELECT count(*) AS n FROM precios WHERE tipo = 'venta'",
          )
          .getSingle();
      expect(filas.read<int>('n'), 2);
    });

    test('nadie que no sea la abuela o una importación puede poner precio', () async {
      final p = await libro.crearProducto('Pan');
      await expectLater(
        db.customStatement(
          "INSERT INTO precios (id, producto_id, tipo, centavos, vigente_desde, usuario, creado_en) "
          "VALUES ('00000000-0000-4000-8000-000000000001', '$p', 'venta', 100, 0, 'sistema', 0)",
        ),
        fallaEnLaBase(),
      );
    });

    test('vender sin precio de venta avisa y no anota nada', () async {
      final p = await libro.crearProducto('Sin precio');
      await expectLater(libro.registrarSalida(p, 1), throwsA(isA<ReglaRota>()));
      final n = await db
          .customSelect('SELECT count(*) AS n FROM movimientos')
          .getSingle();
      expect(n.read<int>('n'), 0);
    });
  });

  group('dinero en la base (regla 5)', () {
    test('un REAL en una columna de dinero falla (tablas STRICT)', () async {
      final p = await productoConPrecio();
      await expectLater(
        db.customStatement(
          "INSERT INTO precios (id, producto_id, tipo, centavos, vigente_desde, usuario, creado_en) "
          "VALUES ('00000000-0000-4000-8000-000000000002', '$p', 'venta', 4.35, 0, 'abuela', 0)",
        ),
        fallaEnLaBase(),
      );
    });

    test('monto distinto de cantidad × precio falla', () async {
      final p = await productoConPrecio();
      await expectLater(
        db.customStatement(
          "INSERT INTO movimientos (id, tipo, fecha, usuario, producto_id, cantidad, "
          "precio_unitario_centavos, monto_centavos, creado_en) VALUES "
          "('00000000-0000-4000-8000-000000000003', 'venta', 0, 'abuela', '$p', 2, 500, 999, 0)",
        ),
        fallaEnLaBase(),
      );
    });

    test('la venta guarda precio, costo y monto en centavos enteros', () async {
      final p = await productoConPrecio(venta: 435, compra: 300);
      final v = await libro.registrarSalida(p, 3);
      final fila = await db
          .customSelect(
            'SELECT monto_centavos, precio_unitario_centavos, costo_unitario_centavos, '
            'typeof(monto_centavos) AS t FROM movimientos WHERE id = ?',
            variables: [Variable.withString(v)],
          )
          .getSingle();
      expect(fila.read<int>('monto_centavos'), 1305);
      expect(fila.read<int>('precio_unitario_centavos'), 435);
      expect(fila.read<int>('costo_unitario_centavos'), 300);
      expect(fila.read<String>('t'), 'integer');
    });

    test('si no se sabe el costo queda NULL, no 0 (regla 4 y 10)', () async {
      final p = await productoConPrecio(compra: null);
      final v = await libro.registrarSalida(p, 1);
      final fila = await db
          .customSelect(
            'SELECT costo_unitario_centavos FROM movimientos WHERE id = ?',
            variables: [Variable.withString(v)],
          )
          .getSingle();
      expect(fila.read<int?>('costo_unitario_centavos'), isNull);
    });
  });

  group('UUID (regla 9)', () {
    test('cada movimiento tiene un UUID distinto de 36 caracteres', () async {
      final p = await productoConPrecio();
      final ids = <String>{};
      for (var i = 0; i < 20; i++) {
        ids.add(await libro.registrarSalida(p, 1));
      }
      expect(ids.length, 20);
      expect(ids.every((id) => id.length == 36), isTrue);
    });

    test('un id que no tiene forma de UUID falla', () async {
      for (final malo in [
        'x' * 36,
        '00000000000000000000000000000000000-',
        'ABCDEF00-0000-4000-8000-000000000000',
      ]) {
        await expectLater(
          db.customStatement(
            "INSERT INTO productos (id, nombre, creado_en) VALUES ('$malo', 'X', 0)",
          ),
          fallaEnLaBase(),
          reason: malo,
        );
      }
    });

    test('repetir un UUID (doble envío) falla, no duplica', () async {
      final p = await productoConPrecio();
      final v = await libro.registrarSalida(p, 1);
      await expectLater(
        db.customStatement(
          "INSERT INTO movimientos (id, tipo, fecha, usuario, producto_id, cantidad, "
          "precio_unitario_centavos, monto_centavos, creado_en) VALUES "
          "('$v', 'venta', 0, 'abuela', '$p', 1, 500, 500, 0)",
        ),
        fallaEnLaBase(),
      );
    });
  });

  group('fiado, consumo propio y anulación (F08, F10, F18)', () {
    test('saldo calculado: fiado + consumo menos cobros', () async {
      final p = await productoConPrecio(venta: 500);
      final c = await libro.crearCuenta('Cliente 1');
      await libro.registrarSalida(p, 2, tipo: TipoSalida.fiado, cuentaId: c);
      await libro.registrarSalida(p, 1, tipo: TipoSalida.fiado, cuentaId: c);
      await libro.registrarCobro(c, 700);
      expect(await libro.saldoCuenta(c), 800); // 1000 + 500 - 700
    });

    test('un cobro anulado vuelve a sumar a la deuda; pagar de más deja saldo a favor', () async {
      final p = await productoConPrecio(venta: 500);
      final c = await libro.crearCuenta('Cliente 1');
      await libro.registrarSalida(
        p,
        2,
        tipo: TipoSalida.fiado,
        cuentaId: c,
      ); // 1000
      final cobro = await libro.registrarCobro(c, 400);
      expect(await libro.saldoCuenta(c), 600);
      await libro.anular(cobro, 'el billete era falso');
      expect(await libro.saldoCuenta(c), 1000);
      await libro.registrarCobro(c, 1200);
      expect(await libro.saldoCuenta(c), -200);
    });

    test('cobro, compra o gasto de 0 no se anotan', () async {
      final c = await libro.crearCuenta('Cliente 1');
      await expectLater(libro.registrarCobro(c, 0), fallaEnLaBase());
      await expectLater(libro.registrarCompra(0), fallaEnLaBase());
      await expectLater(libro.registrarGasto(0), fallaEnLaBase());
    });

    test(
      'consumo propio de la abuela va a su cuenta y se calcula igual',
      () async {
        final p = await productoConPrecio(venta: 700);
        final propia = await libro.crearCuenta('Abuela', propia: true);
        await libro.registrarSalida(
          p,
          1,
          tipo: TipoSalida.consumoPropio,
          cuentaId: propia,
        );
        expect(await libro.saldoCuenta(propia), 700);
      },
    );

    test('solo puede haber una cuenta propia', () async {
      await libro.crearCuenta('Abuela', propia: true);
      await expectLater(
        libro.crearCuenta('Otra', propia: true),
        fallaEnLaBase(),
      );
    });

    test('fiado sin cuenta avisa', () async {
      final p = await productoConPrecio();
      await expectLater(
        libro.registrarSalida(p, 1, tipo: TipoSalida.fiado),
        throwsA(isA<ReglaRota>()),
      );
    });

    test(
      'anular deja el original, agrega la anulación y el saldo vuelve',
      () async {
        final p = await productoConPrecio(venta: 500);
        final c = await libro.crearCuenta('Cliente 1');
        final f = await libro.registrarSalida(
          p,
          2,
          tipo: TipoSalida.fiado,
          cuentaId: c,
        );
        expect(await libro.saldoCuenta(c), 1000);
        await libro.anular(f, 'se anotó dos veces');
        expect(await libro.saldoCuenta(c), 0);
        final filas = await db
            .customSelect(
              "SELECT tipo, anula_id, motivo, usuario, fecha FROM movimientos ORDER BY creado_en, tipo",
            )
            .get();
        expect(filas.length, 2);
        final anul = filas.firstWhere(
          (r) => r.read<String>('tipo') == 'anulacion',
        );
        expect(anul.read<String>('anula_id'), f);
        expect(anul.read<String>('motivo'), 'se anotó dos veces');
        expect(anul.read<String>('usuario'), 'abuela');
        expect(anul.read<int?>('fecha'), isNotNull);
      },
    );

    test('anular sin motivo, dos veces, o una anulación, falla', () async {
      final p = await productoConPrecio();
      final v = await libro.registrarSalida(p, 1);
      await expectLater(libro.anular(v, '  '), throwsA(isA<ReglaRota>()));
      final a = await libro.anular(v, 'error');
      await expectLater(libro.anular(v, 'otra vez'), fallaEnLaBase());
      await expectLater(
        libro.anular(a, 'anular la anulación'),
        fallaEnLaBase(),
      );
      await expectLater(
        libro.anular('00000000-0000-4000-8000-00000000dead', 'x'),
        throwsA(isA<ReglaRota>()),
      );
    });

    test('anulación con monto distinto del original falla en la base', () async {
      final p = await productoConPrecio(venta: 500);
      final v = await libro.registrarSalida(p, 1);
      await expectLater(
        db.customStatement(
          "INSERT INTO movimientos (id, tipo, fecha, usuario, monto_centavos, anula_id, motivo, creado_en) "
          "VALUES ('00000000-0000-4000-8000-000000000004', 'anulacion', 0, 'abuela', 1, '$v', 'x', 0)",
        ),
        fallaEnLaBase(),
      );
    });
  });

  group('caja y fechas (reglas 6 y 8)', () {
    test(
      'caja del día = ventas + cobros − compras − gastos, sin anulados',
      () async {
        final p = await productoConPrecio(venta: 500);
        final c = await libro.crearCuenta('Cliente 1');
        final desde = ahora;
        await libro.registrarSalida(p, 4); // +2000
        await libro.registrarSalida(
          p,
          1,
          tipo: TipoSalida.fiado,
          cuentaId: c,
        ); // no es caja
        await libro.registrarCobro(c, 300); // +300
        await libro.registrarCompra(1200, nota: 'proveedor'); // −1200
        final g = await libro.registrarGasto(
          100,
          nota: 'bolsas',
        ); // −100 (se anula)
        await libro.anular(g, 'no era de la tienda');
        expect(await libro.cajaEntre(desde, ahora + 1), 1100);
      },
    );

    test('la caja respeta el rango: desde incluido, hasta excluido', () async {
      ahora = 0; // el precio tiene que existir antes que las ventas
      final p = await productoConPrecio(venta: 100);
      ahora = 1000000;
      await libro.registrarSalida(p, 1); // en el borde "desde": entra
      ahora = 1500000;
      await libro.registrarSalida(p, 2); // adentro: entra
      ahora = 2000000;
      await libro.registrarSalida(p, 4); // en el borde "hasta": no entra
      ahora = 999999;
      await libro.registrarSalida(p, 8); // antes: no entra
      expect(await libro.cajaEntre(1000000, 2000000), 300);
    });

    test('fecha NULL solo para importados marcados para revisión', () async {
      await expectLater(
        db.customStatement(
          "INSERT INTO movimientos (id, tipo, fecha, usuario, monto_centavos, creado_en) "
          "VALUES ('00000000-0000-4000-8000-000000000005', 'gasto', NULL, 'abuela', 100, 0)",
        ),
        fallaEnLaBase(),
      );
      await db.customStatement(
        "INSERT INTO movimientos (id, tipo, fecha, revisar_fecha, usuario, monto_centavos, creado_en) "
        "VALUES ('00000000-0000-4000-8000-000000000006', 'compra', NULL, 1, 'importacion', 100, 0)",
      );
      expect(await libro.porRevisarFecha(), 1);
      expect(
        await libro.cajaEntre(-1 << 40, 1 << 50),
        0,
      ); // no entra a la caja sin revisar
    });

    test('estado de producto fuera de los 4 permitidos falla (regla 7)', () async {
      await expectLater(
        db.customStatement(
          "INSERT INTO productos (id, nombre, estado, creado_en) "
          "VALUES ('00000000-0000-4000-8000-000000000007', 'X', 'agotado', 0)",
        ),
        fallaEnLaBase(),
      );
    });
  });
}
