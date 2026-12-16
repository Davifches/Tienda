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
            error: (_, _) => const Text(avisoNoPudeLeer, style: TextStyle(fontSize: 20)),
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
            error: (_, _) => const Text(avisoNoPudeLeer, style: TextStyle(fontSize: 20)),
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
  bool _anulando = false;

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
  /// Si el fiado ya tenía pagos, pregunta qué hacer con esa plata antes de anular.
  Future<void> _anular(MovimientoVista m, List<MovimientoVista> todos) async {
    if (_anulando) return;
    _anulando = true;
    try {
      await _anularUno(m, todos);
    } finally {
      _anulando = false;
    }
  }

  Future<void> _anularUno(MovimientoVista m, List<MovimientoVista> todos) async {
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
    final libro = ref.read(libroProvider);
    try {
      String motivo;
      var devolver = false;
      final pagos = esPago
          ? <PagoDeFiado>[]
          : await libro.pagosDeFiado(grupoId: m.grupoId, movimientoId: m.grupoId == null ? m.id : null);
      if (!mounted) return;
      final pagado = pagos.fold<int>(0, (s, p) => s + p.aplicadoCentavos);
      if (pagado > 0) {
        final r = await pedirAnularFiadoPagado(
          context,
          nombre: widget.cuenta.nombre,
          pagadoCentavos: pagado,
          cubreOtros: pagos.any((p) => p.cubreOtros),
          aviso: aviso,
        );
        if (r == null || !mounted) return;
        motivo = r.motivo;
        devolver = r.devolver;
      } else {
        final r = await pedirMotivoAnular(
          context,
          titulo: esPago ? '¿Anular este pago?' : '¿Anular este fiado?',
          aviso: aviso,
        );
        if (r == null || !mounted) return;
        motivo = r;
      }
      if (esPago) {
        await libro.anular(m.id, motivo);
      } else {
        await libro.anularFiado(
          grupoId: m.grupoId,
          movimientoId: m.grupoId == null ? m.id : null,
          motivo: motivo,
          devolverPagos: devolver,
        );
      }
      if (!mounted) return;
      refrescarTodo(ref);
      setState(() {
        _datos = _leer();
      });
      final saldo = await libro.saldoCuenta(widget.cuenta.id);
      if (!mounted) return;
      _avisar(
        !esPago && !devolver && pagado > 0 && saldo < 0
            ? 'Anulado. ${widget.cuenta.nombre} queda con ${textoDesdeCentavos(-saldo)} a favor.'
            : 'Anulado. Queda anotado con tu motivo.',
      );
    } on ReglaRota catch (e) {
      if (mounted) _avisar(e.mensaje);
    } catch (_) {
      // Un segundo Anular choca con el índice de la base: no se rompe la pantalla.
      if (mounted) {
        _avisar('Eso ya está anulado.');
        setState(() {
          _datos = _leer();
        });
      }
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
    if (m.fecha == null || m.fechaDudosa) return 'sin día';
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
          if (snap.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(avisoNoPudeLeer, style: TextStyle(fontSize: 22)),
              ),
            );
          }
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
                      Expanded(
                        child: Text(
                          saldo < 0
                              ? 'A favor'
                              : (widget.cuenta.propia ? 'Sacaste' : 'Debe'),
                          key: const Key('rotulo_saldo'),
                          style: estilo.titleLarge,
                        ),
                      ),
                      Text(
                        // Con saldo a favor nunca «Debe -Bs X».
                        textoDesdeCentavos(saldo < 0 ? -saldo : saldo),
                        key: const Key('saldo'),
                        style: estilo.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
              // La casa no es un cliente: no paga ni se le anota un fiado nuevo desde acá.
              if (!widget.cuenta.propia) ...[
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
              ],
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
