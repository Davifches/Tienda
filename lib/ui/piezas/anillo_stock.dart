import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../datos/estadisticas.dart';
import 'estilo.dart';

/// Cuánto queda, como el anillo de la batería: el número al medio y el arco alrededor.
/// Rojo con 25 % o menos. Sin contar, o si hay que contar de nuevo: punteado y «?», nunca 0.
class AnilloStock extends StatelessWidget {
  const AnilloStock(this.nivel, {super.key, this.lado = 76});

  final NivelStock nivel;
  final double lado;

  @override
  Widget build(BuildContext context) {
    final texto = nivel.conocido ? '${nivel.queda}' : '?';
    final grosor = lado / 8;
    return Semantics(
      label: nivel.contarDeNuevo
          ? 'Contá de nuevo'
          : !nivel.conocido
          ? 'Sin contar'
          : nivel.poco
          ? 'Quedan $texto, queda poco'
          : 'Quedan $texto',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: lado,
        child: CustomPaint(
          painter: PintorAnillo(
            fraccion: nivel.conocido ? nivel.fraccion : null,
            color: nivel.poco ? Estilo.deuda : Estilo.azul,
          ),
          child: Padding(
            padding: EdgeInsets.all(grosor + 4),
            // Con la letra grande o con cuatro cifras se achica el número, no se corta.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                texto,
                style: TextStyle(
                  fontSize: lado * 0.4,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  color: nivel.conocido ? Estilo.textoOscuro : _gris,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _gris = Color(0xFF4A5068);

/// Dibuja el anillo. [fraccion] NULL = punteado (no se sabe cuánto queda).
class PintorAnillo extends CustomPainter {
  const PintorAnillo({required this.fraccion, required this.color});

  final double? fraccion;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final grosor = size.shortestSide / 8;
    final trazo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;
    final circulo = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - grosor) / 2,
    );
    final f = fraccion;
    if (f == null) {
      trazo
        ..color = _gris
        ..strokeWidth = grosor / 2;
      const rayas = 14;
      const paso = 2 * pi / rayas;
      for (var i = 0; i < rayas; i++) {
        canvas.drawArc(circulo, i * paso, paso * 0.5, false, trazo);
      }
      return;
    }
    canvas.drawArc(
      circulo,
      0,
      2 * pi,
      false,
      trazo..color = const Color(0xFFC9D0E4),
    );
    if (f <= 0) return;
    canvas.drawArc(
      circulo,
      -pi / 2,
      2 * pi * f,
      false,
      trazo
        ..color = color
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(PintorAnillo anterior) =>
      anterior.fraccion != fraccion || anterior.color != color;
}
