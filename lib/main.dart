import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'datos/catalogo_inicial.dart';
import 'ui/inicio.dart';
import 'ui/proveedores.dart';
import 'ui/tema.dart';

void main() {
  runApp(const ProviderScope(child: MainApp()));
}

/// Carga el catálogo que viene dentro de la app (si lo trae). Si algo falla, la app abre igual.
final catalogoInicialProvider = FutureProvider<void>((ref) async {
  try {
    await cargarCatalogoInicial(ref.read(baseDatosProvider));
  } catch (_) {
    // Sin catálogo o con un archivo roto: se sigue con lo que ya hay.
  }
});

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carga = ref.watch(catalogoInicialProvider);
    return MaterialApp(
      builder: (context, hijo) => Column(
        children: [
          Expanded(child: hijo ?? const SizedBox()),
          if (carga.isLoading)
            const Material(
              color: Color(0xFFFFD21F),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Preparando los productos…',
                    style: TextStyle(fontSize: 20, color: Color(0xFF111111)),
                  ),
                ),
              ),
            ),
        ],
      ),
      title: 'Mi tienda',
      debugShowCheckedModeBanner: false,
      theme: temaTienda(),
      home: const PantallaInicio(),
    );
  }
}
