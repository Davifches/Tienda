import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'anotar_fiado.dart';
import 'fiado_piezas.dart';
import 'me_pago.dart';
import 'proveedores.dart';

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
    Widget fila(SaldoCuenta c, {Key? key, bool sinSaldo = false}) => Card(
      child: ListTile(
        key: key,
        minVerticalPadding: 14,
        title: Text(c.cuenta.nombre, style: estilo.titleMedium),
        trailing: Text(
          sinSaldo
              ? (c.saldoCentavos < 0
                    ? 'A favor ${textoDesdeCentavos(-c.saldoCentavos)}'
                    : 'Al día')
              : textoDesdeCentavos(c.saldoCentavos),
          style: estilo.titleLarge,
        ),
        onTap: () => abrir(c),
      ),
    );
    Future<void> anotar() async {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const PantallaAnotarFiado()),
      );
      refrescarTodo(ref);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Fiado')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: 80,
            child: FilledButton.icon(
              key: const Key('anotar_fiado'),
              onPressed: anotar,
              icon: const Icon(Icons.edit_note, size: 40),
              label: const Text('Anotar un fiado', style: TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(height: 16),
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
          clientes.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Error: $e'),
            data: (lista) {
              final deben = [for (final c in lista) if (c.saldoCentavos > 0) c];
              final alDia = [for (final c in lista) if (c.saldoCentavos <= 0) c];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Clientes que me deben', style: estilo.titleMedium),
                  if (deben.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Ahora nadie te debe nada.',
                        style: TextStyle(fontSize: 20),
                      ),
                    )
                  else
                    for (final c in deben) fila(c),
                  if (alDia.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text('Ya pagaron', style: estilo.titleMedium),
                    for (final c in alDia) fila(c, sinSaldo: true),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Movimientos de una cuenta, «Me pagó», «Anotar un fiado» y «Anular».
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

  Future<void> _mePago() async {
    final aviso = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => PantallaMePago(cuenta: widget.cuenta),
      ),
    );
    if (!mounted) return;
    setState(() {
      _datos = _leer();
    });
    if (aviso != null) _avisar(aviso);
  }

  Future<void> _anotarFiado() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PantallaAnotarFiado(cuentaFija: widget.cuenta),
      ),
    );
    if (!mounted) return;
    refrescarTodo(ref);
    setState(() {
      _datos = _leer();
    });
  }

  /// Anula un fiado o un pago con motivo y confirmación. Una venta de varios productos se anula entera.
  Future<void> _anular(MovimientoVista m, List<MovimientoVista> todos) async {
    final grupo = m.grupoId == null
        ? <MovimientoVista>[m]
        : [for (final x in todos) if (x.grupoId == m.grupoId && !x.anulado) x];
    final esPago = m.tipo == 'cobro';
    final suma = grupo.fold<int>(0, (s, x) => s + x.montoCentavos);
    final aviso = esPago
        ? 'Se anula el pago de ${textoDesdeCentavos(m.montoCentavos)}. Lo que había pagado vuelve a quedar como deuda.'
        : grupo.length > 1
        ? 'Esta venta tenía ${grupo.length} productos (${textoDesdeCentavos(suma)}). Se anulan todos juntos.'
        : 'Se anula este fiado de ${textoDesdeCentavos(m.montoCentavos)}.';
    final motivo = await pedirMotivoAnular(
      context,
      titulo: esPago ? '¿Anular este pago?' : '¿Anular este fiado?',
      aviso: aviso,
    );
    if (motivo == null || !mounted) return;
    try {
      final libro = ref.read(libroProvider);
      if (m.grupoId != null) {
        await libro.anularGrupo(m.grupoId!, motivo);
      } else {
        await libro.anular(m.id, motivo);
      }
      if (!mounted) return;
      refrescarTodo(ref);
      setState(() {
        _datos = _leer();
      });
      _avisar('Anulado. Queda anotado con tu motivo.');
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    }
  }

  static String _titulo(MovimientoVista m, bool enQr) {
    if (m.tipo == 'fiado' && m.nota == notaDeudaDeAntes) return notaDeudaDeAntes;
    final detalle = m.producto != null && m.producto != 'Varios'
        ? ' · ${m.cantidad ?? ''} ${m.producto}'
        : '';
    return switch (m.tipo) {
      'fiado' => 'Fiado$detalle',
      'consumo_propio' => 'Para la casa$detalle',
      'cobro' => enQr ? 'Me pagó en QR' : 'Me pagó',
      _ => m.tipo,
    };
  }

  static String _fecha(MovimientoVista m) {
    if (m.fecha == null || m.fechaDudosa) return 'no se acuerda el día';
    return fechaCorta(m.fecha!);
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
                  onPressed: saldo > 0 ? _mePago : null,
                  icon: const Icon(Icons.payments, size: 36),
                  label: const Text('Me pagó', style: TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('anotar_fiado_cuenta'),
                onPressed: _anotarFiado,
                icon: const Icon(Icons.edit_note, size: 32),
                label: const Text(
                  'Anotar un fiado',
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
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              _titulo(m, enQr.contains(m.id)),
                              style: TextStyle(
                                fontSize: 20,
                                decoration: m.anulado
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            textoDesdeCentavos(m.montoCentavos),
                            style: const TextStyle(fontSize: 20),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              m.anulado ? '${_fecha(m)} · anulado' : _fecha(m),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          if (!m.anulado && m.tipo != 'anulacion')
                            TextButton(
                              key: Key('anular_${m.id}'),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(60, 48),
                              ),
                              onPressed: () => _anular(m, movs),
                              child: const Text(
                                'Anular',
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                        ],
                      ),
                      const Divider(height: 1),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
