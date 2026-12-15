import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

/// «Caja de hoy»: cuánto vendió, cobró y gastó, cuánto queda, y lo anotado hoy (con «Anular»).
class PantallaCajaHoy extends ConsumerWidget {
  const PantallaCajaHoy({super.key});

  static String _titulo(MovimientoVista m) {
    final que = switch (m.tipo) {
      'venta' => 'Venta',
      'fiado' => 'Fiado${m.cuenta != null ? ' a ${m.cuenta}' : ''}',
      'consumo_propio' => 'Para mí',
      'cobro' => 'Me pagó${m.cuenta != null ? ' ${m.cuenta}' : ''}',
      'compra' => 'Compra',
      'gasto' => 'Gasto',
      _ => m.tipo,
    };
    final detalle = m.producto != null
        ? ' · ${m.cantidad ?? ''} ${m.producto}'
        : '';
    return '$que$detalle';
  }

  Future<void> _anular(
    BuildContext context,
    WidgetRef ref,
    MovimientoVista m,
  ) async {
    final motivo = await pedirTexto(
      context,
      '¿Por qué se anula?',
      'Anular: ${_titulo(m)}',
    );
    if (motivo == null) return;
    try {
      await ref.read(libroProvider).anular(m.id, motivo);
      refrescarTodo(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Anulado (queda en el historial)',
              style: TextStyle(fontSize: 20),
            ),
          ),
        );
      }
    } on ReglaRota catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.mensaje, style: const TextStyle(fontSize: 20)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumen = ref.watch(resumenHoyProvider);
    final movimientos = ref.watch(movimientosHoyProvider);
    final estilo = Theme.of(context).textTheme;
    Widget fila(String texto, int centavos, {bool fuerte = false, Key? key}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  texto,
                  style: fuerte ? estilo.titleLarge : estilo.bodyLarge,
                ),
              ),
              Text(
                textoDesdeCentavos(centavos),
                key: key,
                style: fuerte ? estilo.titleLarge : estilo.bodyLarge,
              ),
            ],
          ),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Caja de hoy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          resumen.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
            data: (r) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    fila('Vendí hoy', r.ventas, key: const Key('ventas')),
                    fila('Me pagaron (fiado)', r.cobros),
                    fila('Gasté / compré', r.compras + r.gastos),
                    const Divider(),
                    fila(
                      'Me queda en caja',
                      r.caja,
                      fuerte: true,
                      key: const Key('caja'),
                    ),
                    if (r.fiado > 0) fila('Fiado hoy (no es caja)', r.fiado),
                    if (r.consumoPropio > 0)
                      fila('Para mí hoy', r.consumoPropio),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Lo que anoté hoy', style: estilo.titleMedium),
          movimientos.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
            data: (lista) => lista.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Nada todavía.',
                      style: TextStyle(fontSize: 20),
                    ),
                  )
                : Column(
                    children: [
                      for (final m in lista)
                        ListTile(
                          title: Text(
                            _titulo(m),
                            style: TextStyle(
                              fontSize: 20,
                              decoration: m.anulado
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: m.anulado ? const Text('anulado') : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                textoDesdeCentavos(m.montoCentavos),
                                style: const TextStyle(fontSize: 20),
                              ),
                              if (!m.anulado)
                                IconButton(
                                  tooltip: 'Anular',
                                  iconSize: 32,
                                  icon: const Icon(Icons.undo),
                                  onPressed: () => _anular(context, ref, m),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
