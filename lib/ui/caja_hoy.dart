import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'historial.dart';
import 'fiado_piezas.dart' show avisoNoPudeLeer, dos;
import 'monto.dart';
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

class _CajaVista {
  const _CajaVista({
    required this.conteo,
    required this.mov,
    required this.esperada,
    required this.movimientos,
    required this.enQr,
    required this.cobrosQr,
  });

  final ({int centavos, int fecha})? conteo;
  final Resumen mov;
  final int? esperada;
  final List<MovimientoVista> movimientos;

  /// Claves (grupo, o id si no tiene grupo) de lo que se pagó en QR.
  final Set<String> enQr;

  /// La parte de [Resumen.porQr] que son pagos de fiado; el resto son ventas.
  final int cobrosQr;

  bool esQr(MovimientoVista m) => enQr.contains(m.grupoId ?? m.id);

  /// Lo que mueve billetes del cajón: ventas y pagos en billetes, compras y gastos.
  List<MovimientoVista> get conBilletes => [
    for (final m in movimientos)
      if (mueveBilletes(m, qr: esQr(m))) m,
  ];

  /// Lo que no toca el cajón: QR, fiado y lo de la casa.
  List<MovimientoVista> get sinBilletes => [
    for (final m in movimientos)
      if (!mueveBilletes(m, qr: esQr(m))) m,
  ];

  /// Las líneas de la cuenta son solo billetes, para que sumadas den «Debería haber».
  int get ventasBilletes => mov.ventas - (mov.porQr - cobrosQr);
  int get cobrosBilletes => mov.cobros - cobrosQr;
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
      final conteo = await libro.ultimoConteoCaja();
      final desde = conteo == null ? 0 : conteo.fecha + 1;
      final mov = await libro.resumenEntre(desde, ahora + 1);
      final esperada = await libro.cajaEsperada();
      // «Lo anotado» es el MISMO tramo que el número de arriba: desde el último conteo.
      final movimientos = await libro.movimientosEntre(desde, ahora + 1);
      final qr = (await ref.read(estadisticasProvider).historialEntre(desde, ahora + 1))
          .where((v) => v.forma == 'qr')
          .toList();
      if (!mounted || token != _token) return;
      setState(() {
        _vista = _CajaVista(
          conteo: conteo,
          mov: mov,
          esperada: esperada,
          movimientos: movimientos,
          enQr: {for (final v in qr) v.clave},
          cobrosQr: qr
              .where((v) => v.esCobro && !v.anulada && v.fecha >= desde)
              .fold<int>(0, (s, v) => s + v.totalCentavos),
        );
        _error = null;
      });
    } catch (_) {
      if (!mounted || token != _token) return;
      setState(() => _error = avisoNoPudeLeer);
    }
  }

  Future<void> _contar() async {
    if (_contando) return; // un segundo toque no abre otra pantalla de conteo
    _contando = true;
    try {
      await _contarUna();
    } finally {
      _contando = false;
    }
  }

  Future<void> _contarUna() async {
    final escrito = await Navigator.push<int>(
      context,
      MaterialPageRoute<int>(
        builder: (_) => const PantallaEscribirMonto(
          titulo: 'Contar la plata',
          ayuda: 'Escribí lo que hay. Si no hay nada, poné 0.',
          boton: 'Anotar el conteo',
          botonKey: Key('anotar_conteo'),
        ),
      ),
    );
    if (escrito == null || !mounted) return;
    if (escrito < 0) return;
    final libro = ref.read(libroProvider);
    final antes = await libro.cajaEsperada();
    try {
      await libro.registrarConteoCaja(escrito);
    } on ReglaRota catch (e) {
      if (mounted) _aviso(e.mensaje);
      return;
    }
    refrescarTodo(ref);
    final mensaje = antes == null
        ? 'Anotado. La caja empieza con ${textoDesdeCentavos(escrito)}.'
        : _frase(diferenciaCaja(contado: escrito, esperado: antes));
    if (!mounted) return;
    setState(() => _resultado = mensaje);
    await _cargar();
  }

  String _frase(int diferencia) {
    if (diferencia == 0) return 'Está justo';
    if (diferencia < 0) return 'Falta ${textoDesdeCentavos(-diferencia)}';
    return 'Sobra ${textoDesdeCentavos(diferencia)}';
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
    // Lo pagado en QR nunca estuvo en la caja: anularlo no obliga a contar de nuevo.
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
        _aviso(
          grupo == null
              ? 'Anulado. Queda en el historial.'
              : 'Se anuló la venta entera. Queda en el historial.',
        );
        return;
      }
      final contar = await preguntarSiContarDeNuevo(context);
      if (contar && mounted) await _contar();
    } on ReglaRota catch (e) {
      if (mounted) _aviso(e.mensaje);
    } catch (_) {
      // Un segundo Anular choca con el índice de la base: no se rompe la pantalla.
      if (mounted) {
        _aviso('Eso ya está anulado.');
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
    // Allá se pudo anular algo.
    await _cargar();
    if (contar == true && mounted) await _contar();
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
    );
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
                      _encabezado(v),
                      if (v.conteo != null) _desglose(v),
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
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: FilledButton(
                          key: const Key('contar_la_plata'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Estilo.azul,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(80),
                            textStyle: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _contar,
                          child: const Text('Contar la plata'),
                        ),
                      ),
                      if (v.mov.porQr > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Text(
                            'Por QR: ${textoDesdeCentavos(v.mov.porQr)}. No está en la caja.',
                            key: const Key('por_qr'),
                            style: const TextStyle(
                              fontSize: 18,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      if (v.mov.fiado > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Text(
                            'Fiado: ${textoDesdeCentavos(v.mov.fiado)}. No está en la caja.',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      if (v.mov.consumoPropio > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Text(
                            'Para la casa: ${textoDesdeCentavos(v.mov.consumoPropio)}. No está en la caja.',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: OutlinedButton(
                          key: const Key('ver_historial'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Estilo.azul,
                            minimumSize: const Size.fromHeight(64),
                            side: const BorderSide(
                              color: Estilo.azul,
                              width: 2,
                            ),
                            textStyle: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _abrirHistorial,
                          child: const Text('Ver historial'),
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

  Widget _encabezado(_CajaVista v) {
    final conocida = v.esperada != null;
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: conocida
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Debería haber',
                  style: TextStyle(fontSize: 21, color: Estilo.textoOscuro),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    textoDesdeCentavos(v.esperada!),
                    key: const Key('caja_esperada'),
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w800,
                      color: Estilo.textoOscuro,
                    ),
                  ),
                ),
                if (v.conteo != null)
                  Text(
                    'Plata del cajón. ${_desdeCuando(v.conteo!.fecha)}',
                    key: const Key('desde_conteo'),
                    style: const TextStyle(fontSize: 19, color: Estilo.textoOscuro),
                  ),
              ],
            )
          : const Text(
              'Contá la plata para empezar',
              key: Key('caja_esperada'),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Estilo.textoOscuro,
              ),
            ),
    );
  }

  Widget _desglose(_CajaVista v) {
    final c = v.conteo!;
    final m = v.mov;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          _linea(
            'Empecé con',
            textoDesdeCentavos(c.centavos),
            key: const Key('empece'),
          ),
          if (v.ventasBilletes > 0)
            _linea(
              'Vendí',
              '+ ${textoDesdeCentavos(v.ventasBilletes)}',
              key: const Key('vendi'),
              color: Estilo.cobrar,
            ),
          if (v.cobrosBilletes > 0)
            _linea(
              'Me pagaron fiado',
              '+ ${textoDesdeCentavos(v.cobrosBilletes)}',
              key: const Key('cobros'),
              color: Estilo.cobrar,
            ),
          if (m.compras > 0)
            _linea(
              'Compré mercadería',
              '− ${textoDesdeCentavos(m.compras)}',
              key: const Key('compras'),
              color: Estilo.deuda,
            ),
          if (m.gastos > 0)
            _linea(
              'Gasté',
              '− ${textoDesdeCentavos(m.gastos)}',
              key: const Key('gastos'),
              color: Estilo.deuda,
            ),
          const Divider(color: Estilo.azul, thickness: 3),
          _linea(
            'Debería haber',
            textoDesdeCentavos(v.esperada ?? c.centavos),
            fuerte: true,
          ),
        ],
      ),
    );
  }

  Widget _linea(
    String nombre,
    String monto, {
    Key? key,
    Color? color,
    bool fuerte = false,
  }) {
    final estilo = TextStyle(
      fontSize: fuerte ? 22 : 21,
      fontWeight: FontWeight.w800,
      color: color ?? Estilo.textoOscuro,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              nombre,
              style: const TextStyle(fontSize: 21, color: Estilo.textoOscuro),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              monto,
              key: key,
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

  /// «Desde que contaste el lunes 14» (o «hoy», «ayer»): el tramo que suma el número de arriba.
  String _desdeCuando(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final hoy = DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)());
    final ayer = DateTime(hoy.year, hoy.month, hoy.day - 1);
    bool es(DateTime x) => x.year == d.year && x.month == d.month && x.day == d.day;
    if (es(hoy)) return 'Desde que contaste hoy a las ${_hora(d)}';
    if (es(ayer)) return 'Desde que contaste ayer a las ${_hora(d)}';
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

  /// «lun 14 · 15:30»: cada fila dice cuándo se anotó.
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
        '${m.cantidad} ${m.producto}',
      if (m.producto != null && m.cantidad == null) m.producto!,
      if (m.nota != null && m.nota!.trim().isNotEmpty) m.nota!.trim(),
    ];
    if (partes.isEmpty) return base;
    return '$base · ${partes.join(' · ')}';
  }
}
