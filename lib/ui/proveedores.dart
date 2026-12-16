import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../datos/base_datos.dart';
import '../datos/estadisticas.dart';
import '../datos/fotos.dart';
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

/// Carpeta donde se guardan los respaldos. En los tests se reemplaza por una temporal.
final carpetaRespaldosProvider = FutureProvider<Directory>(
  (ref) => getApplicationDocumentsDirectory(),
);

/// Archivo de la base del teléfono (el que usa `driftDatabase(name: 'tienda')`).
final archivoBaseProvider = FutureProvider<File>((ref) async {
  final c = await ref.watch(carpetaRespaldosProvider.future);
  return File('${c.path}${Platform.pathSeparator}tienda.sqlite');
});

final libroProvider = Provider<Libro>(
  (ref) => Libro(ref.watch(baseDatosProvider), reloj: ref.watch(relojProvider)),
);

/// Lo decidido sobre las fotos («Repasar fotos» y «La foto está mal»).
final fotosProvider = Provider<Fotos>(
  (ref) => Fotos(ref.watch(libroProvider), reloj: ref.watch(relojProvider)),
);

/// Fotos quitadas: `FotoProducto` muestra el dibujo del estante en su lugar.
final fotosOcultasProvider = FutureProvider<FotosOcultas>(
  (ref) => ref.watch(fotosProvider).ocultas(),
  retry: (_, _) => null,
);

/// Historial, «Cómo va», «Qué comprar», anillo y «Contar 5» (solo lectura).
final estadisticasProvider = Provider<Estadisticas>(
  (ref) => Estadisticas(ref.watch(libroProvider), reloj: ref.watch(relojProvider)),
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

/// Clientes con su saldo, del que más debe al que menos.
final saldosClientesProvider = FutureProvider<List<SaldoCuenta>>(
  (ref) => ref.watch(libroProvider).saldosClientes(),
);

/// Lo que la abuela sacó para la casa (NULL si todavía nada).
final saldoPropioProvider = FutureProvider<SaldoCuenta?>(
  (ref) => ref.watch(libroProvider).saldoPropio(),
);

/// Después de anotar algo, se vuelven a leer las pantallas.
void refrescarTodo(WidgetRef ref) {
  ref.invalidate(productosVentaProvider);
  ref.invalidate(fotosOcultasProvider);
  ref.invalidate(resumenHoyProvider);
  ref.invalidate(movimientosHoyProvider);
  ref.invalidate(saldosClientesProvider);
  ref.invalidate(saldoPropioProvider);
}
