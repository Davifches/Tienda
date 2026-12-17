import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../datos/libro.dart';
import '../contar_caja.dart';
import '../proveedores.dart';
import 'estilo.dart';

/// El paso de la caja que toca ahora. No frena una venta.
/// «Abrir la caja» si todavía no abrió. «Cerrar la caja» desde las 18:00
/// (aunque se haya olvidado de abrir). Nada si ya cerró.
class TarjetaPasoCaja extends ConsumerStatefulWidget {
  const TarjetaPasoCaja({super.key, this.alVolver});

  final VoidCallback? alVolver;

  @override
  ConsumerState<TarjetaPasoCaja> createState() => _TarjetaPasoCajaState();
}

class _TarjetaPasoCajaState extends ConsumerState<TarjetaPasoCaja> {
  MomentoCaja? _momento;
  var _ocupado = false;
  var _listo = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final estado = await ref.read(libroProvider).cajaDelDia();
      final hora = DateTime.fromMillisecondsSinceEpoch(
        ref.read(relojProvider)(),
      ).hour;
      if (!mounted) return;
      setState(() {
        // De noche, si se olvidó de abrir, igual le toca cerrar. La primera vez de todas, abrir.
        _momento = estado.cerrada
            ? null
            : hora >= 18 && (estado.tocaCerrar || estado.anterior != null)
            ? MomentoCaja.cerrar
            : estado.tocaAbrir
            ? MomentoCaja.abrir
            : null;
        _listo = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _momento = null;
        _listo = true;
      });
    }
  }

  Future<void> _ir() async {
    final momento = _momento;
    if (_ocupado || momento == null) return;
    _ocupado = true;
    try {
      if (momento == MomentoCaja.abrir) {
        final decision = await decidirApertura(
          context,
          ref.read(libroProvider),
          ref.read(relojProvider)(),
        );
        if (!mounted) return;
        if (decision == DecisionApertura.misma) {
          widget.alVolver?.call();
          await _cargar();
          return;
        }
        if (decision == DecisionApertura.cancelar) return;
      }
      final r = await Navigator.of(context).push<ResultadoConteo>(
        MaterialPageRoute<ResultadoConteo>(
          builder: (_) => PantallaContarCaja(momento: momento),
        ),
      );
      if (r != null) widget.alVolver?.call();
      await _cargar();
    } finally {
      _ocupado = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final momento = _momento;
    if (!_listo || momento == null) return const SizedBox.shrink();
    final texto = momento == MomentoCaja.abrir
        ? 'Abrir la caja'
        : 'Cerrar la caja';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: FilledButton(
        key: const Key('paso_caja'),
        style: botonGrande(Estilo.azul, Colors.white),
        onPressed: _ocupado ? null : _ir,
        child: Text(texto, textAlign: TextAlign.center),
      ),
    );
  }
}
