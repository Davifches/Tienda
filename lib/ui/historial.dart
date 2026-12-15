import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/historial.dart';
import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'monto.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

/// Aviso después de anular algo que ya estaba dentro del último conteo (D-40):
/// la app no sabe si salió plata. true = quiere contar ahora.
Future<bool> preguntarSiContarDeNuevo(BuildContext context) async {
  final contar = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text(
        'Contá la plata de nuevo',
        style: TextStyle(fontSize: 24),
      ),
      actions: [
        TextButton(
          key: const Key('ahora_no'),
          style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Ahora no', style: TextStyle(fontSize: 20)),
        ),
        FilledButton(
          key: const Key('contar_desde_aviso'),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Contar la plata', style: TextStyle(fontSize: 20)),
        ),
      ],
    ),
  );
  return contar ?? false;
}

String _hora(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(d.hour)}:${dos(d.minute)}';
}

String _como(ComoPago c) => switch (c) {
  ComoPago.billetes => 'Billetes',
  ComoPago.qr => 'QR',
  ComoPago.fiado => 'Fiado',
};

Color _color(ComoPago c) => switch (c) {
  ComoPago.billetes => Estilo.cobrar,
  ComoPago.qr => Estilo.azul,
  ComoPago.fiado => Estilo.deuda,
};

String _nombre(RenglonHistorial r) =>
    r.suelto ? 'Monto suelto' : r.producto ?? 'Sin producto';

String _titulo(VentaHistorial v) {
  if (v.esCobro) return 'Me pagó ${v.cliente ?? 'fiado'}';
  final resto = v.renglones.length - 1;
  final primero = _nombre(v.renglones.first);
  return resto == 0 ? primero : '$primero y $resto más';
}

/// Historial: las ventas de un día, con hora, total y cómo pagaron. Se abre desde Caja de hoy.
///
/// Vuelve con `true` si, al anular algo, ella pidió contar la plata de nuevo.
class PantallaHistorial extends ConsumerStatefulWidget {
  const PantallaHistorial({super.key});

  @override
  ConsumerState<PantallaHistorial> createState() => _PantallaHistorialState();
}

class _PantallaHistorialState extends ConsumerState<PantallaHistorial> {
  /// Un momento del día que se mira. Empieza en hoy.
  late int _momento = ref.read(relojProvider)();

  /// NULL = Todo.
  ComoPago? _filtro;
  Historial? _historial;
  int? _anterior, _siguiente;
  bool _error = false;
  int _token = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final token = ++_token;
    final libro = ref.read(libroProvider);
    final (desde, hasta) = rangoDeHoy(_momento);
    try {
      final historial = await libro.historialEntre(desde, hasta);
      final anterior = await libro.ventaAntesDe(desde);
      final siguiente = await libro.ventaDesde(hasta);
      if (!mounted || token != _token) return;
      setState(() {
        _historial = historial;
        _anterior = anterior;
        _siguiente = siguiente;
        _error = false;
      });
    } catch (_) {
      if (!mounted || token != _token) return;
      setState(() => _error = true);
    }
  }

  void _irA(int momento) {
    setState(() {
      _momento = momento;
      _historial = null;
      _anterior = null;
      _siguiente = null;
    });
    _cargar();
  }

  Future<void> _abrir(VentaHistorial v) async {
    final contar = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(builder: (_) => PantallaVentaHecha(venta: v)),
    );
    if (contar == null || !mounted) return;
    if (contar) {
      Navigator.pop(context, true);
      return;
    }
    await _cargar();
  }

  String _dia() {
    const dias = [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ];
    const meses = [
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
    final d = DateTime.fromMillisecondsSinceEpoch(_momento);
    final hoy = DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)());
    final nombre = '${dias[d.weekday - 1]} ${d.day}';
    bool es(DateTime x) =>
        x.year == d.year && x.month == d.month && x.day == d.day;
    if (es(hoy)) return 'Hoy, $nombre';
    if (es(DateTime(hoy.year, hoy.month, hoy.day - 1))) return 'Ayer, $nombre';
    final anio = d.year == hoy.year ? '' : ' de ${d.year}';
    final texto = '$nombre de ${meses[d.month - 1]}$anio';
    return texto[0].toUpperCase() + texto.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const EncabezadoPantalla(titulo: 'Historial'),
          Expanded(child: _cuerpo()),
        ],
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                _botonDia('Día anterior', const Key('dia_anterior'), _anterior),
                const SizedBox(width: 8),
                _botonDia(
                  'Día siguiente',
                  const Key('dia_siguiente'),
                  _siguiente,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Salta al día con ventas más cercano. Apagado si no hay ninguno para ese lado.
  Widget _botonDia(String texto, Key key, int? destino) => Expanded(
    child: OutlinedButton(
      key: key,
      style: OutlinedButton.styleFrom(
        foregroundColor: Estilo.azul,
        minimumSize: const Size(0, 64),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: destino == null ? null : () => _irA(destino),
      child: Text(texto, textAlign: TextAlign.center),
    ),
  );

  Widget _cuerpo() {
    if (_error) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No pude leer el historial.',
            style: TextStyle(fontSize: 22),
          ),
        ),
      );
    }
    final h = _historial;
    if (h == null) return const Center(child: CircularProgressIndicator());
    final lista = h.de(_filtro);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _filtros(h)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              _dia(),
              key: const Key('dia_historial'),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Estilo.textoOscuro,
              ),
            ),
          ),
        ),
        if (lista.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Nada anotado.', style: TextStyle(fontSize: 20)),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
          sliver: SliverList.builder(
            itemCount: lista.length,
            itemBuilder: (_, i) =>
                _FilaVenta(venta: lista[i], alTocar: () => _abrir(lista[i])),
          ),
        ),
      ],
    );
  }

  /// Cada filtro lleva su total del día, así se ve todo sin tocar nada.
  Widget _filtros(Historial h) {
    Widget filtro(String texto, int total, ComoPago? como) {
      final activo = _filtro == como;
      return Expanded(
        child: Semantics(
          selected: activo,
          child: FilledButton(
            key: Key('filtro_${como?.name ?? 'todo'}'),
            style: FilledButton.styleFrom(
              backgroundColor: activo ? Estilo.azul : Estilo.fondo,
              foregroundColor: activo ? Colors.white : Estilo.azul,
              minimumSize: const Size(0, 68),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => setState(() => _filtro = como),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  texto,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    // El elegido no se distingue solo por el color.
                    decoration: activo ? TextDecoration.underline : null,
                    decorationColor: Colors.white,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    textoDesdeCentavos(total),
                    key: Key('total_${como?.name ?? 'todo'}'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              filtro('Todo', h.vendido, null),
              const SizedBox(width: 8),
              filtro('Billetes', h.total(ComoPago.billetes), ComoPago.billetes),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              filtro('QR', h.total(ComoPago.qr), ComoPago.qr),
              const SizedBox(width: 8),
              filtro('Fiado', h.total(ComoPago.fiado), ComoPago.fiado),
            ],
          ),
          if (h.cobrado > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                'Te pagaron de fiado ${textoDesdeCentavos(h.cobrado)}. '
                'Está en Billetes o en QR, no en Todo.',
                key: const Key('aclara_cobros'),
                style: const TextStyle(fontSize: 18, color: Estilo.textoOscuro),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilaVenta extends StatelessWidget {
  const _FilaVenta({required this.venta, required this.alTocar});

  final VentaHistorial venta;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final v = venta;
    final raya = v.anulada ? TextDecoration.lineThrough : null;
    final detalle = [
      _hora(v.fecha),
      if (v.como == ComoPago.fiado && v.cliente != null) v.cliente!,
      if (v.anulada) 'Anulada: ${v.motivo ?? ''}',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('venta_${v.clave}'),
          onTap: alTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _titulo(v),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            color: Estilo.textoOscuro,
                            decoration: raya,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          detalle,
                          style: TextStyle(
                            fontSize: 18,
                            color: v.anulada
                                ? Estilo.deuda
                                : Estilo.textoOscuro,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        textoDesdeCentavos(v.montoVisible),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Estilo.textoOscuro,
                          decoration: raya,
                        ),
                      ),
                      Text(
                        _como(v.como),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _color(v.como),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Una venta del historial: sus productos y «Anular». Nada se modifica: se anula con motivo.
///
/// Vuelve con NULL si no cambió nada, `false` si se anuló y `true` si además hay que contar la plata.
class PantallaVentaHecha extends ConsumerStatefulWidget {
  const PantallaVentaHecha({super.key, required this.venta});

  final VentaHistorial venta;

  @override
  ConsumerState<PantallaVentaHecha> createState() => _PantallaVentaHechaState();
}

class _PantallaVentaHechaState extends ConsumerState<PantallaVentaHecha> {
  bool _anulando = false;

  Future<void> _anular() async {
    if (_anulando) return;
    _anulando = true;
    try {
      await _anularVenta();
    } finally {
      _anulando = false;
    }
  }

  Future<void> _anularVenta() async {
    final v = widget.venta;
    final libro = ref.read(libroProvider);
    final motivo = await pedirTexto(context, '¿Por qué se anula?', 'Anular');
    if (motivo == null || motivo.trim().isEmpty || !mounted) return;
    final avisos = ScaffoldMessenger.of(context);
    void decir(String texto) => avisos.showSnackBar(
      SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
    );
    try {
      final grupo = v.grupoId;
      if (grupo != null) {
        await libro.anularGrupo(grupo, motivo);
      } else {
        await libro.anular(v.movimientoId, motivo);
      }
    } catch (e) {
      // Ya estaba anulada (por ejemplo, desde Caja): la base no deja anular dos veces.
      decir(e is ReglaRota ? e.mensaje : 'Eso ya está anulado.');
      if (mounted) Navigator.pop(context, false);
      return;
    }
    if (!mounted) return;
    refrescarTodo(ref);
    final conteo = await libro.ultimoConteoCaja();
    if (!mounted) return;
    // Solo los billetes estuvieron en la caja: un QR o un fiado no obligan a contar (D-40).
    final contada =
        v.como == ComoPago.billetes &&
        conteo != null &&
        v.fecha <= conteo.fecha;
    if (!contada) {
      decir('Anulado. Queda tachado en el historial.');
      Navigator.pop(context, false);
      return;
    }
    final contar = await preguntarSiContarDeNuevo(context);
    if (mounted) Navigator.pop(context, contar);
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.venta;
    const texto = TextStyle(fontSize: 20, color: Estilo.textoOscuro);
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          EncabezadoPantalla(titulo: v.esCobro ? 'Pago de fiado' : 'Venta'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                _resumen(v, texto),
                if (!v.esCobro)
                  for (final r in v.renglones) _renglon(r, texto),
              ],
            ),
          ),
          if (!v.anulada) _botonAnular(v),
        ],
      ),
    );
  }

  Widget _resumen(VentaHistorial v, TextStyle texto) => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            textoDesdeCentavos(v.montoVisible),
            key: const Key('total_venta'),
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: Estilo.textoOscuro,
              decoration: v.anulada ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
        Text(
          '${_hora(v.fecha)} · ${_como(v.como)}',
          key: const Key('como_pago'),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _color(v.como),
          ),
        ),
        if (v.cliente != null) Text(v.cliente!, style: texto),
        if (v.anulada)
          Text(
            'Anulada: ${v.motivo ?? ''}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Estilo.deuda,
            ),
          ),
      ],
    ),
  );

  Widget _renglon(RenglonHistorial r, TextStyle base) {
    final texto = base.copyWith(
      decoration: r.anulado ? TextDecoration.lineThrough : null,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              r.suelto || r.cantidad == null
                  ? _nombre(r)
                  : '${r.cantidad} ${_nombre(r)}',
              style: texto,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            textoDesdeCentavos(r.montoCentavos),
            style: texto.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _botonAnular(VentaHistorial v) => Material(
    color: Colors.white,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: OutlinedButton(
          key: const Key('anular_venta'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Estilo.deuda,
            minimumSize: const Size.fromHeight(64),
            side: const BorderSide(color: Estilo.deuda, width: 2),
            textStyle: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: _anular,
          child: Text(v.esCobro ? 'Anular este pago' : 'Anular esta venta'),
        ),
      ),
    ),
  );
}
