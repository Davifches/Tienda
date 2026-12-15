// Beta 2: precio confirmado, repaso, más vendidos, monto suelto, estante, referencias y carga inicial.
// Datos INVENTADOS. Reglas: AGENTS.md 1 a 6.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/catalogo_inicial.dart';
import 'package:tienda/datos/importador.dart';
import 'package:tienda/datos/libro.dart';

const _productos = '''codigo_origen,nombre,unidad,estado,estante
T-001,Gaseosa chica,unidad,activo,Bebidas
T-002,Arroz 1 kg,unidad,activo,Abarrotes
T-003,Caramelos,unidad,pendiente_verificar,Golosinas
''';
const _precios = '''codigo_origen,tipo,centavos,confianza,fuente
T-001,venta,500,alta,audio
T-002,venta,1200,baja,audio
''';
const _referencias =
    '''codigo_origen,centavos,lugar_tipo,lugar,ciudad,fecha,link
T-001,550,mercado,Mercado X,Cochabamba,2026-11-20,https://ejemplo.test/a
T-001,600,supermercado,Super Y,Cochabamba,2026-12-01,https://ejemplo.test/b
''';

class _Bundle extends CachingAssetBundle {
  _Bundle(this.archivos);
  final Map<String, String> archivos;
  @override
  Future<ByteData> load(String key) async {
    final t = archivos[key];
    if (t == null) throw FlutterError('no está $key');
    final b = Uint8List.fromList(utf8.encode(t));
    return ByteData.sublistView(b);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BaseDatos db;
  late Libro libro;
  var t = 10000;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    t = 10000;
    libro = Libro(db, reloj: () => t++);
  });
  tearDown(() => db.close());

  Future<void> cargar() => Importador(db, reloj: () => 5000).importar(
    productosCsv: _productos,
    preciosCsv: _precios,
    referenciasCsv: _referencias,
  );

  Future<String> id(String codigo) async => (await libro.buscarProductos(
    '',
    estados: EstadoProducto.values.toSet(),
  )).firstWhere((p) => p.codigoOrigen == codigo).id;

  test('precio de importación = sin confirmar; confirmar agrega fila y no cambia el monto', () async {
    await cargar();
    final p = await id('T-001');
    var v = (await libro.buscarProductos('gaseosa')).single;
    expect(v.precioVenta, 500);
    expect(v.precioConfirmado, isFalse);
    await libro.confirmarPrecio(p);
    v = (await libro.buscarProductos('gaseosa')).single;
    expect(v.precioVenta, 500);
    expect(v.precioConfirmado, isTrue);
    expect(await libro.historialPrecios(p, esVenta: true), [500, 500]); // nada se pisó
  });

  test('confirmar sin precio avisa; no inventa uno', () async {
    await cargar();
    final p = await id('T-003');
    expect(() => libro.confirmarPrecio(p), throwsA(isA<ReglaRota>()));
    expect(await libro.precioActual(p, esVenta: true), isNull);
  });

  test('un precio nuevo de la abuela manda sobre el de importación; reimportar no lo pisa', () async {
    await cargar();
    final p = await id('T-002');
    await libro.nuevoPrecio(p, esVenta: true, centavos: 1500);
    await cargar(); // otra vez el mismo catálogo
    expect(await libro.precioActual(p, esVenta: true), 1500);
    final v = (await libro.buscarProductos('arroz')).single;
    expect(v.precioConfirmado, isTrue);
  });

  test('repaso: primero confianza baja; avance cuenta lo confirmado', () async {
    await cargar();
    final lista = await libro.productosParaRepasar();
    expect(lista.first.codigoOrigen, 'T-002'); // confianza baja
    final antes = await libro.avanceRepaso();
    expect(antes.confirmados, 0);
    expect(antes.total, 3);
    await libro.confirmarPrecio(await id('T-001'));
    final despues = await libro.avanceRepaso();
    expect(despues.confirmados, 1);
    expect((await libro.productosParaRepasar()).map((p) => p.codigoOrigen), isNot(contains('T-001')));
  });

  test('más vendidos: por cantidad, sin anulados ni «Varios»', () async {
    await cargar();
    final a = await id('T-001'), b = await id('T-002');
    await libro.registrarSalida(a, 4);
    await libro.registrarSalida(b, 3);
    final m = await libro.registrarSalida(b, 5);
    await libro.anular(m, 'error');
    await libro.registrarMontoSuelto(300);
    final top = await libro.masVendidos();
    expect(top.map((p) => p.codigoOrigen), ['T-001', 'T-002']); // el 5 anulado no cuenta
  });

  test('monto suelto: entra a la caja, no aparece en listas y el producto es uno solo', () async {
    await cargar();
    final hoy = 10000;
    await libro.registrarMontoSuelto(350);
    await libro.registrarMontoSuelto(150);
    expect(await libro.cajaEntre(hoy, hoy + 100000), 500);
    final nombres = (await libro.buscarProductos(
      '',
      estados: EstadoProducto.values.toSet(),
    )).map((p) => p.nombre);
    expect(nombres, isNot(contains('Varios')));
    final n = await db
        .customSelect("SELECT count(*) AS n FROM productos WHERE codigo_origen = 'VARIOS'")
        .getSingle();
    expect(n.read<int>('n'), 1);
    expect((await libro.avanceRepaso()).total, 3); // «Varios» no entra al repaso
  });

  test('monto suelto fiado va a un cliente; sin cuenta o con 0 avisa', () async {
    final c = await libro.crearCuenta('Cliente 1');
    await libro.registrarMontoSuelto(1000, tipo: TipoSalida.fiado, cuentaId: c);
    expect(await libro.saldoCuenta(c), 1000);
    expect(
      () => libro.registrarMontoSuelto(500, tipo: TipoSalida.fiado),
      throwsA(isA<ReglaRota>()),
    );
    expect(() => libro.registrarMontoSuelto(0), throwsA(isA<ReglaRota>()));
  });

  test('el precio puesto en la venta solo vale para «Varios», no para un producto común', () async {
    await cargar();
    final p = await id('T-001');
    expect(
      () => libro.registrarSalida(p, 1, precioPuesto: 1),
      throwsA(isA<ReglaRota>()),
    );
  });

  test('estante y referencias se importan; repetir no duplica; estante de la abuela no se pisa', () async {
    await cargar();
    var v = (await libro.buscarProductos('gaseosa')).single;
    expect(v.estante, 'Bebidas');
    expect((await libro.buscarProductos('', estante: 'Abarrotes')).length, 1);
    await libro.ponerEstante(v.id, 'Otros');
    final inf = await Importador(db, reloj: () => 5000).importar(
      productosCsv: _productos,
      preciosCsv: _precios,
      referenciasCsv: _referencias,
    );
    expect(inf.productosNuevos, 0);
    expect(inf.referenciasNuevas, 0);
    expect(inf.referenciasYaEstaban, 2);
    v = (await libro.buscarProductos('gaseosa')).single;
    expect(v.estante, 'Otros');
    final r = await libro.referencias(v.id);
    expect(r.map((x) => x.centavos), [600, 550]); // la más nueva primero
  });

  test('referencias dudosas van a revisión, no se adivinan', () async {
    await cargar();
    final inf = await Importador(db).importar(
      referenciasCsv: 'codigo_origen,centavos,lugar_tipo,lugar,ciudad,fecha,link\n'
          'T-999,500,mercado,,,2026-01-01,\n'
          'T-001,5.50,mercado,,,2026-01-01,\n'
          'T-001,500,tienda,,,2026-01-01,\n'
          'T-001,500,mercado,,,2026-02-30,\n',
    );
    expect(inf.referenciasNuevas, 0);
    expect(inf.rechazos.length, 4);
  });

  test('carga inicial: sin catálogo abre igual; con catálogo cargar dos veces no duplica', () async {
    expect(await cargarCatalogoInicial(db, bundle: _Bundle({})), isNull);
    final b = _Bundle({
      'assets/catalogo/productos.csv': _productos,
      'assets/catalogo/precios_iniciales.csv': _precios,
    }); // sin referencias.csv: no es obligatorio
    final uno = await cargarCatalogoInicial(db, bundle: b);
    expect(uno!.productosNuevos, 3);
    final dos = await cargarCatalogoInicial(db, bundle: b);
    expect(dos!.productosNuevos, 0);
    expect(dos.preciosNuevos, 0);
    final n = await db.customSelect('SELECT count(*) AS n FROM productos').getSingle();
    expect(n.read<int>('n'), 3);
  });

  test('un producto nuevo del catálogo (N-001) se importa igual que los T-', () async {
    final inf = await Importador(db).importar(
      productosCsv: 'codigo_origen,nombre,unidad,estado,estante\nN-001,Producto nuevo,unidad,activo,Otros\n',
    );
    expect(inf.productosNuevos, 1);
    expect(inf.rechazos, isEmpty);
  });
}
