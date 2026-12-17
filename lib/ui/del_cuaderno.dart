import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'fiado_piezas.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';

/// Lo que se guardó del cuaderno, para poder deshacerlo de un toque.
class CuadernoGuardado {
  const CuadernoGuardado({required this.grupos, required this.centavos});
  final List<String> grupos;
  final int centavos;
}

class _Renglon {
  _Renglon() : monto = TextEditingController();
  final TextEditingController monto;
  var soloMonto = true;
  ProductoVista? producto;
  var cantidad = 1;
  void dispose() => monto.dispose();
}

enum _Monto { vacio, mal, bien }

/// Deudas viejas de una persona. Varios renglones, un solo Guardar.
class PantallaDelCuaderno extends ConsumerStatefulWidget {
  const PantallaDelCuaderno({super.key, required this.cuenta});
  final CuentaVista cuenta;

  @override
  ConsumerState<PantallaDelCuaderno> createState() => _DelCuadernoState();
}

class _DelCuadernoState extends ConsumerState<PantallaDelCuaderno> {
  final _renglones = <_Renglon>[_Renglon()];
  var _guardando = false;

  @override
  void dispose() {
    for (final r in _renglones) {
      r.dispose();
    }
    super.dispose();
  }

  bool _tieneAlgo(_Renglon r) =>
      r.monto.text.trim().isNotEmpty || r.producto != null || !r.soloMonto;

  bool get _sucio => _renglones.any(_tieneAlgo);

  ({_Monto estado, int centavos}) _leer(String t) {
    final s = t.trim();
    if (s.isEmpty) return (estado: _Monto.vacio, centavos: 0);
    try {
      final c = centavosDesdeTexto(s);
      if (c <= 0) return (estado: _Monto.mal, centavos: 0);
      return (estado: _Monto.bien, centavos: c);
    } on MontoInvalido {
      return (estado: _Monto.mal, centavos: 0);
    }
  }

  int? _centavosDe(_Renglon r) {
    if (r.soloMonto) {
      final m = _leer(r.monto.text);
      return m.estado == _Monto.bien ? m.centavos : null;
    }
    final p = r.producto;
    if (p?.precioVenta == null) return null;
    return montoLinea(p!.precioVenta!, r.cantidad);
  }

  int get _total => _renglones.fold(0, (s, r) => s + (_centavosDe(r) ?? 0));

  void _avisar(String t) => avisar(context, t, tipo: TipoAviso.atencion);

  Future<void> _alVolver() async {
    if (_guardando) return;
    if (_sucio && !await confirmarSalir(context)) return;
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _elegir(_Renglon r) async {
    final p = await elegirProducto(context, ref.read(libroProvider));
    if (p == null || !mounted) return;
    setState(() => r.producto = p);
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    setState(() => _guardando = true);
    try {
      final montos = <int>[];
      final productos = <(String, int)>[];
      for (final r in _renglones) {
        if (r.soloMonto) {
          final m = _leer(r.monto.text);
          if (m.estado == _Monto.vacio) continue;
          if (m.estado == _Monto.mal) {
            _avisar('No entendí un monto.');
            return;
          }
          montos.add(m.centavos);
        } else if (r.producto == null) {
          _avisar('Elegí el producto.');
          return;
        } else {
          productos.add((r.producto!.id, r.cantidad));
        }
      }
      if (montos.isEmpty && productos.isEmpty) {
        _avisar('Agregá aunque sea un renglón.');
        return;
      }
      final libro = ref.read(libroProvider);
      final grupos = <String>[];
      await libro.db.transaction(() async {
        for (final m in montos) {
          grupos.add(await libro.registrarDelCuaderno(widget.cuenta.id, montoSuelto: m));
        }
        for (final (id, n) in productos) {
          grupos.add(
            await libro.registrarDelCuaderno(widget.cuenta.id, cantidades: {id: n}),
          );
        }
      });
      if (!mounted) return;
      Navigator.of(context).pop(
        CuadernoGuardado(grupos: grupos, centavos: montos.fold(0, (s, n) => s + n) +
            _renglones.fold(0, (s, r) => s + (r.soloMonto ? 0 : (_centavosDe(r) ?? 0)))),
      );
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    } catch (_) {
      avisar(context, 'No se anotó. Probá otra vez.', tipo: TipoAviso.error);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _alVolver();
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: altoConLetra(context, 64),
          title: const Text('Deuda vieja'),
          leading: BackButton(onPressed: _alVolver),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const Material(
              color: Estilo.cartelito,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Esto es deuda vieja: no cuenta como venta de hoy',
                  key: Key('aviso_cuaderno'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Estilo.textoOscuro,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.cuenta.nombre,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _renglones.length; i++) _fila(i),
            OutlinedButton(
              key: const Key('otro_renglon'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(60)),
              onPressed: () => setState(() => _renglones.add(_Renglon())),
              child: const Text('Agregar otro renglón', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(height: 16),
            Text(
              'Total: ${textoDesdeCentavos(_total)}',
              key: const Key('total_cuaderno'),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('guardar_cuaderno'),
              style: botonGrande(Estilo.azul, Colors.white),
              onPressed: _guardando ? null : _guardar,
              child: const Text('Guardar', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fila(int i) {
    final r = _renglones[i];
    final mal = r.soloMonto && _leer(r.monto.text).estado == _Monto.mal;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Renglón ${i + 1}', style: const TextStyle(fontSize: 20)),
                ),
                if (_renglones.length > 1)
                  TextButton(
                    key: Key('quitar_renglon_$i'),
                    onPressed: () => setState(() {
                      _renglones.removeAt(i).dispose();
                    }),
                    child: const Text('Quitar', style: TextStyle(fontSize: 18)),
                  ),
              ],
            ),
            FilledButton(
              key: Key('modo_monto_$i'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: r.soloMonto ? null : Theme.of(context).colorScheme.surfaceContainerHighest,
                foregroundColor: r.soloMonto ? null : Estilo.textoOscuro,
              ),
              onPressed: () => setState(() => r.soloMonto = true),
              child: const Text('Solo un monto', textAlign: TextAlign.center),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: Key('modo_producto_$i'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: r.soloMonto ? Theme.of(context).colorScheme.surfaceContainerHighest : null,
                foregroundColor: r.soloMonto ? Estilo.textoOscuro : null,
              ),
              onPressed: () => setState(() => r.soloMonto = false),
              child: const Text('Un producto', textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            if (r.soloMonto)
              TextField(
                key: Key('monto_renglon_$i'),
                controller: r.monto,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 26),
                decoration: InputDecoration(
                  labelText: '¿Cuánto? (Bs)',
                  errorText: mal ? 'No entendí ese monto' : null,
                ),
                onChanged: (_) => setState(() {}),
              )
            else ...[
              OutlinedButton(
                key: Key('elegir_producto_$i'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                onPressed: () => _elegir(r),
                child: Text(
                  r.producto == null ? 'Elegir producto' : nombreVisible(r.producto!.nombre),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              if (r.producto != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      key: Key('menos_$i'),
                      onPressed: r.cantidad <= 1
                          ? null
                          : () => setState(() => r.cantidad -= 1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('${r.cantidad}', style: const TextStyle(fontSize: 26)),
                    IconButton(
                      key: Key('mas_$i'),
                      onPressed: () => setState(() => r.cantidad += 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        textoDesdeCentavos(_centavosDe(r) ?? 0),
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
