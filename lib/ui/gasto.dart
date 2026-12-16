import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import 'fiado_piezas.dart';
import 'monto.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

const motivosGasto = ['Luz', 'Agua', 'Transporte', 'Bolsas', 'Otro'];

/// «Gasté»: teclado grande y un motivo. Devuelve el motivo anotado.
class PantallaGasto extends ConsumerStatefulWidget {
  const PantallaGasto({super.key});

  @override
  ConsumerState<PantallaGasto> createState() => _PantallaGastoState();
}

class _PantallaGastoState extends ConsumerState<PantallaGasto> {
  int? _centavos;
  bool _ocupado = false;
  var _salir = false;

  bool get _escrito => _centavos != null;

  Future<void> _alVolver() async {
    if (_salir) return;
    if (_escrito && !await confirmarSalir(context)) return;
    if (!mounted) return;
    _cerrar();
  }

  void _cerrar([String? nota]) {
    if (_salir) return;
    setState(() => _salir = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(nota);
    });
  }

  Future<void> _anotar(String motivo) async {
    if (_ocupado) return;
    var nota = motivo;
    if (motivo == 'Otro') {
      final escrito = await pedirTexto(context, '¿Qué fue?', 'Otro gasto');
      if (escrito == null || escrito.trim().isEmpty) return;
      nota = escrito.trim();
    }
    final c = _centavos;
    if (c == null || c <= 0) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Poné cuánto es.', style: TextStyle(fontSize: 20)),
        ),
      );
      return;
    }
    setState(() => _ocupado = true);
    try {
      await ref.read(libroProvider).registrarGasto(c, nota: nota);
      refrescarTodo(ref);
      if (mounted) _cerrar(nota);
    } on ReglaRota catch (e) {
      if (!mounted) return;
      setState(() => _ocupado = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.mensaje, style: const TextStyle(fontSize: 20)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _salir || !_escrito,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _alVolver();
      },
      child: Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const EncabezadoPantalla(titulo: 'Gasté'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 12),
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Luz, bolsas, pasaje',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: Estilo.textoOscuro),
                  ),
                ),
                TecladoEnPantalla(
                  alCambiar: (c) => setState(() => _centavos = c),
                ),
                const SizedBox(height: 8),
                for (final m in motivosGasto)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: OutlinedButton(
                      key: Key('motivo_$m'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Estilo.azul,
                        minimumSize: const Size.fromHeight(Estilo.botonAlto),
                        side: const BorderSide(color: Estilo.azul, width: 2),
                        textStyle: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _ocupado ? null : () => _anotar(m),
                      child: Text(m),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
