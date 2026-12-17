import 'estadisticas.dart';
import 'libro.dart';

/// Cómo ordenar una lista de productos. Lo que no se sabe queda al final.
enum Orden {
  abecedario,
  masVendidos,
  vendidosHacePoco,
  masHay,
  tamano,
  precio,
}

/// Cómo ordenar «Ver todo lo que vendiste».
enum OrdenVendido { masUnidades, masPlata, ultimo, primero, abecedario }

String nombreOrden(Orden orden) => switch (orden) {
  Orden.abecedario => 'A a la Z',
  Orden.masVendidos => 'Lo que más se vende',
  Orden.vendidosHacePoco => 'Lo último que vendiste',
  Orden.masHay => 'Lo que más hay',
  Orden.tamano => 'Del más grande al más chico',
  Orden.precio => 'Del más barato al más caro',
};

String nombreOrdenVendido(OrdenVendido orden) => switch (orden) {
  OrdenVendido.masUnidades => 'Lo que más se vendió',
  OrdenVendido.masPlata => 'Lo que más plata dejó',
  OrdenVendido.ultimo => 'Lo último que vendiste',
  OrdenVendido.primero => 'Lo primero que vendiste',
  OrdenVendido.abecedario => 'A a la Z',
};

final _tamano = RegExp(
  r'(\d+(?:[.,]\d{1,3})?)\s*'
  '(mililitros|mililitro|litros|litro|kilogramos|kilogramo|kilos|kilo|gramos|gramo|ml|lts|lt|kg|gr|g|l)'
  r'(?![a-z])',
  caseSensitive: false,
);

/// Tamaño en mililitros o en gramos. Sin un tamaño claro: NULL.
int? tamanoDe(String nombre) {
  final m = _tamano.firstMatch(nombre);
  if (m == null) return null;
  final factor = switch (m.group(2)!.toLowerCase()) {
    'ml' || 'mililitro' || 'mililitros' => 1,
    'l' || 'lt' || 'lts' || 'litro' || 'litros' => 1000,
    'g' || 'gr' || 'gramo' || 'gramos' => 1,
    'kg' || 'kilo' || 'kilos' || 'kilogramo' || 'kilogramos' => 1000,
    _ => null,
  };
  if (factor == null) return null;
  return _porFactor(m.group(1)!, factor);
}

/// [numero] × [factor], en enteros. «2,5» con factor 1000 da 2500.
int? _porFactor(String numero, int factor) {
  final partes = numero.replaceAll(',', '.').split('.');
  if (partes.isEmpty || partes.length > 2) return null;
  final entero = int.tryParse(partes[0]);
  if (entero == null) return null;
  var milesimas = entero * 1000;
  if (partes.length == 2) {
    final frac = partes[1];
    final n = int.tryParse(frac);
    if (n == null || frac.isEmpty || frac.length > 3) return null;
    var extra = n;
    for (var i = frac.length; i < 3; i++) {
      extra *= 10;
    }
    milesimas += extra;
  }
  return milesimas * factor ~/ 1000;
}

/// NULL al final. [mayorPrimero]: el número grande va antes.
int _nulos(int? a, int? b, {required bool mayorPrimero}) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return mayorPrimero ? b.compareTo(a) : a.compareTo(b);
}

int _porNombre(ProductoVista a, ProductoVista b, int ia, int ib) {
  final n = normalizar(a.nombre).compareTo(normalizar(b.nombre));
  return n != 0 ? n : ia.compareTo(ib);
}

/// Orden estable. Empata por nombre, sin mirar tildes.
/// En [vendidos], el que no está vendió 0. En [stock] y [ultimaVenta], NULL es «no se sabe».
List<ProductoVista> ordenar(
  List<ProductoVista> lista,
  Orden orden, {
  Map<String, int>? vendidos,
  Map<String, int>? ultimaVenta,
  Map<String, int?>? stock,
}) {
  final filas = [for (var i = 0; i < lista.length; i++) (i, lista[i])];
  int? vendio(ProductoVista p) => vendidos == null ? null : (vendidos[p.id] ?? 0);
  int? cuando(ProductoVista p) => ultimaVenta == null ? null : ultimaVenta[p.id];
  int? hay(ProductoVista p) => stock == null ? null : stock[p.id];

  filas.sort((a, b) {
    final c = switch (orden) {
      Orden.abecedario => 0,
      Orden.masVendidos => _nulos(vendio(a.$2), vendio(b.$2), mayorPrimero: true),
      Orden.vendidosHacePoco => _nulos(cuando(a.$2), cuando(b.$2), mayorPrimero: true),
      Orden.masHay => _nulos(hay(a.$2), hay(b.$2), mayorPrimero: true),
      Orden.tamano => _nulos(tamanoDe(a.$2.nombre), tamanoDe(b.$2.nombre), mayorPrimero: true),
      Orden.precio => _nulos(a.$2.precioVenta, b.$2.precioVenta, mayorPrimero: false),
    };
    return c != 0 ? c : _porNombre(a.$2, b.$2, a.$1, b.$1);
  });
  return [for (final f in filas) f.$2];
}

/// Al buscar, si no eligió un orden: primero los que empiezan con lo escrito,
/// y entre esos, del más grande al más chico.
List<ProductoVista> ordenarAlBuscar(List<ProductoVista> lista, String consulta) {
  final q = normalizar(consulta);
  if (q.isEmpty) return List<ProductoVista>.of(lista);
  final filas = [for (var i = 0; i < lista.length; i++) (i, lista[i])];
  filas.sort((a, b) {
    final ga = normalizar(a.$2.nombre).startsWith(q) ? 0 : 1;
    final gb = normalizar(b.$2.nombre).startsWith(q) ? 0 : 1;
    if (ga != gb) return ga.compareTo(gb);
    final c = _nulos(tamanoDe(a.$2.nombre), tamanoDe(b.$2.nombre), mayorPrimero: true);
    return c != 0 ? c : _porNombre(a.$2, b.$2, a.$1, b.$1);
  });
  return [for (final f in filas) f.$2];
}

/// Orden estable de lo vendido. Empata por nombre, sin tildes.
List<VendidoDetalle> ordenarVendido(List<VendidoDetalle> lista, OrdenVendido orden) {
  final filas = [for (var i = 0; i < lista.length; i++) (i, lista[i])];
  filas.sort((a, b) {
    final c = switch (orden) {
      OrdenVendido.masUnidades => b.$2.cantidad.compareTo(a.$2.cantidad),
      OrdenVendido.masPlata => b.$2.centavos.compareTo(a.$2.centavos),
      OrdenVendido.ultimo => b.$2.ultimaFecha.compareTo(a.$2.ultimaFecha),
      OrdenVendido.primero => a.$2.primeraFecha.compareTo(b.$2.primeraFecha),
      OrdenVendido.abecedario => 0,
    };
    if (c != 0) return c;
    final n = normalizar(a.$2.nombre).compareTo(normalizar(b.$2.nombre));
    return n != 0 ? n : a.$1.compareTo(b.$1);
  });
  return [for (final f in filas) f.$2];
}
