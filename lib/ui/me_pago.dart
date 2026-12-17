import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'fiado_piezas.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/avisos.dart';
import 'proveedores.dart';

/// Lo que vuelve a la persona: cuánto pagó y cuánto le queda.
class PagoAnotado {
  const PagoAnotado({
    required this.cobroId,
    required this.pagoCentavos,
    required this.quedaCentavos,
  });
  final String cobroId;
  final int pagoCentavos;
  final int quedaCentavos;
}

/// «Paga Bs 20,00. Queda debiendo Bs 15,00.» o «Ya no te debe nada.»
String fraseDePago({required int pagaCentavos, required int quedaCentavos}) {
  final queda = quedaCentavos > 0
      ? 'Queda debiendo ${textoDesdeCentavos(quedaCentavos)}.'
      : 'Ya no te debe nada.';
  return 'Paga ${textoDesdeCentavos(pagaCentavos)}. $queda';
}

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
    final viejo = items.every((f) => (f.nota ?? '').startsWith(notaDelCuaderno));
    if (viejo && items.every((f) => f.producto == null || f.producto == 'Varios')) {
      return notaDelCuaderno;
    }
    final partes = [
      for (final f in items)
        if (f.producto != null && f.producto != 'Varios')
          '${f.cantidad ?? 1} ${nombreVisible(f.producto!)}'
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

/// «Me pagó»: «Todo» y «Una parte» a la vista. Elegir fiados queda abajo.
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

  void _avisar(String t) => avisar(context, t, tipo: TipoAviso.atencion);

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

  /// Lo marcado. Si es «una parte» y no marcó nada, es una parte de todo lo que debe.
  List<_Grupo> _elegidos(List<_Grupo> grupos) {
    final marcados = [for (final g in grupos) if (_marcados.contains(g.clave)) g];
    if (marcados.isNotEmpty) return marcados;
    if (_parte) return grupos;
    return const [];
  }

  Future<void> _pagar(List<_Grupo> grupos, MedioPago medio) async {
    if (_guardando) return;
    final elegidos = _elegidos(grupos);
    final falta = elegidos.fold<int>(0, (s, g) => s + g.pendiente);
    final totalDeuda = grupos.fold<int>(0, (s, g) => s + g.pendiente);
    final paga = _parte ? (_montoParte ?? 0) : falta;
    if (paga <= 0) {
      _avisar(_parte ? 'Escribí cuánto te pagó.' : 'Tocá lo que te pagó.');
      return;
    }
    if (paga > falta) {
      _avisar(
        'Eso es más de lo que falta pagar de lo que marcaste (${textoDesdeCentavos(falta)}).',
      );
      return;
    }
    setState(() => _guardando = true);
    final queda = totalDeuda - paga;
    final frase = fraseDePago(pagaCentavos: paga, quedaCentavos: queda);
    final extra = _parte && paga < falta
        ? '\nSe anota primero en el fiado más viejo: ${elegidos.first.queEra}.'
        : '';
    final como = medio == MedioPago.qr ? 'Por QR.' : 'En billetes.';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Anotar este pago?', style: TextStyle(fontSize: 24)),
        content: SingleChildScrollView(
          child: Text(
            '$frase\n$como$extra',
            style: const TextStyle(fontSize: 22),
          ),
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
      final libro = ref.read(libroProvider);
      final cobro = await libro.registrarPago(
        widget.cuenta.id,
        fiadoIds: [for (final g in elegidos) for (final f in g.items) f.id],
        montoCentavos: _parte ? paga : null,
        medio: medio,
      );
      final saldo = await libro.saldoCuenta(widget.cuenta.id);
      if (!mounted) return;
      refrescarTodo(ref);
      Navigator.of(context).pop(
        PagoAnotado(
          cobroId: cobro,
          pagoCentavos: paga,
          quedaCentavos: saldo > 0 ? saldo : 0,
        ),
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
      canPop: !_hayAlgo,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await confirmarSalir(context) && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Me pagó')),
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
            final elegidos = _elegidos(grupos);
            final falta = elegidos.fold<int>(0, (s, g) => s + g.pendiente);
            final totalDeuda = grupos.fold<int>(0, (s, g) => s + g.pendiente);
            final escrito = _montoParte;
            final suma = _parte ? (escrito ?? 0) : falta;
            final todos = grupos.every((g) => _marcados.contains(g.clave));
            final frase = _parte && escrito != null && falta > 0 && escrito <= falta
                ? fraseDePago(pagaCentavos: escrito, quedaCentavos: totalDeuda - escrito)
                : null;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  widget.cuenta.nombre,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text('¿Cuánto te pagó?', style: TextStyle(fontSize: 26)),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('pago_todo'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () => setState(() {
                    _marcados
                      ..clear()
                      ..addAll(grupos.map((g) => g.clave));
                    _parte = false;
                  }),
                  child: Text(
                    'Todo (${textoDesdeCentavos(totalDeuda)})',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const Key('pago_parte'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    backgroundColor: _parte ? Theme.of(context).colorScheme.secondaryContainer : null,
                    textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  onPressed: () => setState(() => _parte = true),
                  child: const Text('Una parte', textAlign: TextAlign.center),
                ),
                if (_parte) ...[
                  const SizedBox(height: 12),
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
                ],
                if (frase != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    frase,
                    key: const Key('frase_pago'),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ],
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Pagó', style: TextStyle(fontSize: 26)),
                        Text(
                          textoDesdeCentavos(suma),
                          key: const Key('suma_pago'),
                          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('pago_billetes'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  onPressed: _guardando ? null : () => _pagar(grupos, MedioPago.billetes),
                  child: const Text('Pagó con billetes', textAlign: TextAlign.center),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  key: const Key('pago_qr'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  onPressed: _guardando ? null : () => _pagar(grupos, MedioPago.qr),
                  child: const Text('Pagó por QR', textAlign: TextAlign.center),
                ),
                const SizedBox(height: 28),
                Text(
                  todos ? 'Está marcado todo.' : 'O elegí cuáles',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text('Tocá los que pagó.', style: TextStyle(fontSize: 18)),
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
              ],
            );
          },
        ),
      ),
    );
  }
}
