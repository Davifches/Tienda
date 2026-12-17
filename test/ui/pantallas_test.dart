// Pantallas de la etapa 3 con una base en memoria: lo que se toca queda anotado en el libro.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/caja_hoy.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';
import 'package:tienda/ui/vender.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  // Mediodía de un día fijo, en hora local: todo cae "hoy".
  var ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> abrir(WidgetTester tester, Widget pantalla) async {
    tester.view.physicalSize = const Size(
      1080,
      2340,
    ); // teléfono parecido al de la tienda
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora),
        ],
        child: MaterialApp(theme: temaTienda(), home: pantalla),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Favorito = aparece en «De siempre», que es donde abre Vender.
  Future<String> producto(String nombre, int? precio, {bool favorito = true}) async {
    final p = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    if (precio != null) await libro.nuevoPrecio(p, esVenta: true, centavos: precio);
    if (favorito) await libro.marcarFavorito(p, true);
    return p;
  }

  testWidgets(
    'vender: tocar 2 gaseosas y 1 pan, Cobrar → venta anotada en 3 toques',
    (tester) async {
      await tester.runAsync(() async {
        await producto('Gaseosa 500 ml', 500);
        await producto('Pan', 50);
      });
      await abrir(tester, const PantallaVender());
      expect(find.text('Gaseosa 500 ml'), findsOneWidget);

      await tester.tap(find.text('Gaseosa 500 ml'));
      await tester.tap(find.text('Gaseosa 500 ml'));
      await tester.tap(find.text('Pan'));
      await tester.pump();
      expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 10,50');

      await tester.tap(find.byKey(const Key('cobrar')));
      await tester.pumpAndSettle();
      expect(find.text('Está bien, cobrar'), findsOneWidget);
      await tester.tap(find.byKey(const Key('cobrar_cuenta')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('me_dio_justo')));
      await tester.pumpAndSettle();
      expect(find.text('Cobraste Bs 10,50'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('total'))).data, 'Bs 0,00');
      quitarAviso(tester.element(find.byType(PantallaVender)));
      await tester.pump();

      final caja = await tester.runAsync(
        () => libro.cajaEntre(ahora - 1, ahora + 1),
      );
      expect(caja, 1050);
      final grupos = await tester.runAsync(
        () => db
            .customSelect(
              'SELECT count(DISTINCT grupo_id) AS n, count(*) AS f FROM movimientos',
            )
            .getSingle(),
      );
      expect(grupos!.read<int>('n'), 1); // un solo "ticket"
      expect(grupos.read<int>('f'), 2); // dos líneas
    },
  );

  testWidgets(
    'vender: «Para la casa» anota consumo propio en la cuenta de la abuela',
    (tester) async {
      await tester.runAsync(() => producto('Gaseosa 2 L', 1200));
      await abrir(tester, const PantallaVender());
      await tester.tap(find.text('Gaseosa 2 L'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('para_la_casa')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('casa_si')));
      await tester.pumpAndSettle();
      expect(find.text('Anotado para la casa'), findsOneWidget);
      final saldo = await tester.runAsync(
        () async => libro.saldoCuenta(await libro.cuentaPropia()),
      );
      expect(saldo, 1200);
    },
  );

  testWidgets(
    'vender: producto sin precio pide el precio (lo pone la abuela)',
    (tester) async {
      await tester.runAsync(() => producto('Fideo', null));
      await abrir(tester, const PantallaVender());
      expect(find.text('Poner precio'), findsOneWidget);
      await tester.tap(find.text('Fideo'));
      await tester.pumpAndSettle();
      for (final t in ['6', ',', '5', '0']) {
        await tester.tap(find.byKey(Key('tecla_$t')));
      }
      await tester.tap(find.byKey(const Key('guardar_precio')));
      await tester.pumpAndSettle();
      expect(find.text('Bs 6,50'), findsWidgets);
      expect(find.text('Poner precio'), findsNothing);
    },
  );

  testWidgets('caja de hoy: totales y anular con motivo', (tester) async {
    late String gasto;
    await tester.runAsync(() async {
      final p = await producto('Pan', 50);
      await libro.registrarConteoCaja(0);
      ahora += 1000;
      await libro.registrarSalida(p, 10); // +500
      gasto = await libro.registrarGasto(200, nota: 'bolsas'); // −200
    });
    await abrir(tester, const PantallaCajaHoy());
    String caja() => tester.widget<Text>(find.byKey(const Key('caja_esperada'))).data!;
    expect(caja(), 'Bs 3,00');

    // Anular el gasto: queda tachado y la caja vuelve a 5,00.
    final anular = find.descendant(
      of: find.ancestor(of: find.text('Gasto · bolsas'), matching: find.byType(ListTile)),
      matching: find.text('Anular'),
    );
    // La lista se arma a medida que se baja: hay que llegar hasta la fila.
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.ensureVisible(anular);
    await tester.pumpAndSettle();
    await tester.tap(anular);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'era de la casa');
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 2000)); // volver arriba
    await tester.pumpAndSettle();
    expect(caja(), 'Bs 5,00');
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();
    // Beta 2.3: cada fila dice también el día y la hora.
    expect(find.textContaining('· anulado'), findsOneWidget);
    final motivo = await tester.runAsync(
      () => db
          .customSelect(
            "SELECT motivo FROM movimientos WHERE anula_id = '$gasto'",
          )
          .getSingle(),
    );
    expect(motivo!.read<String>('motivo'), 'era de la casa');
  });

  testWidgets(
    'accesibilidad: botones de al menos 48 dp y texto con contraste',
    (tester) async {
      await tester.runAsync(() => producto('Pan', 50));
      await abrir(tester, const PantallaVender());
      final handle = tester.ensureSemantics();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    },
  );
}
