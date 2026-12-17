import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'contar_caja.dart';
import 'historial.dart';
import 'fiado_piezas.dart' show avisoNoPudeLeer, dos;
import 'monto.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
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
  const _Renglon(this.nombre, this.monto, {this.key, this.color, this.fuerte = false})
    : nota = false;
  const _Renglon.nota(this.nombre, {this.key})
    : monto = null,
      color = null,
      fuerte = false,
      nota = true;

  final String nombre;
  final String? monto;
  final Key? key;
  final Color? color;
  final bool fuerte;
  final bool nota;
}

class _CajaVista {
  const _CajaVista({
    required this.estado,
    required this.tocaAbrir,
    required this.esperada,
    required this.lineas,
    required this.desde,
    required this.noContaste,
    required this.conteo,
    required this.movimientos,
    required this.enQr,
    required this.porQr,
  });

  final EstadoCaja estado;

  /// El mismo paso que muestra Inicio. De noche, si se olvidó de abrir, toca cerrar.
  final bool tocaAbrir;
  final int? esperada;
  final List<_Renglon> lineas;
  final String? desde;
  final bool noContaste;
  final ({int centavos, int fecha})? conteo;
  final List<MovimientoVista> movimientos;
  final Set<String> enQr;
  final int porQr;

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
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
      final esperada = await libro.cajaEsperada();
      final armado = await _armar(libro, ahora, estado, conteosHoy);
      final desdeLista = ultimo == null ? 0 : ultimo.fecha + 1;
      final movimientos = await libro.movimientosEntre(desdeLista, ahora + 1);
      final qr = (await ref
              .read(estadisticasProvider)
              .historialEntre(desdeLista, ahora + 1))
          .where((v) => v.forma == 'qr')
          .toList();
      final porQr = (await libro.resumenEntre(armado.desdeQr, ahora + 1)).porQr;
      if (!mounted || token != _token) return;
      setState(() {
        _vista = _CajaVista(
          estado: estado,
          tocaAbrir:
              estado.tocaAbrir &&
              (estado.anterior == null ||
                  DateTime.fromMillisecondsSinceEpoch(ahora).hour < 18),
          esperada: esperada,
          lineas: armado.lineas,
          desde: armado.desde,
          noContaste: estado.tocaAbrir,
          conteo: ultimo,
          movimientos: movimientos,
          enQr: {for (final v in qr) v.clave},
          porQr: porQr,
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

    final esAnterior =
        inicio != null && !conteosHoy.any((c) => c.id == inicio!.id);
    if (empezoHoy && inicio != null) {
      lineas.add(
        _Renglon(
          'Empezaste con',
          textoDesdeCentavos(inicio.centavos),
          key: const Key('empece'),
        ),
      );
    } else if (inicio != null && !esAnterior) {
      final d = DateTime.fromMillisecondsSinceEpoch(inicio.fecha);
      claves.add('conteo_medio');
      lineas.add(
        _Renglon(
          'Contaste a las ${dos(d.hour)}:${dos(d.minute)}',
          textoDesdeCentavos(inicio.centavos),
          key: const Key('conteo_medio'),
        ),
      );
    } else if (inicio != null) {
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
      // Si no cuadró, la diferencia va a la vista: así la columna suma lo mismo que «Debería haber».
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
    await _efectivo(libro, cursor, ahora + 1, lineas, claves);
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
    void poner(String nombre, int centavos, String clave, String texto, Color color) {
      if (centavos <= 0) return;
      lineas.add(
        _Renglon(
          nombre,
          texto,
          key: claves.add(clave) ? Key(clave) : null,
          color: color,
        ),
      );
    }

    poner(
      'Vendiste en billetes',
      ventasB,
      'vendi',
      '+ ${textoDesdeCentavos(ventasB)}',
      Estilo.cobrar,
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
  }

  String _contaste(ConteoCajaVista c) {
    final d = DateTime.fromMillisecondsSinceEpoch(c.fecha);
    return 'Contaste ${textoDesdeCentavos(c.centavos)} a las ${dos(d.hour)}:${dos(d.minute)}';
  }

  Future<void> _ir(MomentoCaja momento) async {
    if (_contando) return;
    _contando = true;
    try {
      final r = await Navigator.push<ResultadoConteo>(
        context,
        MaterialPageRoute<ResultadoConteo>(
          builder: (_) => PantallaContarCaja(momento: momento),
        ),
      );
      if (!mounted || r == null) return;
      if (r.frase != null) setState(() => _resultado = r.frase);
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
          const EncabezadoPantalla(titulo: 'Caja de hoy'),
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
                      if (v.noContaste)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Text(
                            'No contaste a la mañana',
                            key: v.esperada == null
                                ? const Key('caja_esperada')
                                : const Key('no_contaste'),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      if (v.desde != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                          child: Text(
                            v.desde!,
                            key: const Key('desde_conteo'),
                            style: const TextStyle(
                              fontSize: 19,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      if (v.lineas.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Column(
                            children: [for (final r in v.lineas) _renglon(r)],
                          ),
                        ),
                      if (v.esperada != null) ...[
                        const Padding(
                          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                          child: Divider(color: Estilo.azul, thickness: 3),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                          child: _renglon(
                            _Renglon(
                              'Debería haber',
                              textoDesdeCentavos(v.esperada!),
                              key: const Key('caja_esperada'),
                              fuerte: true,
                            ),
                          ),
                        ),
                      ],
                      if (v.porQr > 0)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Text(
                            'Por QR: ${textoDesdeCentavos(v.porQr)} (no está en el cajón)',
                            key: const Key('por_qr'),
                            style: const TextStyle(
                              fontSize: 18,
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
                              fontWeight: FontWeight.w800,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      if (!v.estado.cerrada)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: FilledButton(
                            key: Key(
                              v.tocaAbrir ? 'abrir_caja' : 'cerrar_caja',
                            ),
                            style: botonGrande(Estilo.azul, Colors.white, letra: 26),
                            onPressed: () => _ir(
                              v.tocaAbrir
                                  ? MomentoCaja.abrir
                                  : MomentoCaja.cerrar,
                            ),
                            child: Text(
                              v.tocaAbrir
                                  ? 'Abrir la caja'
                                  : 'Cerrar la caja',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: OutlinedButton(
                          key: const Key('contar_ahora'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Estilo.azul,
                            minimumSize: Size.fromHeight(altoConLetra(context, 60)),
                            side: const BorderSide(color: Estilo.azul, width: 2),
                            textStyle: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onPressed: () => _ir(MomentoCaja.otro),
                          child: const Text('Contar ahora', textAlign: TextAlign.center),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: OutlinedButton(
                          key: const Key('ver_historial'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Estilo.azul,
                            minimumSize: Size.fromHeight(altoConLetra(context, 60)),
                            side: const BorderSide(color: Estilo.azul, width: 2),
                            textStyle: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onPressed: _abrirHistorial,
                          child: const Text(
                            'Ver lo que anoté',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      _tituloLista(
                        v.conteo == null
                            ? 'Lo anotado'
                            : 'Lo anotado desde que contaste',
                      ),
                      if (v.movimientos.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Nada todavía.',
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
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

  Widget _renglon(_Renglon r) {
    if (r.nota) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          r.nombre,
          key: r.key,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Estilo.textoOscuro,
          ),
        ),
      );
    }
    final estilo = TextStyle(
      fontSize: r.fuerte ? 22 : 21,
      fontWeight: FontWeight.w800,
      color: r.color ?? Estilo.textoOscuro,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              r.nombre,
              style: const TextStyle(fontSize: 21, color: Estilo.textoOscuro),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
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
