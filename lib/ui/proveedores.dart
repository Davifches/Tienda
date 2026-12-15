import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../datos/base_datos.dart';
import '../datos/libro.dart';

/// Hora actual en ms. En los tests se reemplaza por una fija.
final relojProvider = Provider<int Function()>(
  (ref) =>
      () => DateTime.now().millisecondsSinceEpoch,
);

/// La base del teléfono. En los tests se reemplaza por una en memoria.
final baseDatosProvider = Provider<BaseDatos>((ref) {
  final db = BaseDatos();
  ref.onDispose(db.close);
  return db;
});

final libroProvider = Provider<Libro>(
  (ref) => Libro(ref.watch(baseDatosProvider), reloj: ref.watch(relojProvider)),
);

/// Inicio y fin (excluido) del día de hoy, en hora del teléfono.
(int, int) rangoDeHoy(int ahoraMs) {
  final a = DateTime.fromMillisecondsSinceEpoch(ahoraMs);
  final inicio = DateTime(a.year, a.month, a.day);
  final fin = DateTime(a.year, a.month, a.day + 1);
  return (inicio.millisecondsSinceEpoch, fin.millisecondsSinceEpoch);
}

/// Productos que se pueden vender (activos y pendientes de verificar).
final productosVentaProvider = FutureProvider<List<ProductoVista>>(
  (ref) => ref
      .watch(libroProvider)
      .buscarProductos(
        '',
        estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
      ),
);

final resumenHoyProvider = FutureProvider<Resumen>((ref) {
  final (desde, hasta) = rangoDeHoy(ref.watch(relojProvider)());
  return ref.watch(libroProvider).resumenEntre(desde, hasta);
});

final movimientosHoyProvider = FutureProvider<List<MovimientoVista>>((ref) {
  final (desde, hasta) = rangoDeHoy(ref.watch(relojProvider)());
  return ref.watch(libroProvider).movimientosEntre(desde, hasta);
});

/// Después de anotar algo, se vuelven a leer las pantallas.
void refrescarTodo(WidgetRef ref) {
  ref.invalidate(productosVentaProvider);
  ref.invalidate(resumenHoyProvider);
  ref.invalidate(movimientosHoyProvider);
}
