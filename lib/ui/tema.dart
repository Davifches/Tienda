import 'package:material_ui/material_ui.dart';

/// Letra algo grande (sin exagerar) y botones grandes: pantallas para la abuela.
ThemeData temaTienda() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
    useMaterial3: true,
  );
  final t = base.textTheme;
  return base.copyWith(
    textTheme: t.copyWith(
      bodyLarge: t.bodyLarge?.copyWith(fontSize: 20),
      bodyMedium: t.bodyMedium?.copyWith(fontSize: 18),
      titleLarge: t.titleLarge?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      titleMedium: t.titleMedium?.copyWith(fontSize: 20),
      labelLarge: t.labelLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 64)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(60, 60)),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      floatingLabelStyle: TextStyle(fontSize: 18),
      labelStyle: TextStyle(fontSize: 18),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(64, 64)),
    ),
  );
}
