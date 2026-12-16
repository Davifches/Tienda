import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

/// «Fiado»: quién debe cuánto (del que más debe al que menos). Tocar un cliente
/// muestra sus movimientos y el botón «Me pagó». Los saldos se calculan, no se guardan.
class PantallaFiado extends ConsumerWidget {
  const PantallaFiado({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientes = ref.watch(saldosClientesProvider);
    final propio = ref.watch(saldoPropioProvider);
    final estilo = Theme.of(context).textTheme;
    void abrir(SaldoCuenta c) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PantallaCuenta(cuenta: c.cuenta)),
    );
    Widget fila(SaldoCuenta c, {Key? key}) => Card(
      child: ListTile(
        key: key,
        minVerticalPadding: 14,
        title: Text(c.cuenta.nombre, style: estilo.titleMedium),
        trailing: Text(
          textoDesdeCentavos(c.saldoCentavos),
          style: estilo.titleLarge,
        ),
        onTap: () => abrir(c),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Fiado')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          propio.when(
            loading: () => const SizedBox.shrink(),
            error: (e, _) => Text('Error: $e'),
            data: (p) => p == null
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lo que saqué para la casa',
                        style: estilo.titleMedium,
                      ),
                      fila(p, key: const Key('cuenta_propia')),
                      const SizedBox(height: 16),
                    ],
                  ),
          ),
          Text('Clientes que me deben', style: estilo.titleMedium),
          clientes.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
            data: (lista) => lista.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Todavía no hay clientes con fiado.',
                      style: TextStyle(fontSize: 20),
                    ),
                  )
                : Column(children: [for (final c in lista) fila(c)]),
          ),
        ],
      ),
    );
  }
}

/// Movimientos de una cuenta y el botón «Me pagó».
class PantallaCuenta extends ConsumerStatefulWidget {
  const PantallaCuenta({super.key, required this.cuenta});
  final CuentaVista cuenta;

  @override
  ConsumerState<PantallaCuenta> createState() => _PantallaCuentaState();
}

class _PantallaCuentaState extends ConsumerState<PantallaCuenta> {
  late Future<(int, List<MovimientoVista>, Set<String>)> _datos = _leer();

  /// Saldo, movimientos y los ids de los pagos que fueron en QR.
  Future<(int, List<MovimientoVista>, Set<String>)> _leer() async {
    final libro = ref.read(libroProvider);
    final saldo = await libro.saldoCuenta(widget.cuenta.id);
    final movs = await libro.movimientosDeCuenta(widget.cuenta.id);
    final enQr = <String>{
      for (final m in movs)
        if (m.tipo == 'cobro' && await libro.medioDe(m.id) == MedioPago.qr)
          m.id,
    };
    return (saldo, movs, enQr);
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
      );
  }

  Future<void> _mePago(MedioPago medio) async {
    final enQr = medio == MedioPago.qr ? ' en QR' : '';
    final texto = await pedirTexto(
      context,
      '¿Cuánto te pagó? (Bs)',
      'Me pagó$enQr ${widget.cuenta.nombre}',
      teclado: const TextInputType.numberWithOptions(decimal: true),
    );
    if (texto == null || !mounted) return;
    try {
      final centavos = centavosDesdeTexto(texto);
      if (centavos == 0) {
        _avisar('El pago tiene que ser más de cero.');
        return;
      }
      await ref
          .read(libroProvider)
          .registrarCobro(widget.cuenta.id, centavos, medio: medio);
      if (!mounted) return;
      refrescarTodo(ref);
      setState(() {
        _datos = _leer();
      });
      _avisar('Pago anotado: ${textoDesdeCentavos(centavos)}$enQr');
    } on MontoInvalido catch (e) {
      _avisar('No entendí el monto: ${e.motivo}');
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    }
  }

  Future<void> _deudaDeAntes() async {
    final texto = await pedirTexto(
      context,
      '¿Cuánto debía de antes? (Bs)',
      'Deuda de antes de ${widget.cuenta.nombre}',
      teclado: const TextInputType.numberWithOptions(decimal: true),
    );
    if (texto == null || !mounted) return;
    try {
      final centavos = centavosDesdeTexto(texto);
      if (centavos == 0) {
        _avisar('La deuda tiene que ser más de cero.');
        return;
      }
      await ref
          .read(libroProvider)
          .registrarDeudaDeAntes(widget.cuenta.id, centavos);
      if (!mounted) return;
      refrescarTodo(ref);
      setState(() {
        _datos = _leer();
      });
      _avisar('Deuda de antes anotada: ${textoDesdeCentavos(centavos)}');
    } on MontoInvalido catch (e) {
      _avisar('No entendí el monto: ${e.motivo}');
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    }
  }

  static String _titulo(MovimientoVista m, bool enQr) {
    if (m.tipo == 'fiado' && m.nota == notaDeudaDeAntes) return notaDeudaDeAntes;
    final detalle = m.producto != null
        ? ' · ${m.cantidad ?? ''} ${m.producto}'
        : '';
    return switch (m.tipo) {
      'fiado' => 'Fiado$detalle',
      'consumo_propio' => 'Para la casa$detalle',
      'cobro' => enQr ? 'Me pagó en QR' : 'Me pagó',
      _ => m.tipo,
    };
  }

  static String _fecha(int? ms) {
    if (ms == null) return 'fecha sin revisar';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(d.day)}/${dos(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.cuenta.nombre)),
      body: FutureBuilder(
        future: _datos,
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (saldo, movs, enQr) = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(child: Text('Debe', style: estilo.titleLarge)),
                      Text(
                        textoDesdeCentavos(saldo),
                        key: const Key('saldo'),
                        style: estilo.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: FilledButton.icon(
                  key: const Key('me_pago'),
                  onPressed: () => _mePago(MedioPago.billetes),
                  icon: const Icon(Icons.payments, size: 36),
                  label: const Text('Me pagó', style: TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('me_pago_qr'),
                onPressed: () => _mePago(MedioPago.qr),
                icon: const Icon(Icons.phone_android, size: 32),
                label: const Text(
                  'Me pagó en QR',
                  style: TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('deuda_de_antes'),
                onPressed: _deudaDeAntes,
                icon: const Icon(Icons.history_edu, size: 32),
                label: const Text(
                  'Deuda de antes',
                  style: TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(height: 16),
              Text('Movimientos', style: estilo.titleMedium),
              if (movs.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Nada todavía.', style: TextStyle(fontSize: 20)),
                ),
              for (final m in movs)
                ListTile(
                  title: Text(
                    _titulo(m, enQr.contains(m.id)),
                    style: TextStyle(
                      fontSize: 20,
                      decoration: m.anulado ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text(
                    m.anulado
                        ? '${_fecha(m.fecha)} · anulado'
                        : _fecha(m.fecha),
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: Text(
                    textoDesdeCentavos(m.montoCentavos),
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
