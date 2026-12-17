import 'package:material_ui/material_ui.dart';

import '../../dinero/cajon.dart';
import '../../dinero/dinero.dart';
import 'estilo.dart';

/// «Bs 32» si es entero; «Bs 4,35» si no. Nunca un double.
String textoBs(int centavos) {
  if (centavos < 0) return '-${textoBs(-centavos)}';
  if (centavos % 100 == 0) return 'Bs ${centavos ~/ 100}';
  return textoDesdeCentavos(centavos);
}

/// NULL = no hace falta avisar. Primero la caja baja; si no, el cambio corto.
String? avisoDeCaja(int? esperada, Cajon? cajon) {
  if (esperada != null && esperada < cajaBajaCentavos) {
    return 'Queda poca plata en la caja: ${textoBs(esperada)}.';
  }
  if (cajon != null && cajon.cambio < pocoCambioCentavos) {
    return 'Te queda poco cambio: ${textoBs(cajon.cambio)} '
        'en monedas y billetes de 10. Conseguí cambio.';
  }
  return null;
}

/// Cartel amarillo. El ícono y las palabras dicen lo mismo: no es solo el color.
class AvisoCaja extends StatelessWidget {
  const AvisoCaja({super.key, required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: texto,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Estilo.cartelito,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Estilo.textoOscuro, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Estilo.textoOscuro,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    texto,
                    style: const TextStyle(
                      color: Estilo.textoOscuro,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
