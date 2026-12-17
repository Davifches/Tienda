import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'monto.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';

/// Cómo terminó Cobrar. [justo] y [qr] no abren el vuelto.
enum CierreCobro { justo, conVuelto, anulada, qr }

/// Lo que Cobrar le devuelve a la factura: el cierre y, si pagó en billetes, con cuánto.
class FinCobro {
  const FinCobro(this.cierre, {this.pagoCentavos});

  final CierreCobro cierre;
  final int? pagoCentavos;
}

/// Billetes que se muestran en Cobrar, en centavos. Solo entran los que alcanzan.
const billetesCobro = [1000, 2000, 5000, 10000, 20000];

/// Las reglas ya explican en simple qué falta; lo demás no se le muestra crudo.
String _porQue(Object e) =>
    e is ReglaRota ? e.mensaje : 'No se anotó. Probá otra vez.';

void _avisarFallo(BuildContext context, Object e) {
  avisar(
    context,
    _porQue(e),
    tipo: e is ReglaRota ? TipoAviso.atencion : TipoAviso.error,
  );
}

/// «¿Con cuánto te paga?». Al tocar un billete que alcanza, anota la venta una sola vez.
class PantallaCobrar extends StatefulWidget {
  const PantallaCobrar({
    super.key,
    required this.totalCentavos,
    required this.anotar,
    required this.anular,
    this.anotarQr,
    this.anotarPago,
  });

  final int totalCentavos;

  /// Anota la venta y devuelve el grupo. Se llama una sola vez.
  final Future<String> Function() anotar;

  /// Anota la venta pagada en QR. Se llama una sola vez. NULL = no se ofrece «Venta en QR».
  final Future<void> Function()? anotarQr;

  /// Deja anotado con cuánto pagó. Se puede llamar otra vez si le dio más: vale la última.
  final Future<void> Function(String grupoId, int recibidoCentavos)? anotarPago;

  /// Anula ese grupo con el motivo fijo de «Me equivoqué».
  final Future<void> Function(String grupoId) anular;

  @override
  State<PantallaCobrar> createState() => _PantallaCobrarState();
}

class _PantallaCobrarState extends State<PantallaCobrar> {
  bool _anotando = false;
  bool _otro = false;
  int? _escrito;
  int? _falta;

  Future<void> _cerrar(int pago) async {
    if (_anotando) return;
    if (pago < widget.totalCentavos) {
      setState(() => _falta = widget.totalCentavos - pago);
      return;
    }
    _anotando = true;
    setState(() => _falta = null);
    try {
      final grupo = await widget.anotar();
      try {
        await widget.anotarPago?.call(grupo, pago);
      } catch (_) {
        // La venta ya quedó anotada y la caja está bien: solo falta con cuánto pagó.
        if (mounted) avisar(context, 'La venta se anotó, pero no con cuánto te pagó.', tipo: TipoAviso.atencion);
      }
      if (!mounted) return;
      if (pago == widget.totalCentavos) {
        Navigator.pop(
          context,
          FinCobro(CierreCobro.justo, pagoCentavos: pago),
        );
        return;
      }
      var recibido = pago;
      final cierre = await Navigator.push<CierreCobro>(
        context,
        MaterialPageRoute<CierreCobro>(
          builder: (_) => PantallaVuelto(
            totalCentavos: widget.totalCentavos,
            pagoCentavos: pago,
            alAnular: () => widget.anular(grupo),
            alCambiarPago: (nuevo) async {
              await widget.anotarPago?.call(grupo, nuevo);
              recibido = nuevo;
            },
          ),
        ),
      );
      if (!mounted) return;
      Navigator.pop(
        context,
        FinCobro(cierre ?? CierreCobro.conVuelto, pagoCentavos: recibido),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _anotando = false);
      _avisarFallo(context, e);
    }
  }

  /// «Venta en QR»: un toque anota y vuelve a Vender. Ella ya cobró con su celular (D-44).
  Future<void> _cerrarQr() async {
    final anotar = widget.anotarQr;
    if (_anotando || anotar == null) return;
    setState(() {
      _anotando = true;
      _falta = null;
    });
    try {
      await anotar();
      if (mounted) Navigator.pop(context, const FinCobro(CierreCobro.qr));
    } catch (e) {
      // La venta y su forma de pago van juntas: si algo falla, no quedó nada anotado.
      if (!mounted) return;
      setState(() => _anotando = false);
      _avisarFallo(context, e);
    }
  }

  void _aviso(String texto) {
    avisar(context, texto, tipo: TipoAviso.atencion);
  }

  String _billete(int centavos) => 'Bs ${centavos ~/ 100}';

  @override
  Widget build(BuildContext context) {
    final alcanzan = [
      for (final b in billetesCobro)
        if (b >= widget.totalCentavos) b,
    ];
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const EncabezadoPantalla(titulo: 'Cobrar'),
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontSize: 21, color: Estilo.textoOscuro),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    textoDesdeCentavos(widget.totalCentavos),
                    key: const Key('total_cobrar'),
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w800,
                      color: Estilo.textoOscuro,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              children: [
                const Text(
                  '¿Con cuánto te paga?',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: Estilo.textoOscuro,
                  ),
                ),
                const SizedBox(height: 12),
                if (_falta != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Faltan ${textoDesdeCentavos(_falta!)}',
                      key: const Key('falta'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Estilo.deuda,
                      ),
                    ),
                  ),
                if (!_otro) _billetes(alcanzan)
                else ...[
                  TecladoEnPantalla(alCambiar: (c) => _escrito = c),
                  const SizedBox(height: 8),
                  _boton(
                    'Cobrar este monto',
                    key: const Key('cobrar_este_monto'),
                    lleno: true,
                    alto: 76,
                    onPressed: _anotando
                        ? null
                        : () {
                            final c = _escrito;
                            if (c == null) {
                              _aviso('Escribí con cuánto te paga.');
                              return;
                            }
                            _cerrar(c);
                          },
                  ),
                  const SizedBox(height: 8),
                  _boton(
                    'Ver los billetes',
                    lleno: false,
                    onPressed: _anotando
                        ? null
                        : () => setState(() => _otro = false),
                  ),
                ],
                const SizedBox(height: 12),
                if (widget.anotarQr != null) ...[
                  _boton(
                    'Venta en QR',
                    key: const Key('venta_qr'),
                    fondo: Estilo.azul,
                    alto: 80,
                    onPressed: _anotando ? null : _cerrarQr,
                  ),
                  const SizedBox(height: 12),
                ],
                _boton(
                  'Me dio justo',
                  key: const Key('me_dio_justo'),
                  fondo: Estilo.cobrar,
                  alto: 88,
                  onPressed: _anotando
                      ? null
                      : () => _cerrar(widget.totalCentavos),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _billetes(List<int> alcanzan) {
    final botones = <Widget>[
      for (final b in alcanzan)
        _boton(
          _billete(b),
          key: Key('billete_$b'),
          alto: 80, // «Venta en QR» tiene que verse sin bajar, aun con letra grande
          letra: 28,
          onPressed: _anotando ? null : () => _cerrar(b),
        ),
      _boton(
        'Otro monto',
        key: const Key('otro_monto'),
        lleno: false,
        alto: 80,
        onPressed: _anotando ? null : () => setState(() => _otro = true),
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < botones.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: botones[i]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < botones.length
                        ? botones[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _boton(
    String texto, {
    Key? key,
    required VoidCallback? onPressed,
    bool lleno = true,
    Color? fondo,
    double alto = 96,
    double? letra,
  }) {
    final estilo = FilledButton.styleFrom(
      backgroundColor: fondo ?? (lleno ? Colors.white : Colors.white),
      foregroundColor: fondo == null ? Estilo.azul : Colors.white,
      minimumSize: Size.fromHeight(alto),
      side: fondo == null
          ? const BorderSide(color: Estilo.azul, width: 3)
          : BorderSide.none,
      textStyle: TextStyle(
        fontSize: letra ?? (alto > 90 ? 28 : 24),
        fontWeight: FontWeight.w800,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
    return FilledButton(
      key: key,
      style: estilo,
      onPressed: onPressed,
      child: Text(texto, textAlign: TextAlign.center),
    );
  }
}

/// Vuelto en pantalla entera. «Me equivoqué» anula la venta entera.
class PantallaVuelto extends StatefulWidget {
  const PantallaVuelto({
    super.key,
    required this.totalCentavos,
    required this.pagoCentavos,
    required this.alAnular,
    this.alCambiarPago,
  });

  final int totalCentavos;
  final int pagoCentavos;
  final Future<void> Function() alAnular;

  /// El cliente dio más plata para que el vuelto sea más fácil («me dio 3 más»). NULL = no se ofrece.
  final Future<void> Function(int recibidoCentavos)? alCambiarPago;

  @override
  State<PantallaVuelto> createState() => _PantallaVueltoState();
}

class _PantallaVueltoState extends State<PantallaVuelto> {
  bool _listo = false;
  late int _pago = widget.pagoCentavos;

  int get _vueltoCentavos => vuelto(widget.totalCentavos, _pago);

  /// «Me dio Bs 3 más»: cambia con cuánto pagó y el vuelto. La venta no cambia.
  Future<void> _cambiarPago(int nuevo) async {
    final cambiar = widget.alCambiarPago;
    if (_listo || cambiar == null) return;
    if (nuevo < widget.totalCentavos) {
      avisar(context, 'Es menos de lo que cuesta.', tipo: TipoAviso.atencion);
      return;
    }
    _listo = true;
    try {
      await cambiar(nuevo);
      if (mounted) setState(() => _pago = nuevo);
    } catch (e) {
      if (mounted) _avisarFallo(context, e);
    } finally {
      _listo = false;
    }
  }

  Future<void> _otroMonto() async {
    if (_listo) return;
    int? escrito;
    final nuevo = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Estilo.fondo,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '¿Cuánto te dio en total?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: Estilo.textoOscuro),
              ),
              const SizedBox(height: 8),
              TecladoEnPantalla(alCambiar: (c) => escrito = c),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('listo_me_dio'),
                style: botonGrande(Estilo.azul, Colors.white),
                onPressed: () => Navigator.pop(ctx, escrito),
                child: const Text('Listo'),
              ),
            ],
          ),
        ),
      ),
    );
    if (nuevo != null && mounted) await _cambiarPago(nuevo);
  }

  Widget _ayudaCambio() {
    final ideas = _pago == widget.pagoCentavos
        ? vueltoMasFacil(widget.totalCentavos, _pago)
        : const <({int pedir, int vuelto})>[];
    Widget boton(String texto, Key clave, VoidCallback alTocar) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton(
        key: clave,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Estilo.azul,
          minimumSize: const Size.fromHeight(64),
          side: const BorderSide(color: Estilo.azul, width: 2),
          textStyle: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
        onPressed: alTocar,
        child: Text(texto, textAlign: TextAlign.center),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        const Text(
          '¿No tenés ese cambio?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Estilo.textoOscuro),
        ),
        for (final i in ideas)
          boton(
            'Me dio ${_corto(i.pedir)} más: le doy ${_corto(i.vuelto)}',
            Key('me_dio_mas_${i.pedir}'),
            () => _cambiarPago(_pago + i.pedir),
          ),
        if (_pago != widget.pagoCentavos)
          boton(
            'No, me dio solo ${_corto(widget.pagoCentavos)}',
            const Key('me_dio_lo_primero'),
            () => _cambiarPago(widget.pagoCentavos),
          ),
        boton('Me dio otro monto', const Key('me_dio_otro'), _otroMonto),
      ],
    );
  }

  static String _corto(int c) => c % 100 == 0 ? 'Bs ${c ~/ 100}' : textoDesdeCentavos(c);

  void _siguiente() {
    if (_listo) return;
    _listo = true;
    Navigator.pop(context, CierreCobro.conVuelto);
  }

  Future<void> _mal() async {
    if (_listo) return;
    _listo = true;
    try {
      await widget.alAnular();
      if (mounted) Navigator.pop(context, CierreCobro.anulada);
    } catch (e) {
      _listo = false;
      if (!mounted) return;
      setState(() {});
      _avisarFallo(context, e);
    }
  }

  String _moneda(int centavos) {
    if (centavos % 100 == 0) return '${centavos ~/ 100}';
    final bs = centavos ~/ 100;
    final cts = (centavos % 100).toString().padLeft(2, '0');
    return '$bs,$cts';
  }

  @override
  Widget build(BuildContext context) {
    final cambio = _vueltoCentavos;
    final reparto = repartoVuelto(cambio);
    final piezas = <int>[
      if (reparto != null)
        for (final e in reparto.entries)
          for (var i = 0; i < e.value; i++) e.key,
    ];
    // La llave cuenta dentro de cada valor: vuelto_200_0, vuelto_200_1...
    final vistas = <int, int>{};
    final llaves = [
      for (final v in piezas)
        Key('vuelto_${v}_${vistas.update(v, (n) => n + 1, ifAbsent: () => 0)}'),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _siguiente();
      },
      child: Scaffold(
        backgroundColor: Estilo.cartelito,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder: (context, caja) => SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: caja.maxHeight - 32,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Dale de vuelto',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              textoDesdeCentavos(cambio),
                              key: const Key('monto_vuelto'),
                              style: const TextStyle(
                                fontSize: 70,
                                fontWeight: FontWeight.w800,
                                color: Estilo.textoOscuro,
                              ),
                            ),
                          ),
                          if (piezas.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Text(
                              'Por ejemplo',
                              style: TextStyle(
                                fontSize: 20,
                                color: Estilo.textoOscuro,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (var i = 0; i < piezas.length; i++)
                                  _FichaMoneda(
                                    texto: _moneda(piezas[i]),
                                    billete: piezas[i] >= 1000,
                                    clave: llaves[i],
                                  ),
                              ],
                            ),
                          ],
                          if (widget.alCambiarPago != null) _ayudaCambio(),
                          const SizedBox(height: 16),
                          Text(
                            'Te pagó ${textoDesdeCentavos(_pago)}',
                            key: const Key('te_pago'),
                            style: const TextStyle(
                              fontSize: 18,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Era ${textoDesdeCentavos(widget.totalCentavos)}',
                            style: const TextStyle(
                              fontSize: 18,
                              color: Estilo.textoOscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Venta anotada. Entraron ${textoDesdeCentavos(widget.totalCentavos)} a la caja.',
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: Estilo.cobrar,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Material(
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton(
                        key: const Key('siguiente_venta'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Estilo.azul,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(80),
                          textStyle: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _siguiente,
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Siguiente venta'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        key: const Key('me_equivoque'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Estilo.deuda,
                          minimumSize: const Size.fromHeight(Estilo.botonAlto),
                          side: const BorderSide(color: Estilo.deuda, width: 2),
                          textStyle: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _mal,
                        child: const Text('Me equivoqué'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FichaMoneda extends StatelessWidget {
  const _FichaMoneda({
    required this.texto,
    required this.billete,
    required this.clave,
  });

  final String texto;
  final bool billete;
  final Key clave;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: clave,
      constraints: BoxConstraints(
        minWidth: billete ? 96 : 72,
        minHeight: 62,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(billete ? 6 : 31),
        border: Border.all(color: Estilo.textoOscuro, width: 3),
      ),
      // Factor 1: la ficha mide lo que su número y entran varias por renglón.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Estilo.textoOscuro,
          ),
        ),
      ),
    );
  }
}
