import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/respaldo.dart';
import 'copia.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';

/// «Volver a una copia vieja»: las guardadas en este teléfono, o una que llegó de afuera.
/// Antes muestra de cuándo es la copia y cuánto trae. Lo de ahora queda en una copia «de antes».
class PantallaRestaurar extends ConsumerStatefulWidget {
  const PantallaRestaurar({super.key});

  @override
  ConsumerState<PantallaRestaurar> createState() => _PantallaRestaurarState();
}

String _cuando(DateTime t) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(t.day)}/${dos(t.month)}/${t.year}  ${dos(t.hour)}:${dos(t.minute)}';
}

String _apuntes(int n) =>
    n == 1 ? '1 apunte de la tienda' : '$n apuntes de la tienda';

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
    final File? f;
    _ocupar(true); // copiar desde el celular puede tardar
    try {
      f = await ref.read(elegirArchivoProvider)();
    } catch (_) {
      _decir(
        'No pude abrir eso. Dejalo en el celular y probá otra vez.',
        tipo: TipoAviso.error,
      );
      return;
    } finally {
      _ocupar(false);
    }
    if (f != null && mounted) await _elegir(f);
  }

  void _decir(String texto, {TipoAviso tipo = TipoAviso.atencion}) {
    if (!mounted) return;
    avisar(context, texto, tipo: tipo);
  }

  Future<void> _elegir(File f) async {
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
        e is RespaldoInvalido || e is CopiaFallo
            ? '$e'
            : 'No pude leer esa copia.',
        tipo: TipoAviso.error,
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
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: Text(
          fecha == null ? 'Copia sin fecha' : 'Copia del ${_cuando(fecha)}',
          style: const TextStyle(fontSize: 22, height: 1.15),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'La copia trae ${_apuntes(copia.anotaciones)}.\n'
              'Ahora tenés ${_apuntes(ahora)}.',
              style: const TextStyle(fontSize: 22, height: 1.2),
            ),
            if (menos > 0) ...[
              const SizedBox(height: 12),
              Text(
                '¡CUIDADO! La copia tiene menos: vas a dejar de ver ${_apuntes(menos)}.',
                key: const Key('copia_con_menos'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Estilo.deuda,
                  height: 1.2,
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Vas a ver la tienda de ese día. '
              'Lo de ahora queda guardado, para poder volver atrás.',
              style: TextStyle(fontSize: 20, height: 1.2),
            ),
          ],
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                key: const Key('confirmar_restaurar'),
                style: botonGrande(Estilo.azul, Colors.white, letra: 20),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Sí, restaurar',
                  textAlign: TextAlign.center,
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Estilo.azul,
                  minimumSize: const Size.fromHeight(60),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(
                  'No, cancelar',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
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
      _decir('Listo: copia restaurada');
      navigator.pop();
    } catch (e) {
      _decir(
        e is RespaldoInvalido || e is CopiaFallo ? '$e' : 'No se pudo restaurar.',
        tipo: TipoAviso.error,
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
        backgroundColor: Estilo.fondo,
        body: Column(
          children: [
            const _Barra('Volver a una copia vieja'),
            Expanded(
              child: Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                FilledButton(
                  key: const Key('buscar_copia'),
                  style: botonGrande(Estilo.azul, Colors.white, letra: 22),
                  onPressed: _ocupado ? null : _buscar,
                  child: const Text(
                    'Buscar la copia',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'La que mandaste por WhatsApp, o ya está en el celular.',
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
                    Center(child: CircularProgressIndicator(color: Estilo.azul)),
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
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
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
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: elegir == null ? null : () => elegir!(f),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.restore, size: 36, color: Estilo.azul),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                switch (fechaDeNombre(f)) {
                                  final t? => _cuando(t),
                                  null => f.uri.pathSegments.last,
                                },
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                ),
                              ),
                              Text(
                                _clase(f),
                                style: const TextStyle(fontSize: 18, height: 1.15),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _Barra extends StatelessWidget {
  const _Barra(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Estilo.azul,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Volver',
                iconSize: 32,
                style: IconButton.styleFrom(
                  minimumSize: const Size(60, 60),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
