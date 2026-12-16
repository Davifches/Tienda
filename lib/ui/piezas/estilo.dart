import 'package:material_ui/material_ui.dart';

/// Alto que crece con la letra del teléfono. [base] es el mínimo con la letra normal.
double altoConLetra(BuildContext context, double base) {
  final escala = MediaQuery.textScalerOf(context).scale(1);
  return base * (escala < 1 ? 1 : escala);
}

/// Botón grande de las pantallas: relleno, letra fuerte, de 64 de alto o más.
ButtonStyle botonGrande(Color fondo, Color tinta, {double letra = 24}) =>
    FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(64),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      backgroundColor: fondo,
      foregroundColor: tinta,
      textStyle: TextStyle(fontSize: letra, fontWeight: FontWeight.w800),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

/// Colores y medidas de la beta 2 (Plan de la beta 2). Texto mínimo 18, botones de 60 o más,
/// contraste 4,5:1 o más, y nada se entiende solo por el color.
class Estilo {
  static const azul = Color(0xFF1F2A7A); // azul de lapicero
  static const fondo = Color(0xFFE9EDF7);
  static const cartelito = Color(0xFFFFD21F);
  static const cobrar = Color(0xFF0B6B3C);
  static const deuda = Color(0xFFB3241C);
  static const textoOscuro = Color(0xFF111111);

  static const textoMinimo = 18.0;
  static const botonAlto = 60.0;

  /// Los 10 estantes, en el orden en que se muestran.
  static const estantes = [
    'Bebidas',
    'Salsas y condimentos',
    'Abarrotes',
    'Golosinas',
    'Limpieza',
    'Higiene',
    'Otros',
    'Helados',
    'Licores y cigarros',
    'Lácteos y carnes',
  ];

  /// Un dibujo simple (icono) para cada estante: se usa cuando el producto no tiene foto.
  static IconData iconoDeEstante(String? estante) => switch (estante) {
    'Bebidas' => Icons.local_drink,
    'Salsas y condimentos' => Icons.soup_kitchen,
    'Abarrotes' => Icons.shopping_basket,
    'Golosinas' => Icons.cookie,
    'Limpieza' => Icons.cleaning_services,
    'Higiene' => Icons.soap,
    'Helados' => Icons.icecream,
    'Licores y cigarros' => Icons.liquor,
    'Lácteos y carnes' => Icons.egg_alt,
    _ => Icons.sell,
  };
}
