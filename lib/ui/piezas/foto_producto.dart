import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'estilo.dart';

/// Foto del producto. Orden: la que sacó la abuela (archivo en el teléfono) →
/// la del catálogo (dentro de la app, por código de origen) → el dibujo de su estante.
/// Nunca un hueco vacío.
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

  @override
  Widget build(BuildContext context) {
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
      if (codigoOrigen == null) return dibujo();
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

    final propia = fotoRuta;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: lado,
        height: lado,
        child: propia == null
            ? catalogo()
            : Image.file(
                File(propia),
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
