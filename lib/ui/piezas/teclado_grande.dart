import 'package:material_ui/material_ui.dart';

import '../../dinero/dinero.dart';
import 'estilo.dart';

/// Teclado propio y grande para escribir un monto (precio o pago). Sin teclado del sistema.
/// Muestra lo escrito en bolivianos y avisa por [alCambiar] con los centavos (o null si está vacío).
class TecladoGrande extends StatefulWidget {
  const TecladoGrande({super.key, required this.alCambiar, this.inicial});

  final ValueChanged<int?> alCambiar;
  final int? inicial;

  @override
  State<TecladoGrande> createState() => _TecladoGrandeState();
}

class _TecladoGrandeState extends State<TecladoGrande> {
  late String _texto = widget.inicial == null
      ? ''
      : textoDesdeCentavos(widget.inicial!).substring(3);

  void _tocar(String t) {
    var nuevo = _texto;
    if (t == 'borrar') {
      nuevo = _texto.isEmpty ? '' : _texto.substring(0, _texto.length - 1);
    } else if (t == ',') {
      if (_texto.contains(',')) return;
      nuevo = _texto.isEmpty ? '0,' : '$_texto,';
    } else {
      final partes = _texto.split(',');
      if (partes.length > 1 && partes[1].length >= 2) {
        return; // máximo 2 decimales
      }
      if (partes[0].length >= 7) return;
      nuevo = _texto + t;
    }
    setState(() => _texto = nuevo);
    widget.alCambiar(_centavos());
  }

  int? _centavos() {
    if (_texto.isEmpty) return null;
    try {
      return centavosDesdeTexto(_texto);
    } on MontoInvalido {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget tecla(String t, {String? etiqueta}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FilledButton.tonal(
          key: Key('tecla_$t'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 72),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: () => _tocar(t),
          child: Text(
            etiqueta ?? t,
            textAlign: TextAlign.center,
            style: TextStyle(
              // «⌫ Borrar» cae en dos líneas y va más chico que los números (nunca bajo 18).
              fontSize: etiqueta == null ? 32 : 20,
              height: etiqueta == null ? null : 1.1,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
    Widget fila(List<String> ts) =>
        Row(children: [for (final t in ts) tecla(t)]);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: Text(
            'Bs ${_texto.isEmpty ? '0' : _texto}',
            key: const Key('monto_escrito'),
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Estilo.azul,
            ),
          ),
        ),
        fila(['1', '2', '3']),
        fila(['4', '5', '6']),
        fila(['7', '8', '9']),
        Row(
          children: [
            tecla(','),
            tecla('0'),
            tecla('borrar', etiqueta: '⌫\nBorrar'),
          ],
        ),
      ],
    );
  }
}
