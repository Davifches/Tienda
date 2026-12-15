import 'package:material_ui/material_ui.dart';

import '../dinero/dinero.dart';
import 'piezas/estilo.dart';
import 'piezas/teclado_grande.dart';

/// Teclado grande de la pieza, achicado solo si la tecla «⌫ Borrar» no entra.
/// La pieza usa 32 px y un rótulo largo: en 360 dp al 130 % se corta. No se toca la pieza.
class TecladoEnPantalla extends StatelessWidget {
  const TecladoEnPantalla({super.key, required this.alCambiar, this.inicial});

  final ValueChanged<int?> alCambiar;
  final int? inicial;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, caja) {
        final padre = MediaQuery.textScalerOf(context).scale(1);
        final estilo = TextStyle(fontSize: 32 * padre, fontWeight: FontWeight.bold);
        final pintor = TextPainter(
          text: TextSpan(text: '⌫ Borrar', style: estilo),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout();
        final hueco = caja.maxWidth / 3 - 28;
        final escala = hueco >= pintor.width || pintor.width == 0
            ? padre
            : padre * (hueco / pintor.width);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(escala.clamp(0.55, padre)),
          ),
          child: TecladoGrande(alCambiar: alCambiar, inicial: inicial),
        );
      },
    );
  }
}

/// Monto sin producto (caramelos, pan). Al confirmar, vuelve el monto en centavos.
class PantallaMonto extends StatefulWidget {
  const PantallaMonto({super.key});

  @override
  State<PantallaMonto> createState() => _PantallaMontoState();
}

class _PantallaMontoState extends State<PantallaMonto> {
  int? _centavos;

  void _agregar() {
    final c = _centavos;
    if (c == null || c <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Poné cuánto es.', style: TextStyle(fontSize: 20)),
        ),
      );
      return;
    }
    Navigator.pop(context, c);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const _Encabezado('Monto suelto'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 12),
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    '¿Cuánto es?',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: Estilo.textoOscuro),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    'Para caramelos, pan o algo sin cargar',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: Estilo.textoOscuro),
                  ),
                ),
                TecladoEnPantalla(alCambiar: (c) => _centavos = c),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                key: const Key('agregar_suelto'),
                style: FilledButton.styleFrom(
                  backgroundColor: Estilo.cobrar,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(80),
                  textStyle: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _agregar,
                child: const Text('Agregar a la venta'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return EncabezadoPantalla(titulo: titulo);
  }
}

/// Barra de título con volver, sin menú escondido.
class EncabezadoPantalla extends StatelessWidget {
  const EncabezadoPantalla({super.key, required this.titulo, this.accion});

  final String titulo;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            children: [
              if (Navigator.canPop(context))
                IconButton(
                  tooltip: 'Volver',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, size: 34, color: Estilo.azul),
                )
              else
                const SizedBox(width: 12),
              Expanded(
                child: Text(
                  titulo,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: Estilo.azul,
                    height: 1.1,
                  ),
                ),
              ),
              if (accion != null) accion!,
              const SizedBox(width: 4),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pantalla genérica: teclado grande y un botón que devuelve los centavos.
class PantallaEscribirMonto extends StatefulWidget {
  const PantallaEscribirMonto({
    super.key,
    required this.titulo,
    required this.boton,
    this.ayuda,
    this.botonKey = const Key('guardar_monto'),
  });

  final String titulo;
  final String boton;
  final String? ayuda;
  final Key botonKey;

  @override
  State<PantallaEscribirMonto> createState() => _PantallaEscribirMontoState();
}

class _PantallaEscribirMontoState extends State<PantallaEscribirMonto> {
  int? _centavos;

  void _listo() {
    final c = _centavos;
    if (c == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Escribí el monto.', style: TextStyle(fontSize: 20)),
        ),
      );
      return;
    }
    Navigator.pop(context, c);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          EncabezadoPantalla(titulo: widget.titulo),
          if (widget.ayuda != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                widget.ayuda!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, color: Estilo.textoOscuro),
              ),
            ),
          Expanded(
            child: ListView(
              children: [TecladoEnPantalla(alCambiar: (c) => _centavos = c)],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                key: widget.botonKey,
                style: FilledButton.styleFrom(
                  backgroundColor: Estilo.azul,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(Estilo.botonAlto),
                  textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _listo,
                child: Text(widget.boton),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
