import 'package:material_ui/material_ui.dart';

import '../../dinero/cajon.dart';
import 'aviso_caja.dart';
import 'estilo.dart';

/// Billetes arriba, monedas abajo. Colores suaves: no copian un billete de verdad.
const _billetes = [20000, 10000, 5000, 2000, 1000];
const _monedas = [500, 200, 100, 50, 20, 10];

const _colorBillete = <int, Color>{
  1000: Color(0xFFC9D9F8),
  2000: Color(0xFFF8CFA6),
  5000: Color(0xFFE3D4F8),
  10000: Color(0xFFF7C8C4),
  20000: Color(0xFFE7D2B6),
};

const _colorMoneda = Color(0xFFF4E3B8);
const _apagado = Color(0xFFE3E6EE);
const _metal = Color(0xFFD5DAE6);

/// Una sola pasada, menos de 1,5 s. Nada en bucle: pumpAndSettle termina.
const _duracion = Duration(milliseconds: 1200);
const _entraEn = 0.42;
const _saleDesde = 0.50;
const _saleEn = 0.86;

String _nombre(int centavos) {
  if (centavos >= 100 && centavos % 100 == 0) return '${centavos ~/ 100}';
  final cts = centavos.toString().padLeft(2, '0');
  return '0,$cts';
}

bool _mismo(Map<int, int> a, Map<int, int> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}

/// El cajón dibujado. [cajon] NULL = no se sabe: ni un número inventado.
/// [entra] y [sale] son denominación → cantidad. Primero cae lo que entra y
/// cambia el número; después sube lo que sale y el número vuelve a cambiar.
class Cajita extends StatefulWidget {
  const Cajita({
    super.key,
    required this.cajon,
    this.entra = const {},
    this.sale = const {},
  });

  final Cajon? cajon;
  final Map<int, int> entra;
  final Map<int, int> sale;

  @override
  State<Cajita> createState() => _CajitaState();
}

class _CajitaState extends State<Cajita> with SingleTickerProviderStateMixin {
  late final AnimationController _ani;
  var _visto = false;

  bool get _mueve =>
      widget.cajon != null &&
      (widget.entra.values.any((n) => n > 0) ||
          widget.sale.values.any((n) => n > 0));

  @override
  void initState() {
    super.initState();
    _ani = AnimationController(vsync: this, duration: _duracion);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_visto) return;
    _visto = true;
    _correr();
  }

  @override
  void didUpdateWidget(Cajita old) {
    super.didUpdateWidget(old);
    if (old.cajon != widget.cajon ||
        !_mismo(old.entra, widget.entra) ||
        !_mismo(old.sale, widget.sale)) {
      _correr();
    }
  }

  /// Quieta si no hay movimiento o si el teléfono pidió sin animación.
  void _correr() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context) || !_mueve) {
      _ani.value = 1;
      return;
    }
    _ani.forward(from: 0);
  }

  @override
  void dispose() {
    _ani.dispose();
    super.dispose();
  }

  int _n(int d, double t) {
    var n = widget.cajon?.piezas[d] ?? 0;
    if (t >= _entraEn) n += widget.entra[d] ?? 0;
    if (t >= _saleEn) n -= widget.sale[d] ?? 0;
    return n < 0 ? 0 : n;
  }

  int _total(double t) {
    var s = widget.cajon?.suelto ?? 0;
    for (final d in [..._billetes, ..._monedas]) {
      s += d * _n(d, t);
    }
    return s;
  }

  String _frase(double t) {
    final caja = widget.cajon;
    if (caja == null) {
      return 'Contá la caja por billetes y te digo con qué dar el vuelto.';
    }
    final hay = <String>[];
    var ceros = false;
    for (final d in [..._billetes, ..._monedas]) {
      final n = _n(d, t);
      if (n > 0) {
        hay.add('$n de ${_nombre(d)}');
      } else {
        ceros = true;
      }
    }
    final lista = hay.isEmpty
        ? 'No hay billetes ni monedas.'
        : '${hay.join(', ')}.';
    final resto = hay.isNotEmpty && ceros ? ' Lo demás está en cero.' : '';
    return 'En tu caja hay más o menos ${textoBs(_total(t))}. $lista$resto';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ani,
      builder: (context, _) {
        final t = _ani.value;
        return Semantics(
          container: true,
          label: _frase(t),
          child: ExcludeSemantics(child: _vista(t)),
        );
      },
    );
  }

  Widget _vista(double t) {
    final caja = widget.cajon;
    final titulo = caja == null
        ? 'Contá la caja por billetes y te digo con qué dar el vuelto.'
        : 'En tu caja hay más o menos ${textoBs(_total(t))}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          titulo,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Estilo.textoOscuro,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        if (caja != null) ...[
          const SizedBox(height: 8),
          _cajon(t),
        ],
      ],
    );
  }

  Widget _cajon(double t) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _metal,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF6E768A), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 8,
              decoration: BoxDecoration(
                color: const Color(0xFF8B93A7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6FB),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _fila(_billetes, t),
                    const SizedBox(height: 6),
                    _fila(_monedas, t),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fila(List<int> denominaciones, double t) {
    return Row(
      children: [
        for (final d in denominaciones)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _casilla(d, t),
            ),
          ),
      ],
    );
  }

  Widget _casilla(int d, double t) {
    final n = _n(d, t);
    final cae = (widget.entra[d] ?? 0) > 0 && t < _entraEn;
    final sube =
        (widget.sale[d] ?? 0) > 0 && t >= _saleDesde && t < _saleEn;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _forma(d, n > 0),
            const SizedBox(height: 2),
            SizedBox(
              height: 22,
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '×$n',
                  key: Key('cajita_$d'),
                  style: TextStyle(
                    color: n > 0
                        ? Estilo.textoOscuro
                        : const Color(0xFF3A4150),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (cae)
          Positioned(
            left: 0,
            right: 0,
            top: _yEntra(t),
            height: 20,
            child: IgnorePointer(child: _volando(d)),
          ),
        if (sube)
          Positioned(
            left: 0,
            right: 0,
            top: _ySale(t),
            height: 20,
            child: IgnorePointer(child: _volando(d)),
          ),
      ],
    );
  }

  double _yEntra(double t) {
    final u = (t / _entraEn).clamp(0.0, 1.0);
    return -30 + 38 * Curves.easeIn.transform(u);
  }

  double _ySale(double t) {
    final u = ((t - _saleDesde) / (_saleEn - _saleDesde)).clamp(0.0, 1.0);
    return 8 - 46 * Curves.easeIn.transform(u);
  }

  Widget _forma(int d, bool activo) {
    final billete = d >= 1000;
    final color = activo
        ? (billete ? _colorBillete[d]! : _colorMoneda)
        : _apagado;
    final borde = activo
        ? (billete ? Estilo.textoOscuro : const Color(0xFF7A6232))
        : const Color(0xFFB7BCC8);
    final numero = Text(
      _nombre(d),
      style: const TextStyle(
        color: Estilo.textoOscuro,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    );
    if (!billete) {
      return Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: borde, width: 2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: numero,
          ),
        ),
      );
    }
    return Container(
      height: 40,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borde, width: 1.5),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: numero),
    );
  }

  Widget _volando(int d) {
    final billete = d >= 1000;
    return Center(
      child: billete
          ? Container(
              width: 26,
              height: 14,
              decoration: BoxDecoration(
                color: _colorBillete[d],
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: Estilo.textoOscuro),
              ),
            )
          : Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _colorMoneda,
                border: Border.all(color: const Color(0xFF7A6232)),
              ),
            ),
    );
  }
}

/// Un renglón. Tocarlo abre el cajón grande en una hoja.
class CajitaChica extends StatelessWidget {
  const CajitaChica({super.key, required this.cajon});

  final Cajon? cajon;

  String get _texto {
    final caja = cajon;
    if (caja == null) {
      return 'Contá la caja por billetes y te digo con qué dar el vuelto.';
    }
    final partes = <String>[
      for (final d in [..._billetes, ..._monedas])
        if ((caja.piezas[d] ?? 0) > 0) '${caja.piezas[d]} de ${_nombre(d)}',
    ];
    final lista = partes.isEmpty ? '' : ' · ${partes.join(' · ')}';
    return 'Tu caja: ${textoBs(caja.total)}$lista';
  }

  void _abrir(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Estilo.fondo,
      builder: (ctx) {
        final alto = MediaQuery.sizeOf(ctx).height;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: alto * 0.92),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Cajita(cajon: cajon),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('cajita_listo'),
                    style: botonGrande(Estilo.azul, Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Listo'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Estilo.fondo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Estilo.azul, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _abrir(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                const ExcludeSemantics(child: _DibujoChico()),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _texto,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Estilo.textoOscuro,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DibujoChico extends StatelessWidget {
  const _DibujoChico();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 32,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _metal,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF6E768A), width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              Expanded(child: _mini(const Color(0xFFE7D2B6), false)),
              const SizedBox(width: 2),
              Expanded(child: _mini(const Color(0xFFF7C8C4), false)),
              const SizedBox(width: 2),
              _mini(_colorMoneda, true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mini(Color color, bool moneda) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: moneda ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: moneda ? null : BorderRadius.circular(2),
        border: Border.all(
          color: moneda ? const Color(0xFF7A6232) : Estilo.textoOscuro,
        ),
      ),
      child: SizedBox(width: moneda ? 10 : null, height: moneda ? 10 : 14),
    );
  }
}
