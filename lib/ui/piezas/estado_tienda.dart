import 'package:material_ui/material_ui.dart';

import '../../datos/libro.dart';
import 'estilo.dart';

/// Fecha como la lee la abuela: «Jueves 17 de diciembre».
String fechaEntera(DateTime d) {
  const dias = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];
  const meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  return '${dias[d.weekday - 1]} ${d.day} de ${meses[d.month - 1]}';
}

String _hora(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  String dos(int n) => n < 10 ? '0$n' : '$n';
  return '${dos(d.hour)}:${dos(d.minute)}';
}

/// Frase de la franja. [grito] es la de Caja de hoy (mayúsculas).
String fraseEstadoTienda(EstadoCaja estado, {bool grito = false}) {
  if (estado.cerrada) {
    final h = _hora(estado.cierre!.fecha);
    return grito ? 'CERRADO a las $h' : 'Cerrado a las $h';
  }
  if (estado.afueraDesde != null) {
    final h = _hora(estado.afueraDesde!);
    return grito ? 'CERRADO UN RATO desde las $h' : 'Cerrado un rato desde las $h';
  }
  if (estado.apertura != null) {
    final h = _hora(estado.apertura!.fecha);
    return grito ? 'ABIERTO desde las $h' : 'Abierto desde las $h';
  }
  return grito ? 'TODAVÍA NO ABRISTE' : 'Todavía no abriste';
}

(Color, Color) coloresEstadoTienda(EstadoCaja estado) {
  if (estado.cerrada) return (const Color(0xFF3A3A3A), Colors.white);
  if (estado.afueraDesde != null) return (Estilo.cartelito, Estilo.textoOscuro);
  if (estado.apertura != null) return (Estilo.cobrar, Colors.white);
  return (Estilo.cartelito, Estilo.textoOscuro);
}

/// «Abriste 08:10 · Saliste 12:30 · Volviste 15:00 · Cerraste 20:15».
String fraseHorarios(List<MomentoTienda> momentos) {
  String nombre(MomentoTienda m) {
    if (!m.conConteo) return m.abre ? 'Volviste' : 'Saliste';
    return m.abre ? 'Abriste' : 'Cerraste';
  }

  return [
    for (final m in momentos) '${nombre(m)} ${_hora(m.fecha)}',
  ].join(' · ');
}

/// «1 de 50 · 2 de 20 · 2 de 5». NULL si no contó por billete.
String? textoBilletes(Map<int, int> billetes) {
  final partes = <String>[];
  for (final d in denominacionesCentavos) {
    final n = billetes[d] ?? 0;
    if (n <= 0) continue;
    partes.add('$n de ${_corto(d)}');
  }
  if (partes.isEmpty) return null;
  return partes.join(' · ');
}

String _corto(int centavos) {
  if (centavos % 100 == 0) return '${centavos ~/ 100}';
  final bs = centavos ~/ 100;
  final c = (centavos % 100).toString().padLeft(2, '0');
  return '$bs,$c';
}

/// Franja con palabras y color. Se puede tocar. Mide 60 o más, y crece con la letra.
class FranjaEstadoTienda extends StatelessWidget {
  const FranjaEstadoTienda({
    super.key,
    required this.texto,
    required this.fondo,
    required this.tinta,
    this.alTocar,
    this.accion,
    this.alAccion,
    this.claveAccion,
  });

  final String texto;
  final Color fondo;
  final Color tinta;
  final VoidCallback? alTocar;

  /// Un botón dentro de la franja, por ejemplo «Ya volví».
  final String? accion;
  final VoidCallback? alAccion;
  final Key? claveAccion;

  @override
  Widget build(BuildContext context) {
    final alto = altoConLetra(context, Estilo.botonAlto);
    final frase = ConstrainedBox(
      constraints: BoxConstraints(minHeight: alto),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Align(
          alignment: Alignment.center,
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: tinta,
            ),
          ),
        ),
      ),
    );
    final cuerpo = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        alTocar == null ? frase : InkWell(onTap: alTocar, child: frase),
        if (accion != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: FilledButton(
              key: claveAccion,
              style: botonGrande(Estilo.azul, Colors.white, letra: 20),
              onPressed: alAccion,
              child: Text(accion!, textAlign: TextAlign.center),
            ),
          ),
      ],
    );
    return Material(
      color: fondo,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: cuerpo,
    );
  }
}
