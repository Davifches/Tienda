import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../datos/fotos.dart';
import '../proveedores.dart';
import 'estilo.dart';

/// Foto del producto. Orden: la que sacó la abuela (archivo en el teléfono) →
/// la del catálogo (dentro de la app, por código de origen) → el dibujo de su estante.
/// Nunca un hueco vacío. Si ella quitó la foto, va el dibujo, en todas las pantallas.
class FotoProducto extends StatelessWidget {
  const FotoProducto({
    super.key,
    this.fotoRuta,
    this.codigoOrigen,
    this.estante,
    this.lado = 120,
  });

  final String? fotoRuta;
  final String? codigoOrigen;
  final String? estante;
  final double lado;

  /// Sube cuando se reemplaza un archivo de foto (se llama igual): obliga a leerlo de nuevo.
  static var version = 0;

  @override
  Widget build(BuildContext context) {
    // Suelta (sin app alrededor, como en una prueba de la pieza) no hay nada quitado.
    final hayApp =
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
        null;
    if (!hayApp) return _dibujar(FotosOcultas.ninguna);
    return Consumer(
      builder: (context, ref, _) => _dibujar(
        ref.watch(fotosOcultasProvider).value ?? FotosOcultas.ninguna,
      ),
    );
  }

  Widget _dibujar(FotosOcultas ocultas) {
    Widget dibujo() => Container(
      width: lado,
      height: lado,
      color: Colors.white,
      child: Icon(
        Estilo.iconoDeEstante(estante),
        size: lado * 0.55,
        color: Estilo.azul,
      ),
    );

    Widget catalogo() {
      if (codigoOrigen == null || ocultas.codigos.contains(codigoOrigen)) {
        return dibujo();
      }
      return Image.asset(
        'assets/catalogo/fotos/$codigoOrigen.webp',
        width: lado,
        height: lado,
        fit: BoxFit.contain,
        cacheWidth: (lado * 2)
            .round(), // se lee achicada: 340 fotos en una lista
        errorBuilder: (_, _, _) => dibujo(), // sin foto en el catálogo
      );
    }

    final propia = ocultas.rutas.contains(fotoRuta) ? null : fotoRuta;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: lado,
        height: lado,
        child: propia == null
            ? catalogo()
            : Image.file(
                File(propia),
                key: version == 0 ? null : ValueKey(version),
                width: lado,
                height: lado,
                fit: BoxFit.cover,
                cacheWidth: (lado * 2).round(),
                errorBuilder: (_, _, _) =>
                    catalogo(), // archivo perdido: se cae al catálogo
              ),
      ),
    );
  }
}
