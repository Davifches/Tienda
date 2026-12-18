import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'anotar_fiado.dart';
import 'del_cuaderno.dart';
import 'fiado_piezas.dart';
import 'me_pago.dart';
import 'piezas/ayuda.dart';
import 'piezas/aviso_caja.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';

/// Personas del fiado, como contactos: inicial, nombre y lo que deben.
class PantallaFiado extends ConsumerStatefulWidget {
  const PantallaFiado({super.key});

  @override
  ConsumerState<PantallaFiado> createState() => _PantallaFiadoState();
}

class _PantallaFiadoState extends ConsumerState<PantallaFiado> {
  final _buscar = TextEditingController();

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  String _deuda(SaldoCuenta c) {
    if (c.saldoCentavos > 0) return 'Debe ${textoDesdeCentavos(c.saldoCentavos)}';
    if (c.saldoCentavos < 0) {
      return 'Pagó de más ${textoDesdeCentavos(-c.saldoCentavos)}';
    }
    return 'No debe nada';
  }

  Future<void> _abrir(CuentaVista cuenta) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PantallaCuenta(cuenta: cuenta)),
    );
    if (mounted) refrescarTodo(ref);
  }

  Future<void> _agregar() async {
    final cuenta = await Navigator.of(context).push<CuentaVista>(
      MaterialPageRoute(builder: (_) => const _PantallaAgregar()),
    );
    if (!mounted || cuenta == null) return;
    refrescarTodo(ref);
    await _abrir(cuenta);
  }

  @override
  Widget build(BuildContext context) {
    final clientes = ref.watch(saldosClientesProvider);
    final propio = ref.watch(saldoPropioProvider);
    final estilo = Theme.of(context).textTheme;
    final q = normalizar(_buscar.text);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: altoConLetra(context, 72),
        title: const Text('Fiado', softWrap: true, maxLines: 2),
        actions: const [BotonAyuda(Ayuda.fiado)],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              key: const Key('buscar_fiado'),
              controller: _buscar,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(labelText: 'Buscar'),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: FilledButton(
              key: const Key('agregar_persona'),
              style: botonGrande(Estilo.azul, Colors.white, letra: 22),
              onPressed: _agregar,
              child: const Text('Agregar persona', textAlign: TextAlign.center),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                if (q.isEmpty)
                  propio.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const Text(avisoNoPudeLeer, style: TextStyle(fontSize: 20)),
                    data: (p) => p == null
                        ? const SizedBox.shrink()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Lo que saqué para la casa', style: estilo.titleMedium),
                              Card(
                                child: ListTile(
                                  key: const Key('cuenta_propia'),
                                  minVerticalPadding: 14,
                                  title: Text(p.cuenta.nombre, style: estilo.titleMedium),
                                  trailing: Text(
                                    textoDesdeCentavos(p.saldoCentavos),
                                    style: estilo.titleLarge,
                                  ),
                                  onTap: () => _abrir(p.cuenta),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                  ),
                clientes.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => const Text(avisoNoPudeLeer, style: TextStyle(fontSize: 20)),
                  data: (lista) {
                    final visibles = [
                      for (final c in lista)
                        if (q.isEmpty || normalizar(c.cuenta.nombre).contains(q)) c,
                    ];
                    if (lista.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Ahora nadie te debe nada.',
                          style: TextStyle(fontSize: 20),
                        ),
                      );
                    }
                    if (visibles.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No hay nadie con ese nombre.',
                          style: TextStyle(fontSize: 20),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final c in visibles)
                          Card(
                            child: ListTile(
                              key: Key('persona_${c.cuenta.id}'),
                              minVerticalPadding: 8,
                              leading: InicialPersona(nombre: c.cuenta.nombre),
                              title: Text(c.cuenta.nombre, style: estilo.titleMedium),
                              subtitle: Text(
                                _deuda(c),
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Estilo.textoOscuro,
                                ),
                              ),
                              onTap: () => _abrir(c.cuenta),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PantallaAgregar extends ConsumerStatefulWidget {
  const _PantallaAgregar();

  @override
  ConsumerState<_PantallaAgregar> createState() => _PantallaAgregarState();
}

class _PantallaAgregarState extends ConsumerState<_PantallaAgregar> {
  final _nombre = TextEditingController();
  var _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _alVolver() async {
    if (_guardando) return;
    if (_nombre.text.trim().isNotEmpty && !await confirmarSalir(context)) return;
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    final texto = _nombre.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (texto.isEmpty) {
      avisar(context, 'Escribí el nombre.', tipo: TipoAviso.atencion);
      return;
    }
    setState(() => _guardando = true);
    try {
      final libro = ref.read(libroProvider);
      final parecidos = await libro.clientesParecidos(texto);
      if (!mounted) return;
      CuentaVista cuenta;
      if (parecidos.isNotEmpty) {
        final misma = await preguntarSiEsLaMisma(context, parecidos.first.nombre);
        if (!mounted || misma == null) return;
        if (misma) {
          cuenta = parecidos.first;
        } else {
          final id = await libro.crearCuenta(texto);
          cuenta = CuentaVista(id, texto, false);
        }
      } else {
        final id = await libro.crearCuenta(texto);
        cuenta = CuentaVista(id, texto, false);
      }
      if (!mounted) return;
      Navigator.of(context).pop(cuenta);
    } on ReglaRota catch (e) {
      if (mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
    } catch (_) {
      if (mounted) avisar(context, 'No se anotó. Probá otra vez.', tipo: TipoAviso.error);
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
          title: const Text('Persona nueva'),
          leading: BackButton(onPressed: _alVolver),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('¿Cómo se llama?', style: TextStyle(fontSize: 26)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('nombre_persona'),
              controller: _nombre,
              autofocus: true,
              style: const TextStyle(fontSize: 24),
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nombre'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('guardar_persona'),
              style: botonGrande(Estilo.azul, Colors.white),
              onPressed: _guardando ? null : _guardar,
              child: const Text('Guardar', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

/// Una persona: lo que debe, lo anotado, y los botones de abajo.
class PantallaCuenta extends ConsumerStatefulWidget {
  const PantallaCuenta({super.key, required this.cuenta});
  final CuentaVista cuenta;

  @override
  ConsumerState<PantallaCuenta> createState() => _PantallaCuentaState();
}

class _PantallaCuentaState extends ConsumerState<PantallaCuenta> {
  late Future<(int, List<MovimientoVista>, Set<String>, int)> _datos = _leer();
  bool _anulando = false;

  Future<(int, List<MovimientoVista>, Set<String>, int)> _leer() async {
    final libro = ref.read(libroProvider);
    final saldo = await libro.saldoCuenta(widget.cuenta.id);
    final movs = await libro.movimientosDeCuenta(widget.cuenta.id);
    final prestado = await libro.prestadoA(widget.cuenta.id);
    final enQr = <String>{
      for (final m in movs)
        if (m.tipo == 'cobro' && await libro.medioDe(m.id) == MedioPago.qr) m.id,
    };
    return (saldo, movs, enQr, prestado);
  }

  void _recargar() {
    refrescarTodo(ref);
    setState(() {
      _datos = _leer();
    });
  }

  void _conDeshacer({
    required String titulo,
    required String? detalle,
    required Key clave,
    required Future<void> Function() deshacer,
    required String listo,
  }) {
    var ya = false;
    avisar(
      context,
      titulo,
      detalle: detalle,
      boton: 'Me equivoqué',
      claveBoton: clave,
      alTocarBoton: () async {
        if (ya || !mounted) return;
        ya = true;
        try {
          await deshacer();
        } on ReglaRota catch (e) {
          if (mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
          return;
        } catch (_) {
          if (mounted) {
            avisar(context, 'No se pudo deshacer. Probá otra vez.', tipo: TipoAviso.error);
          }
          return;
        }
        if (!mounted) return;
        _recargar();
        avisar(context, listo);
      },
    );
  }

  Future<void> _mePago() async {
    final pago = await Navigator.of(context).push<PagoAnotado>(
      MaterialPageRoute(builder: (_) => PantallaMePago(cuenta: widget.cuenta)),
    );
    if (!mounted || pago == null) return;
    _recargar();
    _conDeshacer(
      titulo: '${widget.cuenta.nombre} te pagó ${textoDesdeCentavos(pago.pagoCentavos)}',
      detalle: pago.quedaCentavos > 0
          ? 'Todavía debe ${textoDesdeCentavos(pago.quedaCentavos)}'
          : 'Ya no te debe nada',
      clave: const Key('me_equivoque_pago'),
      listo: 'Se anuló el pago.',
      deshacer: () => ref.read(libroProvider).anular(pago.cobroId, 'Me equivoqué'),
    );
  }

  Future<void> _anotarFiado() async {
    final guardado = await Navigator.of(context).push<FiadoGuardado>(
      MaterialPageRoute(builder: (_) => PantallaAnotarFiado(cuentaFija: widget.cuenta)),
    );
    if (!mounted) return;
    _recargar();
    if (guardado == null) return;
    _conDeshacer(
      titulo: 'Anoté lo que se llevó ${widget.cuenta.nombre}',
      detalle: textoDesdeCentavos(guardado.centavos),
      clave: const Key('me_equivoque_fiado'),
      listo: 'Se anuló el fiado.',
      deshacer: () => ref.read(libroProvider).anularFiado(
        grupoId: guardado.grupoId,
        motivo: 'Me equivoqué',
      ),
    );
  }

  Future<void> _cuaderno() async {
    final guardado = await Navigator.of(context).push<CuadernoGuardado>(
      MaterialPageRoute(builder: (_) => PantallaDelCuaderno(cuenta: widget.cuenta)),
    );
    if (!mounted || guardado == null) {
      if (mounted) _recargar();
      return;
    }
    final saldo = await ref.read(libroProvider).saldoCuenta(widget.cuenta.id);
    if (!mounted) return;
    _recargar();
    _conDeshacer(
      titulo: 'Anoté la deuda vieja',
      detalle: saldo > 0
          ? '${widget.cuenta.nombre} debe ${textoDesdeCentavos(saldo)}'
          : '${widget.cuenta.nombre} no debe nada',
      clave: const Key('me_equivoque_cuaderno'),
      listo: 'Se anuló la deuda vieja.',
      deshacer: () async {
        final libro = ref.read(libroProvider);
        for (final g in guardado.grupos) {
          await libro.anularFiado(grupoId: g, motivo: 'Me equivoqué');
        }
      },
    );
  }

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
          : await libro.pagosDeFiado(
              grupoId: m.grupoId,
              movimientoId: m.grupoId == null ? m.id : null,
            );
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
      final saldo = await libro.saldoCuenta(widget.cuenta.id);
      if (!mounted) return;
      _recargar();
      avisar(
        context,
        !esPago && !devolver && pagado > 0 && saldo < 0
            ? 'Anulado. ${widget.cuenta.nombre} pagó de más ${textoDesdeCentavos(-saldo)}.'
            : 'Anulado. Queda anotado con tu motivo.',
      );
    } on ReglaRota catch (e) {
      if (mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
    } catch (_) {
      if (mounted) {
        avisar(context, 'Eso ya está anulado.', tipo: TipoAviso.atencion);
        _recargar();
      }
    }
  }

  static String _titulo(MovimientoVista m, bool enQr) {
    if (m.tipo == 'fiado' && m.nota == notaDeudaDeAntes) return notaDeudaDeAntes;
    final vieja = m.nota != null && m.nota!.startsWith(notaDelCuaderno);
    final detalle = m.producto != null && m.producto != 'Varios'
        ? ' · ${m.cantidad ?? ''} ${nombreVisible(m.producto!)}'
        : '';
    return switch (m.tipo) {
      'fiado' => vieja ? 'Deuda vieja$detalle' : 'Fiado$detalle',
      'consumo_propio' => 'Para la casa$detalle',
      'cobro' => enQr ? 'Me pagó en QR' : 'Me pagó',
      _ => m.tipo,
    };
  }

  static String _fecha(MovimientoVista m) {
    if (m.fecha == null || m.fechaDudosa) return 'sin día';
    return fechaCorta(m.fecha!);
  }

  String _rotulo(int saldo) {
    if (saldo < 0) return 'Pagó de más';
    if (widget.cuenta.propia) return 'Sacaste';
    if (saldo == 0) return 'No debe nada';
    return 'Debe';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: altoConLetra(context, 72),
        title: const Text('Persona', softWrap: true, maxLines: 2),
        actions: const [BotonAyuda(Ayuda.persona)],
      ),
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
          final (saldo, movs, enQr, prestado) = snap.data!;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                InicialPersona(nombre: widget.cuenta.nombre),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.cuenta.nombre,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _rotulo(saldo),
                              key: const Key('rotulo_saldo'),
                              style: const TextStyle(fontSize: 22),
                            ),
                            Text(
                              textoDesdeCentavos(saldo < 0 ? -saldo : saldo),
                              key: const Key('saldo'),
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (prestado > 0) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Además le prestaste ${textoBs(prestado)}',
                                key: const Key('prestamo_aparte'),
                                style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.25,
                                  color: Estilo.textoOscuro,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Lo anotado',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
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
                            Text(
                              _titulo(m, enQr.contains(m.id)),
                              style: TextStyle(
                                fontSize: 20,
                                decoration: m.anulado ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            Text(
                              textoDesdeCentavos(m.montoCentavos),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              m.anulado ? '${_fecha(m)} · anulado' : _fecha(m),
                              style: const TextStyle(fontSize: 18),
                            ),
                            if (!m.anulado && m.tipo != 'anulacion')
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  key: Key('anular_${m.id}'),
                                  onPressed: () => _anular(m, movs),
                                  child: const Text('Anular', style: TextStyle(fontSize: 18)),
                                ),
                              ),
                            const Divider(height: 1),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (!widget.cuenta.propia)
                SafeArea(
                  top: false,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      primary: false,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      children: [
                        FilledButton(
                          key: const Key('anotar_fiado_cuenta'),
                          style: botonGrande(Estilo.azul, Colors.white, letra: 22),
                          onPressed: _anotarFiado,
                          child: const Text(
                            'Anotar lo que se llevó',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          key: const Key('me_pago'),
                          style: botonGrande(Estilo.cobrar, Colors.white),
                          onPressed: saldo > 0 ? _mePago : null,
                          child: const Text('Me pagó', textAlign: TextAlign.center),
                        ),
                        if (saldo <= 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              saldo < 0
                                  ? 'Pagó de más. No hay nada que cobrar.'
                                  : 'No debe nada, así que este botón está apagado.',
                              key: const Key('me_pago_apagado'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        TextButton(
                          key: const Key('del_cuaderno'),
                          onPressed: _cuaderno,
                          child: const Text(
                            'Pasar del cuaderno',
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
