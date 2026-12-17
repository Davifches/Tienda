import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'datos/catalogo_inicial.dart';
import 'ui/copia.dart';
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

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> {
  late final AppLifecycleListener _alVolver;

  @override
  void initState() {
    super.initState();
    // La app puede quedar abierta días: al volver a ella también se hace la copia del día.
    _alVolver = AppLifecycleListener(onResume: _tareas);
    WidgetsBinding.instance.addPostFrameCallback((_) => _tareas());
  }

  /// Después del primer dibujo y del catálogo: el inicio no espera nada de esto.
  Future<void> _tareas() async {
    await ref.read(catalogoInicialProvider.future);
    if (mounted) await tareasAlAbrir(ref);
  }

  @override
  void dispose() {
    _alVolver.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final carga = ref.watch(catalogoInicialProvider);
    return MaterialApp(
      builder: (context, hijo) => Column(
        children: [
          // La letra de la app ya es grande: crece hasta 150 % y nada se sale de la pantalla.
          Expanded(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.5,
              child: hijo ?? const SizedBox(),
            ),
          ),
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
