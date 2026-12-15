import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ui/inicio.dart';
import 'ui/tema.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mi tienda',
      debugShowCheckedModeBanner: false,
      theme: temaTienda(),
      home: const PantallaInicio(),
    );
  }
}
