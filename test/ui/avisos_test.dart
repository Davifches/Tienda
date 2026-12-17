import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/piezas/estilo.dart';

Future<BuildContext> _montar(
  WidgetTester tester, {
  Size tamano = const Size(800, 1200),
  double escala = 1,
  double barra = 0,
  bool topeDeLetra = false,
  void Function()? alAbajo,
  WidgetBuilder? casa,
}) async {
  tester.view.physicalSize = tamano;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(top: barra);
  tester.view.viewPadding = FakeViewPadding(top: barra);
  addTearDown(tester.view.reset);
  if (escala != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = escala;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  late BuildContext contexto;
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, hijo) {
        final cuerpo = hijo ?? const SizedBox();
        if (!topeDeLetra) return cuerpo;
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: cuerpo,
        );
      },
      home: Builder(
        builder: (context) {
          contexto = context;
          if (casa != null) return casa(context);
          return Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: FilledButton(
                key: const Key('abajo'),
                onPressed: alAbajo,
                child: const Text('Abajo'),
              ),
            ),
          );
        },
      ),
    ),
  );
  return contexto;
}

void main() {
  testWidgets('sale arriba, debajo de la barra, y no tapa el botón de abajo', (
    tester,
  ) async {
    var tocado = 0;
    final contexto = await _montar(
      tester,
      barra: 40,
      alAbajo: () => tocado++,
    );

    avisar(contexto, 'Se anotó la venta');
    await tester.pump();
    final arriba = tester.getTopLeft(find.text('Se anotó la venta')).dy;
    await tester.pump(const Duration(milliseconds: 400));
    final abajoDelSlide = tester.getTopLeft(find.text('Se anotó la venta')).dy;

    expect(abajoDelSlide, greaterThan(arriba));
    expect(abajoDelSlide, greaterThanOrEqualTo(40));
    expect(abajoDelSlide, lessThan(160));
    expect(
      tester.getRect(find.text('Se anotó la venta')).bottom,
      lessThan(tester.getRect(find.byKey(const Key('abajo'))).top),
    );
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Se anotó la venta')).style?.fontSize,
      greaterThanOrEqualTo(20),
    );

    await tester.tap(find.byKey(const Key('abajo')));
    expect(tocado, 1);

    await tester.tap(find.text('Se anotó la venta'));
    await tester.pump();
    expect(find.text('Se anotó la venta'), findsNothing);
  });

  testWidgets('se va solo: 4 s sin botón y 10 s con botón', (tester) async {
    final contexto = await _montar(tester);
    avisar(contexto, 'Un momento');
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Un momento'), findsNothing);

    avisar(contexto, 'Con botón', boton: 'Me equivoqué');
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Con botón'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Con botón'), findsNothing);
  });

  testWidgets('el botón cierra el aviso y se llama una sola vez', (tester) async {
    var veces = 0;
    final contexto = await _montar(tester);
    avisar(
      contexto,
      'Venta anotada',
      boton: 'Me equivoqué',
      claveBoton: const Key('me_equivoque'),
      alTocarBoton: () => veces++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final alto = tester.getSize(find.byKey(const Key('me_equivoque'))).height;
    expect(alto, greaterThanOrEqualTo(Estilo.botonAlto));

    await tester.tap(find.byKey(const Key('me_equivoque')));
    await tester.pump();
    expect(veces, 1);
    expect(find.text('Venta anotada'), findsNothing);

    avisar(
      contexto,
      'Otra vez',
      boton: 'Me equivoqué',
      claveBoton: const Key('me_equivoque'),
      alTocarBoton: () => veces++,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final boton = tester.widget<FilledButton>(
      find.byKey(const Key('me_equivoque')),
    );
    boton.onPressed!();
    boton.onPressed!();
    await tester.pump();
    expect(veces, 2);
    expect(find.byKey(const Key('me_equivoque')), findsNothing);
  });

  testWidgets('uno reemplaza al otro y el reloj viejo no lo apaga', (tester) async {
    final contexto = await _montar(tester);
    avisar(contexto, 'Primero');
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    avisar(
      contexto,
      'Segundo',
      tipo: TipoAviso.atencion,
      boton: 'Ver',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Primero'), findsNothing);
    expect(find.text('Segundo'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Segundo'), findsOneWidget);

    quitarAviso(contexto);
    await tester.pump();
    expect(find.text('Segundo'), findsNothing);
  });

  testWidgets('sigue a la vista después de cerrar la pantalla', (tester) async {
    final contexto = await _montar(
      tester,
      casa: (context) => Scaffold(
        body: FilledButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (ruta) => Scaffold(
                  body: FilledButton(
                    key: const Key('mostrar'),
                    onPressed: () {
                      avisar(ruta, 'Sigue a la vista', tipo: TipoAviso.error);
                      Navigator.of(ruta).pop();
                    },
                    child: const Text('Mostrar'),
                  ),
                ),
              ),
            );
          },
          child: const Text('Abrir'),
        ),
      ),
    );
    expect(contexto.mounted, isTrue);

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mostrar')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Abrir'), findsOneWidget);
    expect(find.text('Sigue a la vista'), findsOneWidget);
    expect(find.byIcon(Icons.error), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Sigue a la vista')).dy,
      lessThan(200),
    );
  });

  testWidgets('colores con contraste y aviso en vivo', (tester) async {
    final handle = tester.ensureSemantics();
    final contexto = await _montar(tester);

    Future<void> revisar(String titulo, TipoAviso tipo, Color fondo, Color tinta) async {
      avisar(contexto, titulo, detalle: 'Detalle', tipo: tipo);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final material = tester.widget<Material>(
        find.ancestor(of: find.text(titulo), matching: find.byType(Material)).first,
      );
      expect(material.color, fondo);
      expect(tester.widget<Text>(find.text(titulo)).style?.color, tinta);
      expect(tester.widget<Text>(find.text('Detalle')).style?.color, tinta);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.liveRegion == true,
        ),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      quitarAviso(contexto);
      await tester.pump();
    }

    await revisar('Bien', TipoAviso.bien, Estilo.cobrar, Colors.white);
    await revisar('Ojo', TipoAviso.atencion, Estilo.cartelito, Estilo.textoOscuro);
    await revisar('Fallo', TipoAviso.error, Estilo.deuda, Colors.white);
    handle.dispose();
  });

  testWidgets('letra al 200 % en 360×800 no se corta y cabe en media pantalla', (
    tester,
  ) async {
    const largo =
        'No se anotó la venta de la gaseosa cola retornable de dos litros '
        'y medio porque faltó guardar el movimiento en el cuaderno de hoy';
    final contexto = await _montar(
      tester,
      tamano: const Size(360, 800),
      escala: 2,
    );
    avisar(
      contexto,
      largo,
      detalle: largo,
      tipo: TipoAviso.error,
      boton: 'Me equivoqué',
      claveBoton: const Key('me_equivoque'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    final caja = tester.getRect(find.byType(SingleChildScrollView));
    expect(caja.height, lessThanOrEqualTo(400));
    expect(caja.left, greaterThanOrEqualTo(0));
    expect(caja.right, lessThanOrEqualTo(360));
    expect(caja.top, greaterThanOrEqualTo(0));
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.text(largo), findsWidgets);
    expect(
      tester.getSize(find.byKey(const Key('me_equivoque'))).height,
      greaterThanOrEqualTo(60),
    );
  });

  testWidgets('respeta el tope de letra del 150 %', (tester) async {
    final contexto = await _montar(tester, escala: 2, topeDeLetra: true);
    avisar(contexto, 'Tope');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('Tope'))).scale(1),
      1.5,
    );
  });

  testWidgets('se cierra al deslizarlo hacia arriba', (tester) async {
    final contexto = await _montar(tester);
    avisar(contexto, 'Deslizar');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final inicio = tester.getCenter(find.text('Deslizar'));
    final gesto = await tester.startGesture(inicio);
    await gesto.moveBy(const Offset(0, -80));
    await gesto.up();
    await tester.pump();
    expect(find.text('Deslizar'), findsNothing);
  });

  testWidgets('al desmontar la app no queda un temporizador vivo', (tester) async {
    final contexto = await _montar(tester);
    avisar(contexto, 'Todavía en pantalla', boton: 'Me equivoqué');
    await tester.pump();
    expect(find.text('Todavía en pantalla'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.binding.transientCallbackCount, 0);
  });
}
