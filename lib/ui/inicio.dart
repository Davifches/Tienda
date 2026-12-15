import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../datos/respaldo.dart';
import 'caja_hoy.dart';
import 'fiado.dart';
import 'productos.dart';
import 'restaurar.dart';
import 'proveedores.dart';
import 'vender.dart';

/// Inicio: dos botones grandes y «Guardar respaldo». Nada escondido en menús.
class PantallaInicio extends ConsumerWidget {
  const PantallaInicio({super.key});

  Future<void> _respaldar(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final carpeta = await getApplicationDocumentsDirectory();
      final archivo = await exportarRespaldo(
        ref.read(baseDatosProvider),
        carpeta,
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(archivo.path)],
          text: 'Respaldo de la tienda',
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo guardar el respaldo: $e',
            style: const TextStyle(fontSize: 20),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget boton(
      String texto,
      IconData icono,
      VoidCallback alTocar, {
      Key? key,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        height: 96,
        child: FilledButton.icon(
          key: key,
          onPressed: alTocar,
          icon: Icon(icono, size: 40),
          label: Text(texto, style: const TextStyle(fontSize: 26)),
        ),
      ),
    );
    void ir(Widget p) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => p));
    return Scaffold(
      appBar: AppBar(title: const Text('Mi tienda')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          boton(
            'Vender',
            Icons.point_of_sale,
            () => ir(const PantallaVender()),
            key: const Key('ir_vender'),
          ),
          boton(
            'Caja de hoy',
            Icons.account_balance_wallet,
            () => ir(const PantallaCajaHoy()),
            key: const Key('ir_caja'),
          ),
          boton(
            'Fiado',
            Icons.people,
            () => ir(const PantallaFiado()),
            key: const Key('ir_fiado'),
          ),
          boton(
            'Productos',
            Icons.inventory_2,
            () => ir(const PantallaProductos()),
            key: const Key('ir_productos'),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _respaldar(context, ref),
            icon: const Icon(Icons.save_alt, size: 32),
            label: const Text(
              'Guardar respaldo',
              style: TextStyle(fontSize: 22),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('ir_restaurar'),
            onPressed: () => ir(const PantallaRestaurar()),
            icon: const Icon(Icons.restore, size: 32),
            label: const Text(
              'Restaurar respaldo',
              style: TextStyle(fontSize: 22),
            ),
          ),
        ],
      ),
    );
  }
}
