import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'fiado_piezas.dart';
import 'proveedores.dart';

/// Los renglones de una misma venta se muestran juntos (mismo grupo); un fiado suelto es un grupo de uno.
class _Grupo {
  _Grupo(this.items);
  final List<FiadoPendiente> items;
  String get clave => items.first.grupoId ?? items.first.id;
  int get pendiente => items.fold(0, (s, f) => s + f.pendienteCentavos);
  int get total => items.fold(0, (s, f) => s + f.montoCentavos);
  int? get fecha => items.first.fecha;

  String get queEra {
    if (items.every((f) => f.nota == notaDeudaDeAntes)) return notaDeudaDeAntes;
    final partes = [
      for (final f in items)
        if (f.producto != null && f.producto != 'Varios')
          '${f.cantidad ?? 1} ${f.producto}'
        else
          'Otra cosa',
    ];
    return partes.join(', ');
  }
}

List<_Grupo> _agrupar(List<FiadoPendiente> lista) {
  final mapa = <String, List<FiadoPendiente>>{};
  for (final f in lista) {
    mapa.putIfAbsent(f.grupoId ?? f.id, () => []).add(f);
  }
  return [for (final e in mapa.values) _Grupo(e)];
}

/// «Me pagó»: elegir cuáles fiados paga (o todos, o una parte), y cómo pagó.
class PantallaMePago extends ConsumerStatefulWidget {
  const PantallaMePago({super.key, required this.cuenta});
  final CuentaVista cuenta;

  @override
  ConsumerState<PantallaMePago> createState() => _MePagoState();
}

class _MePagoState extends ConsumerState<PantallaMePago> {
  late final Future<List<_Grupo>> _datos = _leer();
  final Set<String> _marcados = {};
  bool _parte = false;
  final _monto = TextEditingController();
  bool _guardando = false;

  Future<List<_Grupo>> _leer() async => _agrupar(
    await ref.read(libroProvider).fiadosPendientes(widget.cuenta.id),
  );

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  bool get _hayAlgo => _marcados.isNotEmpty || _monto.text.trim().isNotEmpty;

  void _avisar(String t) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(t, style: const TextStyle(fontSize: 20))));

  int? get _montoParte {
    final t = _monto.text.trim();
    if (t.isEmpty) return null;
    try {
      final c = centavosDesdeTexto(t);
      return c > 0 ? c : null;
    } on MontoInvalido {
      return null;
    }
  }

  Future<void> _pagar(List<_Grupo> grupos, MedioPago medio) async {
    // Un segundo toque (antes de que cierre el diálogo) no anota otro pago.
    if (_guardando) return;
    final elegidos = [for (final g in grupos) if (_marcados.contains(g.clave)) g];
    final falta = elegidos.fold<int>(0, (s, g) => s + g.pendiente);
    final paga = _parte ? (_montoParte ?? 0) : falta;
    if (paga <= 0) {
      _avisar(_parte ? 'Escribí cuánto te pagó.' : 'Tocá lo que te pagó.');
      return;
    }
    if (paga > falta) {
      _avisar('Eso es más de lo que falta pagar de lo que marcaste (${textoDesdeCentavos(falta)}).');
      return;
    }
    final enQr = medio == MedioPago.qr ? ' por QR' : ' en billetes';
    // La traba se prende ANTES de abrir el diálogo: los dos botones quedan muertos hasta que termine.
    setState(() => _guardando = true);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Anotar este pago?', style: TextStyle(fontSize: 24)),
        content: Text(
          '${widget.cuenta.nombre} pagó ${textoDesdeCentavos(paga)}$enQr.'
          '${_parte && paga < falta ? '\nSe anota primero en el fiado más viejo: ${elegidos.first.queEra}.' : ''}',
          style: const TextStyle(fontSize: 22),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Todavía no', style: TextStyle(fontSize: 20)),
          ),
          FilledButton(
            key: const Key('confirmar_pago'),
            style: FilledButton.styleFrom(minimumSize: const Size(60, 60)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, anotar', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) {
      if (mounted) setState(() => _guardando = false);
      return;
    }
    try {
      await ref.read(libroProvider).registrarPago(
        widget.cuenta.id,
        fiadoIds: [for (final g in elegidos) for (final f in g.items) f.id],
        montoCentavos: _parte ? paga : null,
        medio: medio,
      );
      if (!mounted) return;
      refrescarTodo(ref);
      Navigator.of(context).pop('Pago anotado: ${textoDesdeCentavos(paga)}$enQr');
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    } catch (_) {
      _avisar('No se anotó. Probá otra vez.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hayAlgo,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmarSalir(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Me pagó ${widget.cuenta.nombre}')),
        body: FutureBuilder(
          future: _datos,
          builder: (context, snap) {
            if (snap.hasError) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(avisoNoPudeLeer, style: TextStyle(fontSize: 22)),
                ),
              );
            }
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final grupos = snap.data!;
            if (grupos.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No debe nada.', style: TextStyle(fontSize: 26)),
                ),
              );
            }
            final elegidos = [for (final g in grupos) if (_marcados.contains(g.clave)) g];
            final falta = elegidos.fold<int>(0, (s, g) => s + g.pendiente);
            final suma = _parte ? (_montoParte ?? 0) : falta;
            final todos = _marcados.length == grupos.length;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('¿Qué fiado pagó?', style: TextStyle(fontSize: 26)),
                const SizedBox(height: 4),
                const Text('Tocá los que pagó.', style: TextStyle(fontSize: 18)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 64,
                  child: OutlinedButton.icon(
                    key: const Key('pago_todo'),
                    onPressed: () => setState(() {
                      if (todos) {
                        _marcados.clear();
                      } else {
                        _marcados.addAll(grupos.map((g) => g.clave));
                      }
                      _parte = false;
                    }),
                    icon: Icon(todos ? Icons.check_box : Icons.check_box_outline_blank, size: 32),
                    label: Text(
                      'Todo (${textoDesdeCentavos(grupos.fold(0, (s, g) => s + g.pendiente))})',
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final g in grupos)
                  Card(
                    child: CheckboxListTile(
                      key: Key('fiado_${g.clave}'),
                      value: _marcados.contains(g.clave),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _marcados.add(g.clave);
                        } else {
                          _marcados.remove(g.clave);
                        }
                      }),
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        '${g.fecha == null || g.items.first.fechaDudosa ? 'Sin día' : fechaCorta(g.fecha!)} · ${g.queEra}',
                        style: const TextStyle(fontSize: 20),
                      ),
                      subtitle: Text(
                        g.pendiente == g.total
                            ? textoDesdeCentavos(g.pendiente)
                            : 'Falta ${textoDesdeCentavos(g.pendiente)} de ${textoDesdeCentavos(g.total)}',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                SwitchListTile(
                  key: const Key('pago_parte'),
                  value: _parte,
                  onChanged: (v) => setState(() => _parte = v),
                  title: const Text('Pagó una parte', style: TextStyle(fontSize: 22)),
                  subtitle: const Text(
                    'Si no pagó todo lo que marcaste, escribí cuánto. Se anota primero en el fiado más viejo.',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                if (_parte)
                  TextField(
                    key: const Key('monto_parte'),
                    controller: _monto,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(fontSize: 28),
                    decoration: const InputDecoration(
                      labelText: '¿Cuánto pagó? (Bs)',
                      floatingLabelStyle: TextStyle(fontSize: 18),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Expanded(child: Text('Pagó', style: TextStyle(fontSize: 26))),
                        Text(
                          textoDesdeCentavos(suma),
                          key: const Key('suma_pago'),
                          style: const TextStyle(fontSize: 28),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: FilledButton.icon(
                    key: const Key('pago_billetes'),
                    onPressed: _guardando ? null : () => _pagar(grupos, MedioPago.billetes),
                    icon: const Icon(Icons.payments, size: 36),
                    label: const Text('Pagó con billetes', style: TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 72,
                  child: OutlinedButton.icon(
                    key: const Key('pago_qr'),
                    onPressed: _guardando ? null : () => _pagar(grupos, MedioPago.qr),
                    icon: const Icon(Icons.phone_android, size: 32),
                    label: const Text('Pagó por QR', style: TextStyle(fontSize: 24)),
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
