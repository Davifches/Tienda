import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/cajon.dart';
import '../dinero/dinero.dart';
import 'contar_caja.dart';
import 'historial.dart';
import 'fiado_piezas.dart' show avisoNoPudeLeer, dos;
import 'monto.dart';
import 'piezas/ayuda.dart';
import 'piezas/aviso_caja.dart';
import 'piezas/cajita.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/avisos.dart';
import 'piezas/estado_tienda.dart';
import 'piezas/estilo.dart';
import 'plata_caja.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

/// Caja de hoy: con cuánto empezó, lo que entró y salió, y lo que debería haber.
/// Si nunca se contó, no se asume 0.
class PantallaCajaHoy extends ConsumerStatefulWidget {
  const PantallaCajaHoy({super.key});

  @override
  ConsumerState<PantallaCajaHoy> createState() => _PantallaCajaHoyState();
}

class _Renglon {
  const _Renglon(
    this.nombre,
    this.monto, {
    this.key,
    this.color,
    this.aclaracion,
  }) : nota = false;
  const _Renglon.nota(this.nombre, {this.key})
    : monto = null,
      color = null,
      nota = true,
      aclaracion = null;

  final String nombre;
  final String? monto;
  final Key? key;
  final Color? color;
  final bool nota;

  /// Aclaración que no suma ni resta (el vuelto).
  final String? aclaracion;
}

class _CajaVista {
  const _CajaVista({
    required this.estado,
    required this.esperada,
    required this.lineas,
    required this.desde,
    required this.conteo,
    required this.movimientos,
    required this.enQr,
    required this.porQr,
    required this.antesDeVender,
    required this.tocaCerrar,
    required this.congelada,
    this.fraseCierre,
    this.avisoDespues,
    this.cajon,
    this.avisoCaja,
    this.horarios = '',
    this.plata = const [],
  });

  final EstadoCaja estado;
  final int? esperada;
  final List<_Renglon> lineas;
  final String? desde;
  final ({int centavos, int fecha})? conteo;
  final List<MovimientoVista> movimientos;
  final Set<String> enQr;
  final int porQr;

  /// Contó al abrir, antes de vender algo hoy (ni al contado ni fiado).
  final bool antesDeVender;

  /// El mismo paso que muestra Inicio.
  final bool tocaCerrar;

  /// Abrió y cerró: la columna queda en el cierre y no sigue sumando.
  final bool congelada;
  final String? fraseCierre;
  final String? avisoDespues;
  final Cajon? cajon;
  final String? avisoCaja;
  final String horarios;
  final List<PlataCajonVista> plata;

  bool esQr(MovimientoVista m) => enQr.contains(m.grupoId ?? m.id);

  List<MovimientoVista> get conBilletes => [
    for (final m in movimientos)
      if (mueveBilletes(m, qr: esQr(m))) m,
  ];

  List<MovimientoVista> get sinBilletes => [
    for (final m in movimientos)
      if (!mueveBilletes(m, qr: esQr(m))) m,
  ];
}

class _PantallaCajaHoyState extends ConsumerState<PantallaCajaHoy> {
  _CajaVista? _vista;
  String? _error;
  String? _resultado;
  int _token = 0;
  bool _anulando = false;
  bool _contando = false;
  late final AppLifecycleListener _alVolver;

  @override
  void initState() {
    super.initState();
    _alVolver = AppLifecycleListener(
      onResume: () {
        if (mounted) _cargar();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  @override
  void dispose() {
    _alVolver.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final token = ++_token;
    final libro = ref.read(libroProvider);
    final ahora = ref.read(relojProvider)();
    try {
      final estado = await libro.cajaDelDia();
      final (ini, _) = rangoDeHoy(ahora);
      final conteosHoy = await libro.conteosCajaEntre(ini, ahora + 1);
      final ultimo = await libro.ultimoConteoCaja();
      final enVivo = await libro.cajaEsperada();
      // Cerró después de abrir: se muestra lo contado al cierre, no lo de después.
      // Cerró sin abrir: ese conteo es el arranque y lo de después sigue sumando.
      final congelada = estado.apertura != null && estado.cierre != null;
      final armado = await _armar(libro, ahora, estado, conteosHoy, congelada);
      final tope = congelada ? estado.cierre!.fecha + 1 : ahora + 1;
      final desdeLista = ultimo == null ? 0 : ultimo.fecha + 1;
      final movimientos = await libro.movimientosEntre(desdeLista, ahora + 1);
      final qr = (await ref
              .read(estadisticasProvider)
              .historialEntre(desdeLista, ahora + 1))
          .where((v) => v.forma == 'qr')
          .toList();
      final porQr = (await libro.resumenEntre(armado.desdeQr, tope)).porQr;
      final cajon = congelada ? null : await libro.cajonEstimado();
      final avisoCaja = estado.tocaCerrar ? avisoDeCaja(enVivo, cajon) : null;
      final horarios = fraseHorarios(await libro.horariosDelDia());
      final plata = await libro.plataCajonEntre(desdeLista, ahora + 1);
      // Lo contado al abrir es de antes de la primera venta, salvo que ya hubiera vendido algo hoy.
      var antesDeVender = false;
      if (estado.apertura case final a?) {
        final previo = await libro.resumenEntre(ini, a.fecha + 1);
        antesDeVender = previo.ventas == 0 && previo.fiado == 0;
      }
      // De noche, si se olvidó de abrir, le toca cerrar: lo mismo que ofrece Inicio.
      final tocaCerrar =
          estado.tocaCerrar ||
          (estado.tocaAbrir &&
              estado.anterior != null &&
              DateTime.fromMillisecondsSinceEpoch(ahora).hour >= 18);
      String? fraseCierre;
      String? aviso;
      if (congelada) {
        final d = estado.cierre!.diferencia;
        if (d == null) {
          fraseCierre = null;
        } else if (d == 0) {
          fraseCierre = 'Está justo';
        } else if (d < 0) {
          fraseCierre = 'Faltaba ${textoDesdeCentavos(-d)}';
        } else {
          fraseCierre = 'Sobraba ${textoDesdeCentavos(d)}';
        }
        final neto = await libro.cajaEntre(estado.cierre!.fecha + 1, ahora + 1);
        if (neto != 0) {
          aviso =
              'Después de cerrar anotaste ${textoDesdeCentavos(neto.abs())}. '
              'Si seguís atendiendo, tocá Abrir otra vez.';
        }
      }
      if (!mounted || token != _token) return;
      setState(() {
        _vista = _CajaVista(
          estado: estado,
          esperada: congelada ? estado.cierre!.centavos : enVivo,
          lineas: armado.lineas,
          desde: armado.desde,
          conteo: ultimo,
          movimientos: movimientos,
          enQr: {for (final v in qr) v.clave},
          porQr: porQr,
          antesDeVender: antesDeVender,
          tocaCerrar: tocaCerrar,
          congelada: congelada,
          fraseCierre: fraseCierre,
          avisoDespues: aviso,
          cajon: cajon,
          avisoCaja: avisoCaja,
          horarios: horarios,
          plata: plata,
        );
        _error = null;
      });
    } catch (_) {
      if (!mounted || token != _token) return;
      setState(() => _error = avisoNoPudeLeer);
    }
  }

  Future<({List<_Renglon> lineas, String? desde, int desdeQr})> _armar(
    Libro libro,
    int ahora,
    EstadoCaja estado,
    List<ConteoCajaVista> conteosHoy,
    bool congelada,
  ) async {
    final lineas = <_Renglon>[];
    final claves = <String>{};
    final apertura = estado.apertura;
    ConteoCajaVista? inicio;
    var empezoHoy = false;
    var posteriores = <ConteoCajaVista>[];
    if (apertura != null) {
      inicio = apertura;
      empezoHoy = true;
      final i = conteosHoy.indexWhere((c) => c.id == apertura.id);
      posteriores = i < 0 ? <ConteoCajaVista>[] : conteosHoy.sublist(i + 1);
    } else if (conteosHoy.isNotEmpty) {
      inicio = conteosHoy.first;
      posteriores = conteosHoy.sublist(1);
    } else {
      inicio = estado.anterior;
    }
    if (congelada) {
      final cierre = estado.cierre!;
      posteriores = [
        for (final c in posteriores)
          if (c.fecha < cierre.fecha || c.id == cierre.id) c,
      ];
    }

    final esAnterior =
        inicio != null && !conteosHoy.any((c) => c.id == inicio!.id);
    // «Había» al abrir va en su tarjeta, con la clave empece. No entra otra vez acá.
    if (!empezoHoy && inicio != null && !esAnterior) {
      final d = DateTime.fromMillisecondsSinceEpoch(inicio.fecha);
      claves.add('conteo_medio');
      lineas.add(
        _Renglon(
          'Contaste a las ${dos(d.hour)}:${dos(d.minute)}',
          textoDesdeCentavos(inicio.centavos),
          key: const Key('conteo_medio'),
        ),
      );
    } else if (!empezoHoy && inicio != null) {
      lineas.add(
        _Renglon(
          'Había',
          textoDesdeCentavos(inicio.centavos),
          key: const Key('base_conteo'),
        ),
      );
    }

    var cursor = inicio == null ? 0 : inicio.fecha + 1;
    for (final c in posteriores) {
      await _efectivo(libro, cursor, c.fecha + 1, lineas, claves);
      _nota(lineas, claves, _contaste(c));
      // Si no cuadró, la diferencia va a la vista: así la columna suma lo mismo que «debería haber».
      final dif = c.diferencia ?? 0;
      if (dif != 0) {
        lineas.add(
          _Renglon(
            dif < 0 ? 'Faltaban' : 'Sobraban',
            '${dif < 0 ? '−' : '+'} ${textoDesdeCentavos(dif.abs())}',
            key: claves.add('diferencia') ? const Key('diferencia') : null,
            color: dif < 0 ? Estilo.deuda : Estilo.cobrar,
          ),
        );
      }
      cursor = c.fecha + 1;
    }
    final tope = congelada ? estado.cierre!.fecha + 1 : ahora + 1;
    await _efectivo(libro, cursor, tope, lineas, claves);
    return (
      lineas: lineas,
      desde: esAnterior ? _desdeCuando(inicio.fecha) : null,
      desdeQr: inicio == null ? 0 : inicio.fecha + 1,
    );
  }

  void _nota(List<_Renglon> lineas, Set<String> claves, String texto) {
    lineas.add(
      _Renglon.nota(
        texto,
        key: claves.add('conteo_medio') ? const Key('conteo_medio') : null,
      ),
    );
  }

  Future<void> _efectivo(
    Libro libro,
    int desde,
    int hasta,
    List<_Renglon> lineas,
    Set<String> claves,
  ) async {
    if (hasta <= desde) return;
    final m = await libro.resumenEntre(desde, hasta);
    final hist = await ref.read(estadisticasProvider).historialEntre(desde, hasta);
    final cobrosQr = hist
        .where((v) => v.forma == 'qr' && v.esCobro && !v.anulada)
        .fold<int>(0, (s, v) => s + v.totalCentavos);
    final ventasB = m.ventas - (m.porQr - cobrosQr);
    final cobrosB = m.cobros - cobrosQr;
    final vuelto = await libro.vueltoEntre(desde, hasta);
    void poner(
      String nombre,
      int centavos,
      String clave,
      String texto,
      Color color, {
      String? aclaracion,
    }) {
      if (centavos <= 0) return;
      lineas.add(
        _Renglon(
          nombre,
          texto,
          key: claves.add(clave) ? Key(clave) : null,
          color: color,
          aclaracion: aclaracion,
        ),
      );
    }

    poner(
      'Vendiste en billetes',
      ventasB,
      'vendi',
      '+ ${textoDesdeCentavos(ventasB)}',
      Estilo.cobrar,
      aclaracion: vuelto > 0
          ? 'Te dieron ${textoDesdeCentavos(ventasB + vuelto)} '
                'y diste ${textoDesdeCentavos(vuelto)} de vuelto'
          : null,
    );
    poner(
      'Te pagaron fiado',
      cobrosB,
      'cobros',
      '+ ${textoDesdeCentavos(cobrosB)}',
      Estilo.cobrar,
    );
    poner(
      'Compraste',
      m.compras,
      'compras',
      '− ${textoDesdeCentavos(m.compras)}',
      Estilo.deuda,
    );
    poner(
      'Gastaste',
      m.gastos,
      'gastos',
      '− ${textoDesdeCentavos(m.gastos)}',
      Estilo.deuda,
    );
    poner(
      'Pusiste plata',
      m.puso,
      'puso',
      '+ ${textoDesdeCentavos(m.puso)}',
      Estilo.cobrar,
    );
    poner(
      'Te devolvieron',
      m.devolvieron,
      'devolvieron',
      '+ ${textoDesdeCentavos(m.devolvieron)}',
      Estilo.cobrar,
    );
    poner(
      'Sacaste plata',
      m.saco,
      'saco',
      '− ${textoDesdeCentavos(m.saco)}',
      Estilo.deuda,
    );
    poner(
      'Prestaste',
      m.presto,
      'presto',
      '− ${textoDesdeCentavos(m.presto)}',
      Estilo.deuda,
    );
  }

  String _contaste(ConteoCajaVista c) {
    final d = DateTime.fromMillisecondsSinceEpoch(c.fecha);
    return 'Contaste ${textoDesdeCentavos(c.centavos)} a las ${dos(d.hour)}:${dos(d.minute)}';
  }

  Future<void> _ir(MomentoCaja momento) async {
    if (_contando) return;
    _contando = true;
    try {
      if (momento == MomentoCaja.abrir) {
        final decision = await decidirApertura(
          context,
          ref.read(libroProvider),
          ref.read(relojProvider)(),
        );
        if (!mounted) return;
        if (decision == DecisionApertura.misma) {
          refrescarTodo(ref);
          await _cargar();
          return;
        }
        if (decision == DecisionApertura.cancelar) return;
      }
      final r = await Navigator.push<ResultadoConteo>(
        context,
        MaterialPageRoute<ResultadoConteo>(
          builder: (_) => PantallaContarCaja(momento: momento),
        ),
      );
      if (!mounted) return;
      if (r?.frase != null) setState(() => _resultado = r!.frase);
      refrescarTodo(ref);
      await _cargar();
    } finally {
      _contando = false;
    }
  }

  Future<void> _anular(MovimientoVista m) async {
    if (_anulando) return;
    _anulando = true;
    try {
      await _anularUno(m);
    } finally {
      _anulando = false;
    }
  }

  Future<void> _anularUno(MovimientoVista m) async {
    final conteo = _vista?.conteo;
    final anterior =
        _vista?.esQr(m) != true &&
        conteo != null &&
        m.fecha != null &&
        m.fecha! <= conteo.fecha;
    final grupo = m.grupoId;
    final motivo = await pedirTexto(
      context,
      grupo == null
          ? '¿Por qué se anula?'
          : 'Se anula la venta entera. ¿Por qué?',
      'Anular',
    );
    if (motivo == null || motivo.trim().isEmpty || !mounted) return;
    try {
      final libro = ref.read(libroProvider);
      if (grupo != null) {
        await libro.anularGrupo(grupo, motivo);
      } else {
        await libro.anular(m.id, motivo);
      }
      refrescarTodo(ref);
      await _cargar();
      if (!mounted) return;
      if (!anterior) {
        avisar(
          context,
          grupo == null
              ? 'Anulado. Queda en el historial.'
              : 'Se anuló la venta entera. Queda en el historial.',
        );
        return;
      }
      final contar = await preguntarSiContarDeNuevo(context);
      if (contar && mounted) await _ir(MomentoCaja.otro);
    } on ReglaRota catch (e) {
      if (mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
    } catch (_) {
      if (mounted) {
        avisar(context, 'Eso ya está anulado.', tipo: TipoAviso.atencion);
        await _cargar();
      }
    }
  }

  Future<void> _pausa({required bool salio}) async {
    try {
      await ref.read(libroProvider).registrarPausa(salio: salio);
    } catch (_) {
      if (mounted) avisar(context, avisoNoPudeLeer, tipo: TipoAviso.error);
      return;
    }
    if (!mounted) return;
    refrescarTodo(ref);
    await _cargar();
  }

  Future<void> _irPlata() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const PantallaPlataCaja()),
    );
    if (!mounted) return;
    refrescarTodo(ref);
    await _cargar();
  }

  Future<void> _anularPlata(PlataCajonVista p) async {
    if (_anulando || p.anulada) return;
    _anulando = true;
    try {
      final conteo = _vista?.conteo;
      final anterior = conteo != null && p.fecha <= conteo.fecha;
      final motivo = await pedirTexto(context, '¿Por qué se anula?', 'Anular');
      if (motivo == null || motivo.trim().isEmpty || !mounted) return;
      try {
        await ref.read(libroProvider).anularPlataCajon(p.id, motivo);
        refrescarTodo(ref);
        await _cargar();
        if (!mounted) return;
        if (!anterior) {
          avisar(context, 'Anulado. Queda en el historial.');
          return;
        }
        final contar = await preguntarSiContarDeNuevo(context);
        if (contar && mounted) await _ir(MomentoCaja.otro);
      } on ReglaRota catch (e) {
        if (mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
      } catch (_) {
        if (mounted) {
          avisar(context, 'Eso ya está anulado.', tipo: TipoAviso.atencion);
          await _cargar();
        }
      }
    } finally {
      _anulando = false;
    }
  }

  Future<void> _abrirHistorial() async {
    final contar = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => const PantallaHistorial()),
    );
    if (!mounted) return;
    await _cargar();
    if (contar == true && mounted) await _ir(MomentoCaja.otro);
  }

  @override
  Widget build(BuildContext context) {
    final v = _vista;
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const EncabezadoPantalla(titulo: 'Caja de hoy', ayuda: Ayuda.cajaHoy),
          Expanded(
            child: v == null
                ? Center(
                    child: _error == null
                        ? const CircularProgressIndicator()
                        : Text(_error!),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      _fecha(),
                      _franja(v.estado),
                      if (v.horarios.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                          child: Text(
                            v.horarios,
                            key: const Key('horarios_hoy'),
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      if (v.avisoCaja != null)
                        Padding(
                          key: const Key('aviso_caja'),
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                          child: AvisoCaja(texto: v.avisoCaja!),
                        ),
                      if (v.estado.apertura != null) _alAbrir(v),
                      if (v.desde != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Text(
                            v.desde!,
                            key: const Key('desde_conteo'),
                            style: const TextStyle(
                              fontSize: 19,
                              height: 1.2,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      if (v.lineas.isNotEmpty)
                        _tarjeta(
                          v.estado.apertura != null
                              ? 'Desde que abriste'
                              : 'Desde que contaste',
                          [for (final r in v.lineas) _renglon(r)],
                        ),
                      if (v.esperada == null)
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: Text(
                            'Todavía no contaste. No sé cuánto hay.',
                            key: Key('caja_esperada'),
                            style: TextStyle(
                              fontSize: 26,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        )
                      else
                        _grande(v),
                      if (v.porQr > 0)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Text(
                            'Por QR: ${textoDesdeCentavos(v.porQr)} (no está en el cajón)',
                            key: const Key('por_qr'),
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.2,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      if (_resultado != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Text(
                            _resultado!,
                            key: const Key('resultado_conteo'),
                            style: const TextStyle(
                              fontSize: 28,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      _boton(v),
                      _atajos(),
                      _tituloLista(
                        v.conteo == null
                            ? 'Lo anotado'
                            : 'Lo anotado desde que contaste',
                      ),
                      if (v.movimientos.isEmpty && v.plata.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Nada todavía.',
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                      if (v.plata.isNotEmpty) ...[
                        _subtitulo('Pusiste, sacaste o prestaste'),
                        for (final p in v.plata) _filaPlata(p),
                      ],
                      if (v.conBilletes.isNotEmpty) ...[
                        _subtitulo('Entró o salió plata del cajón'),
                        for (final m in v.conBilletes) _fila(m),
                      ],
                      if (v.sinBilletes.isNotEmpty) ...[
                        _subtitulo('No tocó el cajón (QR, fiado, casa)'),
                        for (final m in v.sinBilletes) _fila(m),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _fecha() {
    final d = DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)());
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Text(
        fechaEntera(d),
        key: const Key('fecha_caja'),
        style: const TextStyle(
          fontSize: 22,
          height: 1.15,
          fontWeight: FontWeight.w800,
          color: Estilo.textoOscuro,
        ),
      ),
    );
  }

  Widget _franja(EstadoCaja estado) {
    final (fondo, tinta) = coloresEstadoTienda(estado);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: FranjaEstadoTienda(
        key: estado.tocaAbrir ? const Key('no_contaste') : const Key('estado_caja'),
        texto: fraseEstadoTienda(estado, grito: true),
        fondo: fondo,
        tinta: tinta,
      ),
    );
  }

  Widget _alAbrir(_CajaVista v) {
    final a = v.estado.apertura!;
    final d = DateTime.fromMillisecondsSinceEpoch(a.fecha);
    final billetes = textoBilletes(a.billetes);
    return _tarjeta('Al abrir · ${dos(d.hour)}:${dos(d.minute)}', [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Había',
              style: TextStyle(fontSize: 21, height: 1.2, color: Estilo.textoOscuro),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              textoDesdeCentavos(a.centavos),
              key: const Key('empece'),
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Estilo.textoOscuro,
              ),
            ),
          ),
        ],
      ),
      if (billetes != null) ...[
        const SizedBox(height: 4),
        Text(
          billetes,
          key: const Key('billetes_apertura'),
          style: const TextStyle(fontSize: 18, height: 1.25, color: Estilo.textoOscuro),
        ),
      ],
      if (v.antesDeVender) ...[
        const SizedBox(height: 6),
        const Text(
          'Antes de la primera venta',
          key: Key('antes_de_vender'),
          style: TextStyle(fontSize: 18, height: 1.25, color: Estilo.textoOscuro),
        ),
      ],
    ]);
  }

  Widget _tarjeta(String titulo, List<Widget> hijos) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 20,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: Estilo.azul,
              ),
            ),
            const SizedBox(height: 8),
            ...hijos,
          ],
        ),
      ),
    ),
  );

  Widget _grande(_CajaVista v) {
    final cierre = v.estado.cierre;
    final billetes = v.congelada && cierre != null ? textoBilletes(cierre.billetes) : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            v.congelada ? 'Contaste' : 'Ahora debería haber',
            style: const TextStyle(
              fontSize: 22,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: Estilo.textoOscuro,
            ),
          ),
          Text(
            textoDesdeCentavos(v.esperada!),
            key: const Key('caja_esperada'),
            style: const TextStyle(
              fontSize: 36,
              height: 1.05,
              fontWeight: FontWeight.w800,
              color: Estilo.textoOscuro,
            ),
          ),
          if (billetes != null) ...[
            const SizedBox(height: 4),
            Text(
              billetes,
              key: const Key('billetes_cierre'),
              style: const TextStyle(fontSize: 18, height: 1.25, color: Estilo.textoOscuro),
            ),
          ],
          if (v.fraseCierre != null) ...[
            const SizedBox(height: 4),
            Text(
              v.fraseCierre!,
              key: const Key('frase_cierre'),
              style: const TextStyle(
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: Estilo.textoOscuro,
              ),
            ),
          ],
          if (v.avisoDespues != null) ...[
            const SizedBox(height: 8),
            Text(
              v.avisoDespues!,
              key: const Key('despues_de_cerrar'),
              style: const TextStyle(fontSize: 18, height: 1.25, color: Estilo.textoOscuro),
            ),
          ],
          if (!v.congelada && v.esperada != null) ...[
            const SizedBox(height: 12),
            Cajita(cajon: v.cajon),
            const SizedBox(height: 6),
            const Text(
              'Más o menos: si no coincide, contá la caja.',
              key: Key('cajita_aclaracion'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, height: 1.25, color: Estilo.textoOscuro),
            ),
          ],
        ],
      ),
    );
  }

  Widget _boton(_CajaVista v) {
    final cerrar = v.tocaCerrar;
    final abierta = v.estado.tocaCerrar;
    final afuera = v.estado.afueraDesde != null;
    final texto = v.estado.cerrada
        ? 'Abrir otra vez'
        : cerrar
        ? 'Cerrar'
        : 'Abrir';
    final principal = FilledButton(
      key: Key(afuera ? 'ya_volvi' : cerrar ? 'cerrar_caja' : 'abrir_caja'),
      style: botonGrande(Estilo.azul, Colors.white, letra: 26),
      onPressed: afuera
          ? () => _pausa(salio: false)
          : () => _ir(cerrar ? MomentoCaja.cerrar : MomentoCaja.abrir),
      child: Text(afuera ? 'Ya volví' : texto, textAlign: TextAlign.center),
    );
    final poner = FilledButton(
      key: const Key('poner_sacar'),
      style: botonGrande(Colors.white, Estilo.azul, letra: 22).copyWith(
        side: const WidgetStatePropertyAll(BorderSide(color: Estilo.azul, width: 2)),
      ),
      onPressed: _irPlata,
      child: const Text('Poner o sacar plata', textAlign: TextAlign.center),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          poner,
          const SizedBox(height: 10),
          if (afuera) ...[
            principal,
            const SizedBox(height: 8),
            const Text(
              'No hace falta contar la plata.',
              key: Key('sin_contar'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, height: 1.25, color: Estilo.textoOscuro),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('cerrar_caja'),
              style: botonGrande(Colors.white, Estilo.azul, letra: 22).copyWith(
                side: const WidgetStatePropertyAll(
                  BorderSide(color: Estilo.azul, width: 2),
                ),
              ),
              onPressed: () => _ir(MomentoCaja.cerrar),
              child: const Text('Cerrar', textAlign: TextAlign.center),
            ),
          ] else if (abierta) ...[
            principal,
            const SizedBox(height: 10),
            FilledButton(
              key: const Key('salgo_un_rato'),
              style: botonGrande(Colors.white, Estilo.azul, letra: 22).copyWith(
                side: const WidgetStatePropertyAll(
                  BorderSide(color: Estilo.azul, width: 2),
                ),
              ),
              onPressed: () => _pausa(salio: true),
              child: const Text('Salgo un rato', textAlign: TextAlign.center),
            ),
          ] else
            principal,
        ],
      ),
    );
  }

  Widget _atajos() => Padding(
    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
    child: Row(
      children: [
        Expanded(
          child: TextButton(
            key: const Key('contar_ahora'),
            style: TextButton.styleFrom(
              foregroundColor: Estilo.azul,
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            onPressed: () => _ir(MomentoCaja.otro),
            child: const Text('Contar sin cerrar', textAlign: TextAlign.center),
          ),
        ),
        Expanded(
          child: TextButton(
            key: const Key('ver_historial'),
            style: TextButton.styleFrom(
              foregroundColor: Estilo.azul,
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            onPressed: _abrirHistorial,
            child: const Text('Ver lo que anoté', textAlign: TextAlign.center),
          ),
        ),
      ],
    ),
  );

  Widget _renglon(_Renglon r) {
    if (r.nota) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          r.nombre,
          key: r.key,
          style: const TextStyle(
            fontSize: 20,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: Estilo.textoOscuro,
          ),
        ),
      );
    }
    final estilo = TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w800,
      height: 1.15,
      color: r.color ?? Estilo.textoOscuro,
    );
    final fila = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              r.nombre,
              style: const TextStyle(fontSize: 21, height: 1.2, color: Estilo.textoOscuro),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              r.monto!,
              key: r.key,
              textAlign: TextAlign.end,
              style: estilo,
            ),
          ),
        ],
      ),
    );
    if (r.aclaracion == null) return fila;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        fila,
        Text(
          r.aclaracion!,
          style: const TextStyle(fontSize: 18, height: 1.25, color: Estilo.textoOscuro),
        ),
      ],
    );
  }

  Widget _tituloLista(String texto) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: Estilo.azul,
      ),
    ),
  );

  Widget _subtitulo(String texto) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    child: Text(
      texto,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: Estilo.textoOscuro,
      ),
    ),
  );

  static const _dias = ['lun', 'mar', 'mié', 'jue', 'vie', 'sáb', 'dom'];
  static const _diasLargos = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static String _hora(DateTime d) => '${dos(d.hour)}:${dos(d.minute)}';

  String _desdeCuando(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final hoy = DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)());
    bool es(DateTime x) => x.year == d.year && x.month == d.month && x.day == d.day;
    if (es(hoy)) return 'Desde que contaste hoy a las ${_hora(d)}';
    final mes = d.month == hoy.month && d.year == hoy.year
        ? ''
        : ' de ${_meses[d.month - 1]}${d.year == hoy.year ? '' : ' de ${d.year}'}';
    return 'Desde que contaste el ${_diasLargos[d.weekday - 1]} ${d.day}$mes';
  }

  static const _meses = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  static String _cuando(int? ms) {
    if (ms == null) return 'sin día';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${_dias[d.weekday - 1]} ${d.day} · ${_hora(d)}';
  }

  String _tituloPlata(PlataCajonVista p) {
    final base = switch (p.que) {
      QuePlata.puso => 'Pusiste plata',
      QuePlata.saco => 'Sacaste plata',
      QuePlata.presto => 'Prestaste',
      QuePlata.devolvio => 'Te devolvieron',
    };
    final extra = p.cuenta ?? (p.nota != null && p.nota!.trim().isNotEmpty ? p.nota!.trim() : null);
    if (extra == null) return base;
    return '$base · $extra';
  }

  Widget _filaPlata(PlataCajonVista p) {
    final hora = _hora(DateTime.fromMillisecondsSinceEpoch(p.fecha));
    return ListTile(
      key: Key('plata_${p.id}'),
      title: Text(
        _tituloPlata(p),
        style: TextStyle(
          fontSize: 20,
          decoration: p.anulada ? TextDecoration.lineThrough : null,
          color: Estilo.textoOscuro,
        ),
      ),
      subtitle: Text(
        p.anulada
            ? '$hora · anulado'
            : '$hora · ${textoDesdeCentavos(p.centavos)}',
        style: const TextStyle(fontSize: 18),
      ),
      trailing: p.anulada
          ? null
          : TextButton(
              key: Key('anular_${p.id}'),
              style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
              onPressed: () => _anularPlata(p),
              child: const Text(
                'Anular',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
    );
  }

  Widget _fila(MovimientoVista m) {
    return ListTile(
      title: Text(
        _titulo(m, _vista?.esQr(m) ?? false),
        style: TextStyle(
          fontSize: 20,
          decoration: m.anulado ? TextDecoration.lineThrough : null,
          color: Estilo.textoOscuro,
        ),
      ),
      subtitle: Text(
        '${_cuando(m.fecha)} · ${m.anulado ? 'anulado' : textoDesdeCentavos(m.montoCentavos)}',
        style: const TextStyle(fontSize: 18),
      ),
      trailing: m.anulado
          ? null
          : TextButton(
              key: Key('anular_${m.id}'),
              style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
              onPressed: () => _anular(m),
              child: const Text(
                'Anular',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ),
    );
  }

  String _titulo(MovimientoVista m, bool enQr) {
    final base = switch (m.tipo) {
      'venta' => enQr ? 'Venta en QR' : 'Venta',
      'fiado' => 'Fiado',
      'consumo_propio' => 'Para la casa',
      'cobro' => enQr ? 'Me pagó en QR' : 'Me pagó',
      'compra' => 'Compra',
      'gasto' => 'Gasto',
      _ => m.tipo,
    };
    final partes = [
      if (m.cuenta != null) m.cuenta!,
      if (m.cantidad != null && m.producto != null)
        m.producto == 'Varios' ? 'Otra cosa' : '${m.cantidad} ${nombreVisible(m.producto!)}',
      if (m.producto != null && m.cantidad == null) nombreVisible(m.producto!),
      if (m.nota != null && m.nota!.trim().isNotEmpty) m.nota!.trim(),
    ];
    if (partes.isEmpty) return base;
    return '$base · ${partes.join(' · ')}';
  }
}
