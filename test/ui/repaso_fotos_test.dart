// Repasar fotos, «La foto está mal» y la foto quitada.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/fotos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/camara.dart';
import 'package:tienda/ui/inicio.dart';
import 'package:tienda/ui/piezas/foto_producto.dart';
import 'package:tienda/ui/producto.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/repaso_fotos.dart';
import 'package:tienda/ui/tema.dart';

class CamaraDePrueba extends Camara {
  CamaraDePrueba(this.carpeta);
  final Directory carpeta;
  var cancelar = false;
  String? perdida;
  var veces = 0;

  String nueva() {
    final f = File('${carpeta.path}/tomada_${veces++}.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    return f.path;
  }

  @override
  Future<String?> tomar({required bool camara}) async =>
      cancelar ? null : nueva();

  @override
  Future<String?> recuperar() async => perdida;
}

void main() {
  late BaseDatos db;
  late Libro libro;
  late Fotos fotos;
  late Directory carpeta;
  late CamaraDePrueba camara;
  final ahora = DateTime(2026, 12, 16, 12).millisecondsSinceEpoch;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
    fotos = Fotos(libro, reloj: () => ahora);
    carpeta = Directory.systemTemp.createTempSync('fotos_prueba');
    camara = CamaraDePrueba(carpeta);
  });
  tearDown(() async {
    await db.close();
    try {
      carpeta.deleteSync(recursive: true);
    } catch (_) {}
  });

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 2; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }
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
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => ahora),
          carpetaRespaldosProvider.overrideWith((ref) async => carpeta),
          camaraProvider.overrideWithValue(camara),
          catalogoFotosProvider.overrideWith((ref) async => {'P-1', 'P-2'}),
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

  Future<void> tocar(WidgetTester tester, String clave) async {
    await tester.ensureVisible(find.byKey(Key(clave)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(clave)));
    await esperar(tester);
  }

  Future<String> producto(String nombre, {String? codigo, int vendidos = 0}) async {
    final id = await libro.crearProducto(
      nombre,
      codigoOrigen: codigo,
      estado: EstadoProducto.activo,
    );
    if (vendidos > 0) {
      await libro.nuevoPrecio(id, esVenta: true, centavos: 100);
      await libro.registrarSalida(id, vendidos);
    }
    return id;
  }

  Future<ProductoVista> ficha(WidgetTester tester, String id) async =>
      (await tester.runAsync(
        () async => (await libro.buscarProductos(
          '',
          estados: EstadoProducto.values.toSet(),
        )).firstWhere((p) => p.id == id),
      ))!;

  String avance(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('avance_fotos'))).data!;

  testWidgets('primero lo más vendido; Sí no repite; volver deshace', (
    tester,
  ) async {
    late String arroz, fideo;
    await tester.runAsync(() async {
      arroz = await producto('Arroz', codigo: 'P-1', vendidos: 1);
      fideo = await producto('Fideo', codigo: 'P-2', vendidos: 5);
      await producto('Sal');
    });
    await abrir(tester, const PantallaRepasoFotos());
    expect(avance(tester), '0 de 3 listos');
    expect(find.text('Fideo'), findsOneWidget);
    expect(find.text('¿Es este?'), findsOneWidget);

    await tocar(tester, 'foto_si');
    expect(avance(tester), '1 de 3 listos');
    expect(find.text('Arroz'), findsOneWidget);

    await tocar(tester, 'foto_anterior');
    expect(find.text('Fideo'), findsOneWidget);
    expect(avance(tester), '0 de 3 listos');
    await tocar(tester, 'foto_si');

    // Se sale y se vuelve: no repite lo confirmado.
    await abrir(tester, const PantallaRepasoFotos());
    expect(avance(tester), '1 de 3 listos');
    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Fideo'), findsNothing);
    final marcas = await tester.runAsync(fotos.marcas);
    expect(marcas, {fideo: MarcaFoto.lista});
    expect(marcas!.containsKey(arroz), isFalse);
  });

  testWidgets('Después vuelve al final; sin foto; cancelar no cambia nada', (
    tester,
  ) async {
    late String sal;
    await tester.runAsync(() async {
      sal = await producto('Sal', vendidos: 5);
      await producto('Vela', vendidos: 1);
    });
    await abrir(tester, const PantallaRepasoFotos());
    expect(find.text('Todavía no tiene foto.'), findsOneWidget);
    await tocar(tester, 'foto_despues');
    expect(find.text('Vela'), findsOneWidget);
    await abrir(tester, const PantallaRepasoFotos());
    expect(find.text('Vela'), findsOneWidget);
    await tocar(tester, 'foto_despues');
    expect(find.text('Sal'), findsOneWidget);

    camara.cancelar = true;
    await tocar(tester, 'foto_sacar');
    expect(find.byKey(const Key('usar_foto')), findsNothing);
    expect((await ficha(tester, sal)).fotoRuta, isNull);
    expect(await tester.runAsync(fotos.marcas), isEmpty);
    expect(await tester.runAsync(fotos.camaraPendiente), isNull);
  });

  testWidgets('sacar foto: la ve, puede sacar otra y recién ahí se guarda', (
    tester,
  ) async {
    late String sal;
    await tester.runAsync(() async => sal = await producto('Sal'));
    await abrir(tester, const PantallaRepasoFotos());
    await tocar(tester, 'foto_sacar');
    expect((await ficha(tester, sal)).fotoRuta, isNull);
    await tocar(tester, 'sacar_otra');
    expect(camara.veces, 2);
    await tocar(tester, 'usar_foto');

    final ruta = (await ficha(tester, sal)).fotoRuta!;
    expect(ruta.replaceAll('\\', '/'), endsWith('/fotos/$sal.jpg'));
    expect(File(ruta).existsSync(), isTrue);
    expect(avance(tester), '1 de 1 listos');
    expect(find.textContaining('Ya están todas'), findsOneWidget);
  });

  testWidgets('quitada se ve el dibujo en cualquier pantalla', (tester) async {
    late String arroz;
    await tester.runAsync(
      () async => arroz = await producto('Arroz', codigo: 'P-1'),
    );
    await abrir(tester, const PantallaRepasoFotos());
    expect(find.byType(Image), findsOneWidget);
    await tocar(tester, 'foto_quitar');
    expect(avance(tester), '1 de 1 listos');

    await abrir(
      tester,
      const Scaffold(body: FotoProducto(codigoOrigen: 'P-1')),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byType(Icon), findsOneWidget);
    expect(await tester.runAsync(fotos.marcas), {arroz: MarcaFoto.quitada});
  });

  testWidgets('La foto está mal: quitar y volver a poner la del catálogo', (
    tester,
  ) async {
    late String arroz;
    await tester.runAsync(() async {
      arroz = await producto('Arroz', codigo: 'P-1');
      await fotos.fotoNueva(arroz, camara.nueva());
    });
    await abrir(tester, PantallaProducto(id: arroz));
    await tocar(tester, 'foto_mal');
    await tocar(tester, 'foto_quitar');
    expect(find.byKey(const Key('foto_mal')), findsNothing);
    expect(await tester.runAsync(fotos.marcas), {arroz: MarcaFoto.quitada});

    await tocar(tester, 'foto_volver_a_poner');
    expect(find.byKey(const Key('foto_mal')), findsOneWidget);
    expect((await ficha(tester, arroz)).fotoRuta, isNull);
    expect(await tester.runAsync(fotos.marcas), {arroz: MarcaFoto.lista});
  });

  testWidgets('Android cerró la app con la cámara abierta: la foto vuelve', (
    tester,
  ) async {
    late String sal;
    await tester.runAsync(() async {
      sal = await producto('Sal');
      await fotos.esperarCamara(sal);
      camara.perdida = camara.nueva();
    });
    await abrir(tester, const PantallaInicio());
    expect(find.text('¿Se ve bien?'), findsOneWidget);
    await tocar(tester, 'usar_foto');
    expect((await ficha(tester, sal)).fotoRuta, isNotNull);
    expect(find.text('Todo listo'), findsOneWidget);
  });

  testWidgets('Inicio con letra grande muestra el avance y entra', (
    tester,
  ) async {
    await tester.runAsync(() => producto('Sal'));
    await abrir(tester, const PantallaInicio(), chico: true);
    expect(find.text('Repasar fotos'), findsOneWidget);
    expect(find.text('0 de 1 listos'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pantalla de repaso con letra grande, sin cortes', (tester) async {
    await tester.runAsync(
      () => producto('Arroz de grano largo extra', codigo: 'P-1'),
    );
    await abrir(tester, const PantallaRepasoFotos(), chico: true);
    await tocar(tester, 'foto_despues');
    expect(tester.takeException(), isNull);
  });
}
