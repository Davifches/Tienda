import 'package:material_ui/material_ui.dart';

import 'monto.dart';
import 'piezas/estilo.dart';

/// Los 10 estantes. Al tocar uno, vuelve con su nombre.
class PantallaEstantes extends StatelessWidget {
  const PantallaEstantes({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const EncabezadoPantalla(titulo: 'Estantes'),
          Expanded(
            child: GrillaEstantes(alElegir: (n) => Navigator.pop(context, n)),
          ),
        ],
      ),
    );
  }
}

class GrillaEstantes extends StatelessWidget {
  const GrillaEstantes({super.key, required this.alElegir});

  final ValueChanged<String> alElegir;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 200,
      ),
      itemCount: Estilo.estantes.length,
      itemBuilder: (_, i) {
        final nombre = Estilo.estantes[i];
        return _BotonEstante(nombre: nombre, onPressed: () => alElegir(nombre));
      },
    );
  }
}

class _BotonEstante extends StatelessWidget {
  const _BotonEstante({required this.nombre, required this.onPressed});

  final String nombre;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key('estante_$nombre'),
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Estilo.iconoDeEstante(nombre), size: 48, color: Estilo.azul),
              const Spacer(),
              Text(
                nombre,
                maxLines: 3,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Estilo.azul,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
