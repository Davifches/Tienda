import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/estadisticas.dart';
import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'monto.dart';
import 'piezas/ayuda.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';
import 'todo_vendido.dart';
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

const _diasLargos = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];
const _mesesLargos = [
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

String _fechaLarga(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  final dia = _diasLargos[d.weekday - 1];
  final texto = '$dia ${d.day} de ${_mesesLargos[d.month - 1]} de ${d.year} · ${_hora(ms)}';
  return texto[0].toUpperCase() + texto.substring(1);
}

/// «2 × Bs 13,00 = Bs 26,00». Sin cantidad o sin precio, no se arma.
String? _ecuacion(LineaHistorial l) {
  final n = l.cantidad;
  final precio = l.precioCentavos;
  if (n == null || precio == null || n <= 0) return null;
  return '$n × ${textoDesdeCentavos(precio)} = ${textoDesdeCentavos(l.montoCentavos)}';
}

/// 'billetes', 'qr' o 'fiado', como lo dice [VentaHistorial.forma].
String _como(String forma) => switch (forma) {
  'qr' => 'QR',
  'fiado' => 'Fiado',
  _ => 'Billetes',
};

Color _color(String forma) => switch (forma) {
  'qr' => Estilo.azul,
  'fiado' => Estilo.deuda,
  _ => Estilo.cobrar,
};

/// El monto suelto se guarda con el producto reservado «Varios»: a ella se le dice como en Vender.
bool _esSuelto(LineaHistorial l) => l.producto == 'Varios';

String _nombre(LineaHistorial l) =>
    _esSuelto(l) ? 'Otra cosa' : nombreVisible(l.producto);

String _titulo(VentaHistorial v) {
  if (v.esCobro) return 'Me pagó ${v.cuenta ?? 'fiado'}';
  final resto = v.lineas.length - 1;
  if (v.deudaDeAntes && v.lineas.every(_esSuelto)) return 'Deuda de antes';
  final primero = _nombre(v.lineas.first);
  return resto == 0 ? primero : '$primero y $resto más';
}

/// Los montos largos se achican antes que cortarse; el nombre del producto se queda con más de la mitad.
class _Monto extends StatelessWidget {
  const _Monto({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.sizeOf(context).width * 0.42,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: child,
    ),
  );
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
  /// Un momento del período que se mira. Empieza en hoy.
  late int _momento = ref.read(relojProvider)();
  Periodo _periodo = Periodo.dia;

  /// 'todo', 'billetes', 'qr' o 'fiado'.
  String _filtro = 'todo';
  List<VentaHistorial>? _ventas;
  int? _anterior, _siguiente;
  bool _error = false;
  int _token = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  (int, int) _rango() {
    final d = DateTime.fromMillisecondsSinceEpoch(_momento);
    switch (_periodo) {
      case Periodo.dia:
        return rangoDeHoy(_momento);
      case Periodo.semana:
        final lunes = DateTime(d.year, d.month, d.day - (d.weekday - DateTime.monday));
        return (
          lunes.millisecondsSinceEpoch,
          DateTime(lunes.year, lunes.month, lunes.day + 7).millisecondsSinceEpoch,
        );
      case Periodo.mes:
        return (
          DateTime(d.year, d.month).millisecondsSinceEpoch,
          DateTime(d.year, d.month + 1).millisecondsSinceEpoch,
        );
    }
  }

  void _elegirPeriodo(Periodo p) {
    if (p == _periodo) return;
    setState(() {
      _periodo = p;
      _ventas = null;
      _anterior = null;
      _siguiente = null;
    });
    _cargar();
  }

  Future<void> _verTodo() {
    final (desde, hasta) = _rango();
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PantallaTodoVendido(periodo: _periodo, desde: desde, hasta: hasta),
      ),
    );
  }

  Future<void> _cargar() async {
    final token = ++_token;
    final (desde, hasta) = _rango();
    final fin = ref.read(relojProvider)() + 1;
    try {
      final ventas = await ref
          .read(estadisticasProvider)
          .historialEntre(desde, hasta);
      final anterior = await _ventaAntesDe(desde);
      final siguiente = await _ventaDesde(hasta, fin);
      if (!mounted || token != _token) return;
      setState(() {
        _ventas = ventas;
        _anterior = anterior;
        _siguiente = siguiente;
        _error = false;
      });
    } catch (_) {
      if (!mounted || token != _token) return;
      setState(() => _error = true);
    }
  }

  // Primero se busca cerca: casi siempre la venta más cercana es de ayer o de mañana.
  static const _semana = 7 * Duration.millisecondsPerDay;

  /// Fecha de la última venta anterior a [desde], para saltar los días vacíos. NULL = no hay.
  Future<int?> _ventaAntesDe(int desde) async {
    final est = ref.read(estadisticasProvider);
    var v = await est.historialEntre(desde - _semana, desde);
    if (v.isEmpty) v = await est.historialEntre(0, desde - _semana);
    return v.isEmpty ? null : v.first.fecha;
  }

  /// Fecha de la primera venta desde [hasta]. NULL = no hay.
  Future<int?> _ventaDesde(int hasta, int fin) async {
    final est = ref.read(estadisticasProvider);
    var v = await est.historialEntre(hasta, hasta + _semana);
    if (v.isEmpty) v = await est.historialEntre(hasta + _semana, fin);
    return v.isEmpty ? null : v.last.fecha;
  }

  void _irA(int momento) {
    setState(() {
      _momento = momento;
      _ventas = null;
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

  static const _dias = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];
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

  String _tituloPeriodo() {
    if (_periodo == Periodo.dia) return _dia();
    if (_periodo == Periodo.mes) {
      final d = DateTime.fromMillisecondsSinceEpoch(_momento);
      final mes = _meses[d.month - 1];
      return '${mes[0].toUpperCase()}${mes.substring(1)} de ${d.year}';
    }
    final (desde, hasta) = _rango();
    final a = DateTime.fromMillisecondsSinceEpoch(desde);
    final b = DateTime.fromMillisecondsSinceEpoch(hasta).subtract(const Duration(days: 1));
    if (a.month == b.month && a.year == b.year) {
      return 'Del ${a.day} al ${b.day} de ${_meses[a.month - 1]}';
    }
    if (a.year == b.year) {
      return 'Del ${a.day} de ${_meses[a.month - 1]} al ${b.day} de ${_meses[b.month - 1]}';
    }
    return 'Del ${a.day} de ${_meses[a.month - 1]} de ${a.year} '
        'al ${b.day} de ${_meses[b.month - 1]} de ${b.year}';
  }

  String _dia() {
    final d = DateTime.fromMillisecondsSinceEpoch(_momento);
    final hoy = DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)());
    final nombre = '${_dias[d.weekday - 1]} ${d.day}';
    bool es(DateTime x) =>
        x.year == d.year && x.month == d.month && x.day == d.day;
    if (es(hoy)) return 'Hoy, $nombre';
    if (es(DateTime(hoy.year, hoy.month, hoy.day - 1))) return 'Ayer, $nombre';
    final anio = d.year == hoy.year ? '' : ' de ${d.year}';
    final texto = '$nombre de ${_meses[d.month - 1]}$anio';
    return texto[0].toUpperCase() + texto.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const EncabezadoPantalla(titulo: 'Historial', ayuda: Ayuda.historial),
          _periodos(),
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
                _botonDia('Anterior', const Key('dia_anterior'), _anterior),
                const SizedBox(width: 8),
                _botonDia(
                  'Siguiente',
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

  Widget _periodos() {
    Widget boton(String texto, Periodo p) {
      final activo = _periodo == p;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            selected: activo,
            child: FilledButton(
              key: Key('periodo_${p.name}'),
              style: FilledButton.styleFrom(
                backgroundColor: activo ? Estilo.azul : Colors.white,
                foregroundColor: activo ? Colors.white : Estilo.azul,
                minimumSize: const Size(0, 60),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _elegirPeriodo(p),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  texto,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    decoration: activo ? TextDecoration.underline : null,
                    decorationColor: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
        child: Row(
          children: [
            boton('Día', Periodo.dia),
            boton('Semana', Periodo.semana),
            boton('Mes', Periodo.mes),
          ],
        ),
      ),
    );
  }

  /// Salta al período con ventas más cercano. Apagado si no hay ninguno para ese lado.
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
    final ventas = _ventas;
    if (ventas == null) return const Center(child: CircularProgressIndicator());
    final lista = _filtro == 'todo'
        ? ventas
        : ventas.where((v) => v.forma == _filtro).toList();
    return CustomScrollView(
      primary: false,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _filtros(ventas),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Text(
                  _tituloPeriodo(),
                  key: const Key('dia_historial'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Estilo.textoOscuro,
                  ),
                ),
              ),
              if (lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('Nada anotado.', style: TextStyle(fontSize: 20)),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _filas(lista),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  bool _cuentaComoVenta(VentaHistorial v) => !v.anulada && !v.esCobro && !v.deudaDeAntes;

  List<Widget> _filas(List<VentaHistorial> lista) {
    final bloques = <Widget>[];
    if (_periodo == Periodo.dia) {
      for (final v in lista) {
        bloques.add(_FilaVenta(venta: v, alTocar: () => _abrir(v)));
      }
    } else {
      int? dia;
      final delDia = <VentaHistorial>[];
      void cerrar() {
        if (dia == null) return;
        bloques.add(_encabezadoDia(dia, delDia.toList()));
        for (final v in delDia) {
          bloques.add(_FilaVenta(venta: v, alTocar: () => _abrir(v)));
        }
        delDia.clear();
      }

      for (final v in lista) {
        final d = DateTime.fromMillisecondsSinceEpoch(v.fecha);
        final inicio = DateTime(d.year, d.month, d.day).millisecondsSinceEpoch;
        if (inicio != dia) {
          cerrar();
          dia = inicio;
        }
        delDia.add(v);
      }
      cerrar();
    }
    return bloques;
  }

  Widget _encabezadoDia(int dia, List<VentaHistorial> ventas) {
    final cuentas = ventas.where(_cuentaComoVenta).toList();
    final n = cuentas.length;
    final plata = cuentas.fold<int>(0, (s, v) => s + v.totalCentavos);
    final d = DateTime.fromMillisecondsSinceEpoch(dia);
    final nombre = '${_dias[d.weekday - 1]} ${d.day}';
    final titulo = '${nombre[0].toUpperCase()}${nombre.substring(1)} · '
        '$n ${n == 1 ? 'venta' : 'ventas'} · ${textoDesdeCentavos(plata)}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
      child: Text(
        titulo,
        key: Key('grupo_$dia'),
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Estilo.textoOscuro),
      ),
    );
  }

  /// Cada filtro lleva su total del período, así se ve todo sin tocar nada.
  Widget _filtros(List<VentaHistorial> ventas) {
    final totales = Estadisticas.totalesPorForma(ventas);
    final cobrado = ventas
        .where((v) => v.esCobro && !v.anulada)
        .fold<int>(0, (s, v) => s + v.totalCentavos);
    Widget filtro(String texto, String forma, {int? total}) {
      final activo = _filtro == forma;
      return Expanded(
        child: Semantics(
          selected: activo,
          child: FilledButton(
            key: Key('filtro_$forma'),
            style: FilledButton.styleFrom(
              backgroundColor: activo ? Estilo.azul : Estilo.fondo,
              foregroundColor: activo ? Colors.white : Estilo.azul,
              minimumSize: const Size(0, 68),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => setState(() => _filtro = forma),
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
                    textoDesdeCentavos(total ?? totales[forma]!),
                    key: Key('total_$forma'),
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
              // Lo vendido. Un pago de fiado no es una venta nueva: sumarlo contaría dos veces lo mismo.
              filtro('Vendido', 'todo', total: totales['todo']),
              const SizedBox(width: 8),
              filtro('Billetes', 'billetes'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              filtro('QR', 'qr'),
              const SizedBox(width: 8),
              filtro('Fiado', 'fiado'),
            ],
          ),
          if (cobrado > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Text(
                'Te pagaron de fiado ${textoDesdeCentavos(cobrado)}. '
                'Está en Billetes o en QR, no en Vendido.',
                key: const Key('aclara_cobros'),
                style: const TextStyle(fontSize: 18, color: Estilo.textoOscuro),
              ),
            ),
          _promedio(ventas),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('ver_lo_vendido'),
            style: botonGrande(Estilo.azul, Colors.white, letra: 18),
            onPressed: _verTodo,
            child: const Text(
              'Ver todo lo que vendiste',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  /// Promedio del período, en centavos enteros. No cuenta lo anulado, el cobro ni la deuda vieja.
  Widget _promedio(List<VentaHistorial> ventas) {
    final cuentas = ventas.where(_cuentaComoVenta).toList();
    if (cuentas.isEmpty) return const SizedBox.shrink();
    final suma = cuentas.fold<int>(0, (s, v) => s + v.totalCentavos);
    final n = cuentas.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Text(
        '$n ${n == 1 ? 'venta' : 'ventas'} · en promedio ${textoDesdeCentavos(suma ~/ n)}',
        key: const Key('promedio_ventas'),
        style: const TextStyle(fontSize: 18, color: Estilo.textoOscuro),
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
    final hora = _hora(v.fecha);
    final detalle = [
      hora,
      if (v.forma == 'fiado' && v.cuenta != null) v.cuenta!,
      if (v.anulada) 'Anulada',
    ].join(' · ');
    final estiloTitulo = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.15,
      color: Estilo.textoOscuro,
      decoration: raya,
    );
    final resumen = _titulo(v);
    // La hora queda en su propio texto cuando es el único detalle: las pruebas la buscan así.
    final Widget cabeza = v.numero == null
        ? Text(resumen, style: estiloTitulo)
        : detalle == hora
        ? Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Venta ${v.numero} · ', style: estiloTitulo),
              Text(hora, style: estiloTitulo),
            ],
          )
        : Text('Venta ${v.numero} · $hora', style: estiloTitulo);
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
                        cabeza,
                        if (v.numero != null) ...[
                          const SizedBox(height: 3),
                          Text(resumen, style: estiloTitulo),
                        ],
                        if (v.numero == null || detalle != hora) ...[
                          const SizedBox(height: 3),
                          Text(
                            detalle,
                            style: TextStyle(
                              fontSize: 18,
                              color: v.anulada ? Estilo.deuda : Estilo.textoOscuro,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _Monto(
                        child: Text(
                          textoDesdeCentavos(v.totalCentavos),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Estilo.textoOscuro,
                            decoration: raya,
                          ),
                        ),
                      ),
                      Text(
                        _como(v.forma),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _color(v.forma),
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
  ({int recibido, int vuelto})? _pago;

  @override
  void initState() {
    super.initState();
    _leerPago();
  }

  ({int recibido, int vuelto})? _pagoVisto(VentaHistorial v) {
    final recibido = v.recibidoCentavos;
    if (recibido != null) {
      final suma = v.lineas.fold<int>(0, (s, l) => s + l.montoCentavos);
      return (recibido: recibido, vuelto: recibido - suma);
    }
    return _pago;
  }

  /// Con cuánto le pagaron y qué vuelto dio. Si no se sabe (ventas viejas, QR, fiado), no se muestra nada.
  Future<void> _leerPago() async {
    if (widget.venta.forma != 'billetes' || widget.venta.esCobro) return;
    try {
      final p = await ref.read(libroProvider).pagoDeVenta(widget.venta.clave);
      if (mounted) setState(() => _pago = p);
    } catch (_) {}
  }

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
    void decir(String texto, {TipoAviso tipo = TipoAviso.bien}) =>
        avisar(context, texto, tipo: tipo);
    try {
      // La clave es el grupo de la venta o, si es vieja o un cobro, el id del movimiento.
      final movimientos = await libro.movimientosEntre(v.fecha, v.fecha + 1);
      if (movimientos.any((m) => m.grupoId == v.clave)) {
        await libro.anularGrupo(v.clave, motivo);
      } else {
        await libro.anular(v.clave, motivo);
      }
    } catch (e) {
      // Ya estaba anulada (por ejemplo, desde Caja): la base no deja anular dos veces.
      decir(
        e is ReglaRota ? e.mensaje : 'Eso ya está anulado.',
        tipo: TipoAviso.error,
      );
      if (mounted) Navigator.pop(context, false);
      return;
    }
    if (!mounted) return;
    refrescarTodo(ref);
    final conteo = await libro.ultimoConteoCaja();
    if (!mounted) return;
    // Solo los billetes estuvieron en la caja: un QR o un fiado no obligan a contar (D-40).
    final contada =
        v.forma == 'billetes' &&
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
          EncabezadoPantalla(
            titulo: v.numero != null
                ? 'Venta ${v.numero}'
                : (v.esCobro ? 'Pago de fiado' : 'Venta'),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                _resumen(v, texto),
                if (!v.esCobro)
                  for (final l in v.lineas) _renglon(l, v.anulada || l.anulada, texto),
              ],
            ),
          ),
        ],
      ),
      // En bottomNavigationBar para que un aviso de antes no tape el botón.
      bottomNavigationBar: v.anulada ? null : _botonAnular(v),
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
            textoDesdeCentavos(v.totalCentavos),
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
          _fechaLarga(v.fecha),
          key: const Key('fecha_venta'),
          style: const TextStyle(fontSize: 20, color: Estilo.textoOscuro),
        ),
        Text(
          '${_hora(v.fecha)} · ${_como(v.forma)}',
          key: const Key('como_pago'),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _color(v.forma),
          ),
        ),
        if (v.cuenta != null) Text(v.cuenta!, style: texto),
        if (_pagoVisto(v) case final p?)
          Text(
            p.vuelto == 0
                ? 'Te pagó justo'
                : 'Te pagó ${textoDesdeCentavos(p.recibido)} · le diste ${textoDesdeCentavos(p.vuelto)} de vuelto',
            key: const Key('pago_y_vuelto'),
            style: texto,
          ),
        if (v.anulada)
          Text(
            v.motivoAnulacion == null || v.motivoAnulacion!.isEmpty
                ? 'Anulada'
                : 'Anulada: ${v.motivoAnulacion}',
            key: const Key('motivo_anulacion'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Estilo.deuda,
            ),
          ),
      ],
    ),
  );

  Widget _renglon(LineaHistorial l, bool anulada, TextStyle base) {
    final texto = base.copyWith(
      decoration: anulada ? TextDecoration.lineThrough : null,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _esSuelto(l) || l.cantidad == null
                      ? _nombre(l)
                      : '${l.cantidad} ${_nombre(l)}',
                  style: texto,
                ),
                if (_ecuacion(l) case final eq?)
                  Text(eq, style: texto),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _Monto(
            child: Text(
              textoDesdeCentavos(l.montoCentavos),
              style: texto.copyWith(fontWeight: FontWeight.w800),
            ),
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
          child: Text(
            v.esCobro ? 'Anular este pago' : 'Me equivoqué: deshacer esta venta',
          ),
        ),
      ),
    ),
  );
}
