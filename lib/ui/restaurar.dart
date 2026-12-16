import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/respaldo.dart';
import 'copia.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';

/// «Restaurar una copia»: las guardadas en este teléfono, o una que llegó de afuera.
/// Antes de reemplazar todo lo anotado muestra de cuándo es la copia y cuánto trae.
class PantallaRestaurar extends ConsumerStatefulWidget {
  const PantallaRestaurar({super.key});

  @override
  ConsumerState<PantallaRestaurar> createState() => _PantallaRestaurarState();
}

String _cuando(DateTime t) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(t.day)}/${dos(t.month)}/${t.year}  ${dos(t.hour)}:${dos(t.minute)}';
}

String _anotaciones(int n) => n == 1 ? '1 anotación' : '$n anotaciones';

String _clase(File f) {
  final n = f.uri.pathSegments.last;
  if (n.startsWith('tienda-auto-')) return 'Se guardó sola';
  if (n.startsWith('tienda-antes-')) return 'Lo que había antes de restaurar';
  return 'La guardaste vos';
}

class _PantallaRestaurarState extends ConsumerState<PantallaRestaurar> {
  var _ocupado = false;

  void _ocupar(bool si) {
    if (mounted) setState(() => _ocupado = si);
  }

  Future<void> _buscar() async {
    final messenger = ScaffoldMessenger.of(context);
    final File? f;
    _ocupar(true); // copiar desde Drive puede tardar
    try {
      f = await ref.read(elegirArchivoProvider)();
    } catch (_) {
      _decir(
        messenger,
        'No pude abrir ese archivo. Probá guardarlo en Descargas.',
      );
      return;
    } finally {
      _ocupar(false);
    }
    if (f != null && mounted) await _elegir(f);
  }

  void _decir(ScaffoldMessengerState m, String texto) => m.showSnackBar(
    SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
  );

  Future<void> _elegir(File f) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final CopiaRevisada copia;
    final int ahora;
    _ocupar(true);
    try {
      final destino = await ref.read(archivoBaseProvider.future);
      final db = ref.read(baseDatosProvider);
      copia = await revisarCopia(f, db, destino);
      ahora = await contarAnotaciones(db);
    } catch (e) {
      _decir(
        messenger,
        e is RespaldoInvalido || e is CopiaFallo
            ? '$e'
            : 'No pude leer esa copia.',
      );
      return;
    } finally {
      _ocupar(false);
    }
    if (!mounted) return;
    final menos = ahora - copia.anotaciones;
    final fecha = copia.fecha;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(
          fecha == null ? 'Copia sin fecha' : 'Copia del ${_cuando(fecha)}',
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'La copia trae ${_anotaciones(copia.anotaciones)}.\n'
              'Ahora tenés ${_anotaciones(ahora)}.',
              style: const TextStyle(fontSize: 22),
            ),
            if (menos > 0) ...[
              const SizedBox(height: 12),
              Text(
                '¡CUIDADO! La copia tiene menos: vas a dejar de ver ${_anotaciones(menos)}.',
                key: const Key('copia_con_menos'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Estilo.deuda,
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Esto reemplaza TODO lo anotado después de esa copia: '
              'ventas, fiados, caja y precios. '
              'Lo de ahora queda guardado, para poder volver atrás.',
              style: TextStyle(fontSize: 20),
            ),
          ],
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
    if (ok != true || !mounted) return;
    _ocupar(true);
    final contenedor = ProviderScope.containerOf(context, listen: false);
    try {
      final destino = await ref.read(archivoBaseProvider.future);
      await restaurarRespaldo(
        contenedor.read(baseDatosProvider),
        f,
        destino,
        ahora: DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)()),
      );
      navigator.pop();
      _decir(messenger, 'Listo: copia restaurada');
    } catch (e) {
      _decir(
        messenger,
        e is RespaldoInvalido || e is CopiaFallo
            ? '$e'
            : 'No se pudo restaurar.',
      );
    } finally {
      // Pudo quedar cerrada: se vuelve a abrir y todas las pantallas leen de nuevo.
      contenedor.invalidate(baseDatosProvider);
      _ocupar(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final carpeta = ref.watch(carpetaRespaldosProvider);
    return PopScope(
      canPop: !_ocupado,
      child: Scaffold(
        appBar: AppBar(title: const Text('Restaurar una copia')),
        body: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                FilledButton.icon(
                  key: const Key('buscar_copia'),
                  style: botonGrande(Estilo.azul, Colors.white, letra: 24),
                  onPressed: _ocupado ? null : _buscar,
                  icon: const Icon(Icons.folder_open, size: 32),
                  label: const Text(
                    'Buscar la copia',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'La que mandaste por WhatsApp, o está en Drive o en Descargas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Guardadas en este teléfono',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...carpeta.when(
                  loading: () => const [
                    Center(child: CircularProgressIndicator()),
                  ],
                  error: (e, _) => const [
                    Text(
                      'No pude ver las copias.',
                      style: TextStyle(fontSize: 22),
                    ),
                  ],
                  data: (dir) => [_Lista(dir, _ocupado ? null : _elegir)],
                ),
              ],
            ),
            if (_ocupado)
              const ColoredBox(
                color: Color(0x66000000),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista(this.carpeta, this.elegir);
  final Directory carpeta;
  final void Function(File)? elegir;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: listarRespaldos(carpeta),
    builder: (context, snap) {
      final lista = snap.data;
      if (lista == null) return const SizedBox.shrink();
      if (lista.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'No hay copias guardadas en este teléfono.',
            style: TextStyle(fontSize: 22),
          ),
        );
      }
      return Column(
        children: [
          for (final f in lista)
            Card(
              child: ListTile(
                minVerticalPadding: 16,
                leading: const Icon(Icons.restore, size: 36),
                title: Text(switch (fechaDeNombre(f)) {
                  final t? => _cuando(t),
                  null => f.uri.pathSegments.last,
                }, style: const TextStyle(fontSize: 22)),
                subtitle: Text(_clase(f), style: const TextStyle(fontSize: 18)),
                onTap: elegir == null ? null : () => elegir!(f),
              ),
            ),
        ],
      );
    },
  );
}
