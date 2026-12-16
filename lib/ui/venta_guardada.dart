import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'proveedores.dart';

/// Lo que se está vendiendo. Vive fuera de la pantalla (ver [ventaProvider]):
/// salir a Inicio y volver no lo vacía.
class VentaEnCurso {
  VentaEnCurso({String? grupo}) : grupo = grupo ?? const Uuid().v4();

  /// Con este id se anota la venta. Si ya está en la base, esta venta ya se cobró.
  final String grupo;

  final Map<String, int> cantidades = {};
  final List<int> montosSueltos = [];
  final Map<String, ProductoVista> vistos = {};

  bool get vacia => cantidades.isEmpty && montosSueltos.isEmpty;

  int get piezas =>
      cantidades.values.fold<int>(0, (s, n) => s + n) + montosSueltos.length;

  int total() {
    var t = 0;
    for (final e in cantidades.entries) {
      final precio = vistos[e.key]?.precioVenta;
      if (precio == null || e.value <= 0) continue;
      t += montoLinea(precio, e.value);
    }
    for (final m in montosSueltos) {
      t += m;
    }
    return t;
  }

  /// Copia nueva: Riverpod avisa solo cuando el estado es otro objeto.
  VentaEnCurso copia() => VentaEnCurso(grupo: grupo)
    ..cantidades.addAll(cantidades)
    ..montosSueltos.addAll(montosSueltos)
    ..vistos.addAll(vistos);
}

/// Dónde se guarda la venta sin cobrar. No es un movimiento: no va al historial.
abstract class AlmacenVenta {
  Future<String?> leer();

  /// `null` borra lo guardado. false = no se pudo escribir: la venta sigue en memoria.
  Future<bool> escribir(String? contenido);
}

/// Un archivo chico en la carpeta de la app. Si algo falla, avisa una vez: la venta sigue en memoria.
class AlmacenVentaArchivo implements AlmacenVenta {
  Future<File> _archivo() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}venta_en_curso.json');
  }

  @override
  Future<String?> leer() async {
    try {
      final f = await _archivo();
      if (!await f.exists()) return null;
      return await f.readAsString();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> escribir(String? contenido) async {
    try {
      final f = await _archivo();
      if (contenido == null) {
        if (await f.exists()) await f.delete();
        return true;
      }
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(contenido, flush: true);
      await tmp.rename(f.path);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Para pruebas: guarda en memoria lo mismo que el archivo.
class AlmacenVentaMemoria implements AlmacenVenta {
  AlmacenVentaMemoria([this.contenido]);
  String? contenido;

  @override
  Future<String?> leer() async => contenido;

  @override
  Future<bool> escribir(String? c) async {
    contenido = c;
    return true;
  }
}

/// Aviso de que el archivo no se pudo escribir. Una vez por sesión, sin frenar la venta.
final avisoVentaProvider = NotifierProvider<AvisoVenta, String?>(AvisoVenta.new);

class AvisoVenta extends Notifier<String?> {
  var _ya = false;
  var _mostrado = false;

  @override
  String? build() => null;

  void noPudeGuardar() {
    if (_ya) return;
    _ya = true;
    state =
        'No pude guardar la venta en el teléfono. Seguí vendiendo: si cerrás la app, se puede perder.';
  }

  /// La primera pantalla que lo oye lo muestra. Las otras no lo repiten.
  bool tomar() {
    if (_mostrado || state == null) return false;
    _mostrado = true;
    return true;
  }
}

/// Avisa una vez, aunque ella esté en Cobrar (esa pantalla no escucha sola).
void oirAvisoVenta(WidgetRef ref, BuildContext context) {
  ref.listen<String?>(avisoVentaProvider, (antes, ahora) {
    if (ahora == null || ahora == antes) return;
    if (!ref.read(avisoVentaProvider.notifier).tomar()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ahora, style: const TextStyle(fontSize: 20))),
    );
  });
}

final almacenVentaProvider = Provider<AlmacenVenta>(
  (_) => AlmacenVentaArchivo(),
);

const _estadosVendibles = {
  EstadoProducto.activo,
  EstadoProducto.pendienteVerificar,
};

final ventaProvider = NotifierProvider<VentaNotifier, VentaEnCurso>(
  VentaNotifier.new,
);

class VentaNotifier extends Notifier<VentaEnCurso> {
  Future<void> _escritura = Future.value();
  bool _cargada = false;

  @override
  VentaEnCurso build() {
    Future.microtask(cargarGuardada);
    return VentaEnCurso();
  }

  /// Lee el archivo una vez. Roto, vacío o con productos que ya no existen: se ignora lo malo.
  /// Los precios se leen de la base (nunca se cobra uno viejo).
  Future<void> cargarGuardada() async {
    if (_cargada) return;
    _cargada = true;
    try {
      final texto = await ref.read(almacenVentaProvider).leer();
      if (texto == null || texto.trim().isEmpty) return;
      final crudo = jsonDecode(texto);
      if (crudo is! Map) return;
      final cant = <String, int>{};
      final c = crudo['cantidades'];
      if (c is Map) {
        for (final e in c.entries) {
          final n = e.value;
          if (e.key is String && n is int && n > 0) cant[e.key as String] = n;
        }
      }
      final sueltos = <int>[];
      final s = crudo['sueltos'];
      if (s is List) {
        for (final m in s) {
          if (m is int && m > 0) sueltos.add(m);
        }
      }
      if (cant.isEmpty && sueltos.isEmpty) return;
      final g = crudo['grupo'];
      final grupo = g is String && g.length == 36 ? g : null;
      if (grupo != null && await ref.read(libroProvider).existeGrupo(grupo)) {
        // Se cobró y la app se cerró antes de borrar el archivo.
        if (state.vacia) _guardar();
        return;
      }
      final vivos = await _productosVendibles();
      // Lo que tocó mientras se leía se SUMA. No se tira la venta del archivo.
      final tocada = state;
      final nueva = VentaEnCurso(grupo: grupo ?? tocada.grupo);
      void sumar(String id, int n) {
        final prod = vivos[id] ?? tocada.vistos[id];
        if (prod == null || prod.precioVenta == null) return;
        nueva.vistos[id] = vivos[id] ?? prod;
        nueva.cantidades.update(id, (a) => a + n, ifAbsent: () => n);
      }

      for (final e in cant.entries) {
        sumar(e.key, e.value);
      }
      for (final e in tocada.cantidades.entries) {
        sumar(e.key, e.value);
      }
      nueva.montosSueltos
        ..addAll(sueltos)
        ..addAll(tocada.montosSueltos);
      if (nueva.vacia) return;
      state = nueva;
      if (!tocada.vacia) _guardar();
    } catch (_) {
      // Archivo roto: se ignora, no se rompe nada.
    }
  }

  Future<Map<String, ProductoVista>> _productosVendibles() async {
    final lista = await ref
        .read(libroProvider)
        .buscarProductos('', estados: _estadosVendibles);
    return {for (final p in lista) p.id: p};
  }

  /// Vuelve a leer precios de la base y saca lo que ya no se puede vender.
  Future<void> refrescarPrecios() async {
    final actual = state;
    if (actual.cantidades.isEmpty) return;
    try {
      final vivos = await _productosVendibles();
      final nueva = state.copia();
      var cambio = false;
      for (final id in state.cantidades.keys.toList()) {
        final prod = vivos[id];
        if (prod == null || prod.precioVenta == null) {
          nueva.cantidades.remove(id);
          nueva.vistos.remove(id);
          cambio = true;
        } else {
          if (nueva.vistos[id]?.precioVenta != prod.precioVenta) cambio = true;
          nueva.vistos[id] = prod;
        }
      }
      if (cambio) {
        state = nueva;
        _guardar();
      }
    } catch (_) {}
  }

  void _cambiar(void Function(VentaEnCurso v) f, {bool guardar = true}) {
    final nueva = state.copia();
    f(nueva);
    state = nueva;
    if (guardar) _guardar();
  }

  /// Pone al día los precios de lo que ya está en la venta con lo que ven las pantallas.
  void recordar(Iterable<ProductoVista> lista) {
    final enVenta = [
      for (final p in lista)
        if (state.cantidades.containsKey(p.id)) p,
    ];
    if (enVenta.isEmpty) return;
    _cambiar((v) {
      for (final p in enVenta) {
        v.vistos[p.id] = p;
      }
    }, guardar: false);
  }

  void sumar(ProductoVista p) {
    if (p.precioVenta == null) return;
    _cambiar((v) {
      v.vistos[p.id] = p;
      v.cantidades.update(p.id, (n) => n + 1, ifAbsent: () => 1);
    });
  }

  void restar(String id) {
    _cambiar((v) {
      final n = (v.cantidades[id] ?? 0) - 1;
      if (n <= 0) {
        v.cantidades.remove(id);
      } else {
        v.cantidades[id] = n;
      }
    });
  }

  void quitar(String id) => _cambiar((v) => v.cantidades.remove(id));

  void agregarSuelto(int centavos) =>
      _cambiar((v) => v.montosSueltos.add(centavos));

  void quitarSuelto(int i) => _cambiar((v) {
    if (i >= 0 && i < v.montosSueltos.length) v.montosSueltos.removeAt(i);
  });

  /// Vacía la venta y el archivo. Se llama al cobrar, fiar, anotar para la casa o con «Vaciar».
  void vaciar() {
    state = VentaEnCurso(); // id nuevo: la próxima es otra venta
    _guardar();
  }

  /// Devuelve lo de una venta anulada, si no empezó otra.
  bool restaurar(
    Map<String, int> cantidades,
    List<int> sueltos,
    Iterable<ProductoVista> productos,
  ) {
    if (!state.vacia) return false;
    _cambiar((v) {
      for (final p in productos) {
        v.vistos[p.id] = p;
      }
      v.cantidades.addAll(cantidades);
      v.montosSueltos.addAll(sueltos);
    });
    return true;
  }

  void _guardar() {
    final v = state;
    final String? texto = v.vacia
        ? null
        : jsonEncode({
            'version': 1,
            'grupo': v.grupo,
            'cantidades': v.cantidades,
            'sueltos': v.montosSueltos,
          });
    final almacen = ref.read(almacenVentaProvider);
    // Una escritura detrás de la otra: la última es la que queda.
    _escritura = _escritura.then((_) async {
      try {
        final ok = await almacen.escribir(texto);
        if (!ok) ref.read(avisoVentaProvider.notifier).noPudeGuardar();
      } catch (_) {
        ref.read(avisoVentaProvider.notifier).noPudeGuardar();
      }
    });
  }

  /// Para pruebas y para esperar que lo guardado ya esté en el archivo.
  Future<void> guardado() => _escritura;
}
