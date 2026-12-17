// Ficha de producto: precio de a 0,50, guía, nombre, estante, favorito y foto.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/piezas/estilo.dart';
import 'package:tienda/ui/producto.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  final ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<void> esperar(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> abrir(
    WidgetTester tester,
    Widget pantalla, {
    bool chico = false,
  }) async {
    tester.view.physicalSize = chico
        ? const Size(360, 800)
        : const Size(1080, 2340);
    tester.view.devicePixelRatio = chico ? 1 : 2.75;
    addTearDown(tester.view.reset);
    // Árbol limpio: si no, el Navigator conserva las rutas de la apertura anterior.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora),
        ],
        child: MaterialApp(
          theme: temaTienda(),
          builder: chico
              ? (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(1.3)),
                  child: child ?? const SizedBox.shrink(),
                )
              : null,
          home: pantalla,
        ),
      ),
    );
    await esperar(tester);
  }

  Future<String> producto(
    String nombre, {
    int? venta,
    Usuario usuario = Usuario.abuela,
  }) async {
    final id = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    if (venta != null) {
      await libro.nuevoPrecio(
        id,
        esVenta: true,
        centavos: venta,
        usuario: usuario,
      );
    }
    return id;
  }

  testWidgets('− y + cambian el número; se guarda una sola vez, nunca bajo 0,50', (
    tester,
  ) async {
    final id = await tester.runAsync(() => producto('Arroz', venta: 1000));
    await abrir(tester, PantallaProducto(id: id!));
    expect(find.text('Bs 10,00'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mas_050')));
    await tester.tap(find.byKey(const Key('mas_050')));
    await tester.tap(find.byKey(const Key('menos_050')));
    await tester.pump();

    expect(find.text('Bs 10,50'), findsOneWidget);
    expect(find.text('Sin guardar'), findsOneWidget);
    expect(find.text('Guardar Bs 10,50'), findsOneWidget);
    expect(
      await tester.runAsync(() => libro.historialPrecios(id, esVenta: true)),
      [1000],
    );

    await tester.tap(find.byKey(const Key('guardar_precio')));
    await esperar(tester);
    expect(
      await tester.runAsync(() => libro.historialPrecios(id, esVenta: true)),
      [1050, 1000],
    );
    expect(find.text('Este precio está bien'), findsOneWidget);

    final piso = await tester.runAsync(() => producto('Sal', venta: 100));
    await abrir(tester, PantallaProducto(id: piso!));
    await tester.tap(find.byKey(const Key('menos_050')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('menos_050')));
    await tester.pump();
    expect(find.text('Bs 0,50'), findsOneWidget);
    expect(find.text('Guardar Bs 0,50'), findsOneWidget);
    expect(
      await tester.runAsync(() => libro.historialPrecios(piso, esVenta: true)),
      [100],
    );
  });

  testWidgets('Este precio está bien lo anota la abuela, el monto no cambia', (
    tester,
  ) async {
    final id = await tester.runAsync(
      () => producto('Arroz', venta: 1000, usuario: Usuario.importacion),
    );
    await abrir(tester, PantallaProducto(id: id!));
    await tester.ensureVisible(find.text('Este precio está bien'));
    await tester.tap(find.text('Este precio está bien'));
    await esperar(tester);

    final fila = await tester.runAsync(
      () => db
          .customSelect(
            'SELECT usuario, centavos, fuente FROM precios WHERE producto_id = ? '
            "AND tipo = 'venta' ORDER BY rowid DESC LIMIT 1",
            variables: [Variable.withString(id)],
          )
          .getSingle(),
    );
    expect(fila!.read<String>('usuario'), 'abuela');
    expect(fila.read<int>('centavos'), 1000);
    expect(fila.read<String?>('fuente'), 'confirmado por la abuela');
    expect(
      await tester.runAsync(() => libro.historialPrecios(id, esVenta: true)),
      [1000, 1000],
    );
    final vista = await tester.runAsync(
      () => libro.buscarProductos('arroz').then((l) => l.single),
    );
    expect(vista!.precioConfirmado, isTrue);
    expect(vista.precioVenta, 1000);
  });

  testWidgets('guía con mes si hay fecha; sin dato no hay línea; no sugiere precio', (
    tester,
  ) async {
    final id = await tester.runAsync(() async {
      final p = await producto('Arroz', venta: 1000);
      await libro.nuevoPrecio(p, esVenta: false, centavos: 1150);
      Future<void> ref(String clave, int centavos, String tipo, int? fecha) =>
          db.customInsert(
            'INSERT INTO precios_referencia (id, producto_id, centavos, lugar_tipo, '
            'lugar, ciudad, fecha, link, creado_en) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
            variables: [
              Variable.withString(clave),
              Variable.withString(p),
              Variable.withInt(centavos),
              Variable.withString(tipo),
              const Variable<String>(null),
              const Variable<String>(null),
              Variable<int>(fecha),
              const Variable<String>(null),
              Variable.withInt(ahora),
            ],
          );
      await ref(
        '00000000-0000-4000-8000-000000000001',
        1590,
        'supermercado',
        DateTime(2026, 12, 1).millisecondsSinceEpoch,
      );
      await ref(
        '00000000-0000-4000-8000-000000000002',
        1400,
        'mercado',
        DateTime(2026, 11, 20).millisecondsSinceEpoch,
      );
      await ref('00000000-0000-4000-8000-000000000003', 900, 'barrio', null);
      return p;
    });
    await abrir(tester, PantallaProducto(id: id!));

    expect(
      tester.widget<Text>(find.byKey(const Key('guia_te_costo'))).data,
      'Bs 11,50',
    );
    expect(find.text('Te costó'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('guia_supermercado'))).data,
      'Bs 15,90 en diciembre',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('guia_mercado'))).data,
      'Bs 14,00 en noviembre',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('guia_barrio'))).data,
      'Bs 9,00',
    );
    expect(find.text('En supermercado'), findsOneWidget);
    expect(find.text('En mercado'), findsOneWidget);
    expect(find.text('En barrio'), findsOneWidget);
    expect(find.text('Este precio está bien'), findsOneWidget);
    expect(find.text('Guardar Bs 15,90'), findsNothing);
    expect(find.textContaining('suger'), findsNothing);
    expect(find.textContaining('conviene'), findsNothing);

    final otro = await tester.runAsync(() => producto('Fideo', venta: 650));
    await abrir(tester, PantallaProducto(id: otro!));
    expect(find.text('Te costó'), findsNothing);
    expect(find.text('En supermercado'), findsNothing);
    expect(find.text('En mercado'), findsNothing);
    expect(find.text('En barrio'), findsNothing);
  });

  testWidgets('nombre, estante, favorito y foto', (tester) async {
    String? origen;
    final id = await tester.runAsync(() => producto('Arroz', venta: 1000));
    await abrir(
      tester,
      PantallaProducto(
        id: id!,
        elegirFoto: (camara) async {
          origen = camara ? 'camara' : 'galeria';
          return camara ? '/camara.jpg' : '/galeria.jpg';
        },
      ),
    );

    await tester.enterText(find.byKey(const Key('nombre')), 'Arroz especial');
    await tester.tap(find.byKey(const Key('guardar_nombre')));
    await esperar(tester);
    final renombrado = await tester.runAsync(
      () => libro.buscarProductos('especial').then((l) => l.single),
    );
    expect(renombrado!.nombre, 'Arroz especial');

    await tester.tap(find.byKey(const Key('favorito')));
    await esperar(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('estante_Bebidas')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('estante_Bebidas')));
    await esperar(tester);
    expect(find.text('Bebidas, elegido'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('camara')));
    await tester.tap(find.byKey(const Key('camara')));
    await esperar(tester);
    await tester.tap(find.byKey(const Key('usar_foto')));
    await esperar(tester);
    expect(origen, 'camara');
    await tester.ensureVisible(find.byKey(const Key('galeria')));
    await tester.tap(find.byKey(const Key('galeria')));
    await esperar(tester);
    await tester.tap(find.byKey(const Key('usar_foto')));
    await esperar(tester);
    final ficha = await tester.runAsync(
      () => libro.buscarProductos('especial').then((l) => l.single),
    );
    expect(ficha!.favorito, isTrue);
    expect(ficha.estante, 'Bebidas');
    expect(ficha.fotoRuta, '/galeria.jpg');
    expect(origen, 'galeria');
  });

  testWidgets('letra al 130 % en 360×800, sin cortes', (tester) async {
    final id = await tester.runAsync(() => producto('Arroz', venta: 1000));
    await abrir(tester, PantallaProducto(id: id!), chico: true);
    expect(find.text('− 0,50'), findsOneWidget);
    expect(find.text('+ 0,50'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(Key('estante_${Estilo.estantes.last}')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Llegaron más'), findsOneWidget);
  });
}
