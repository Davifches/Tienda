import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/respaldo.dart';
import 'proveedores.dart';

/// «Restaurar respaldo»: lista los respaldos guardados en este teléfono; al elegir uno
/// y confirmar, reemplaza las cuentas de este teléfono por las del respaldo.
// TODO(respaldo): elegir un archivo de afuera (WhatsApp, memoria) cuando se decida el paquete.
class PantallaRestaurar extends ConsumerWidget {
  const PantallaRestaurar({super.key});

  static String _nombre(File f) {
    // tienda-respaldo-2026-12-15_203005.sqlite → 15/12/2026 20:30
    final m = RegExp(r'(\d{4})-(\d{2})-(\d{2})_(\d{2})(\d{2})\d{2}')
        .firstMatch(f.uri.pathSegments.last);
    if (m == null) return f.uri.pathSegments.last;
    return '${m[3]}/${m[2]}/${m[1]}  ${m[4]}:${m[5]}';
  }

  Future<void> _elegir(BuildContext context, WidgetRef ref, File f) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Respaldo del ${_nombre(f)}'),
        content: const Text(
          'Esto reemplaza las cuentas de este teléfono por las del respaldo.',
          style: TextStyle(fontSize: 20),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No, cancelar'),
          ),
          FilledButton(
            key: const Key('confirmar_restaurar'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, restaurar'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final destino = await ref.read(archivoBaseProvider.future);
      await restaurarRespaldo(ref.read(baseDatosProvider), f, destino);
      // Se vuelve a abrir la base y todas las pantallas leen de nuevo.
      ref.invalidate(baseDatosProvider);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Listo: respaldo restaurado',
            style: TextStyle(fontSize: 20),
          ),
        ),
      );
    } on RespaldoInvalido catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.mensaje, style: const TextStyle(fontSize: 20)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carpeta = ref.watch(carpetaRespaldosProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Restaurar respaldo')),
      body: carpeta.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (dir) => FutureBuilder(
          future: listarRespaldos(dir),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final lista = snap.data!;
            if (lista.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No hay respaldos guardados en este teléfono.',
                    style: TextStyle(fontSize: 22),
                  ),
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final f in lista)
                  Card(
                    child: ListTile(
                      minVerticalPadding: 16,
                      leading: const Icon(Icons.restore, size: 36),
                      title: Text(
                        _nombre(f),
                        style: const TextStyle(fontSize: 22),
                      ),
                      onTap: () => _elegir(context, ref, f),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
