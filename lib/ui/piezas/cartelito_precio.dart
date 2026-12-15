import 'package:material_ui/material_ui.dart';

import '../../dinero/dinero.dart';
import 'estilo.dart';

/// El precio como cartelito: amarillo lleno = lo confirmó la abuela;
/// blanco con borde punteado = falta confirmar. Sin precio: «Poner precio».
/// Se entiende sin el color: el texto lo dice.
class CartelitoPrecio extends StatelessWidget {
  const CartelitoPrecio({
    super.key,
    required this.centavos,
    required this.confirmado,
    this.tamano = 24,
  });

  final int? centavos;
  final bool confirmado;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final sinPrecio = centavos == null;
    final lleno = confirmado && !sinPrecio;
    final texto = sinPrecio ? 'Poner precio' : textoDesdeCentavos(centavos!);
    final aviso = sinPrecio
        ? null
        : (confirmado ? 'confirmado' : 'falta confirmar');
    return Semantics(
      label: sinPrecio
          ? 'Sin precio. Tocá para poner precio'
          : '$texto, ${aviso!}',
      child: CustomPaint(
        painter: lleno ? null : _BordePunteado(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: lleno ? Estilo.cartelito : Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                texto,
                style: TextStyle(
                  fontSize: tamano,
                  fontWeight: FontWeight.bold,
                  color: Estilo.textoOscuro,
                ),
              ),
              if (aviso != null)
                Text(
                  aviso,
                  style: const TextStyle(
                    fontSize: Estilo.textoMinimo,
                    color: Estilo.textoOscuro,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BordePunteado extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = Estilo.azul
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final marco = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(8),
    );
    final camino = Path()..addRRect(marco);
    for (final tramo in camino.computeMetrics()) {
      var d = 0.0;
      while (d < tramo.length) {
        canvas.drawPath(tramo.extractPath(d, d + 6), pincel);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter viejo) => false;
}
