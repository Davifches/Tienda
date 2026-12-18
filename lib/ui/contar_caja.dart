import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'fiado_piezas.dart';
import 'historial.dart';
import 'monto.dart';
import 'piezas/ayuda.dart';
import 'piezas/aviso_caja.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';

/// Lo que quedó anotado, para que Caja de hoy refresque.
class ResultadoConteo {
  const ResultadoConteo({
    required this.centavos,
    required this.momento,
    this.esperado,
  });

  final int centavos;
  final MomentoCaja momento;

  /// Lo que debía haber, leído antes de guardar. NULL si no había con qué comparar.
  final int? esperado;

  /// Frase para la caja. Al abrir, el aviso ya lo dijo.
  String? get frase {
    if (momento == MomentoCaja.abrir) return null;
    if (esperado == null) return 'Anotaste ${textoDesdeCentavos(centavos)}.';
    final d = centavos - esperado!;
    if (d == 0) return '¡Cuadra!';
    if (d < 0) return 'Faltan ${textoDesdeCentavos(-d)}';
    return 'Sobran ${textoDesdeCentavos(d)}';
  }
}

enum _Paso { contando, comparar, resumen }

/// Contar la caja por billete y moneda, o escribir el total.
class PantallaContarCaja extends ConsumerStatefulWidget {
  const PantallaContarCaja({super.key, required this.momento});

  final MomentoCaja momento;

  @override
  ConsumerState<PantallaContarCaja> createState() => _PantallaContarCajaState();
}

class _PantallaContarCajaState extends ConsumerState<PantallaContarCaja> {
  final Map<int, int> _cantidades = {
    for (final d in denominacionesCentavos) d: 0,
  };
  var _porTotal = false;
  int? _totalEscrito;
  var _toco = false;
  var _guardando = false;
  var _guardado = false;
  var _salir = false;
  var _paso = _Paso.contando;
  int? _esperado;
  int? _contado;
  Resumen? _resumen;
  var _cobrosQr = 0;

  int? get _total {
    if (_porTotal) return _totalEscrito;
    var s = 0;
    for (final e in _cantidades.entries) {
      s += e.key * e.value;
    }
    return s;
  }

  bool get _puedeCerrarSolo =>
      _salir || (!_toco && _paso == _Paso.contando);

  String get _titulo => switch (widget.momento) {
    MomentoCaja.abrir => '¿Con cuánto empezás hoy?',
    MomentoCaja.cerrar => 'Cerrar la caja',
    MomentoCaja.otro => 'Contar ahora',
  };

  String get _boton => switch (widget.momento) {
    MomentoCaja.abrir => 'Abrir la caja',
    MomentoCaja.cerrar => 'Terminé de contar',
    MomentoCaja.otro => 'Anotar el conteo',
  };

  Future<void> _alVolver() async {
    if (_guardando || _salir) return;
    if (_paso == _Paso.resumen) {
      _listo();
      return;
    }
    if (_toco && !await confirmarSalir(context)) return;
    if (!mounted) return;
    _cerrar(null);
  }

  void _cerrar(ResultadoConteo? r) {
    if (_salir) return;
    setState(() => _salir = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final nav = Navigator.of(context);
      if (nav.canPop()) nav.pop(r);
    });
  }

  void _listo() {
    final c = _contado;
    if (c == null) {
      _cerrar(null);
      return;
    }
    _cerrar(
      ResultadoConteo(
        centavos: c,
        esperado: _esperado,
        momento: widget.momento,
      ),
    );
  }

  Future<void> _terminar() async {
    if (_guardando || _guardado || _salir) return;
    final total = _total;
    if (total == null) {
      avisar(context, 'Escribí el total.', tipo: TipoAviso.atencion);
      return;
    }
    // Sin tocar nada no se anota un 0 que ella no contó (regla 4).
    if (!_porTotal && total == 0) {
      avisar(
        context,
        'Todavía no contaste nada.',
        detalle: 'Si no hay plata, tocá «Escribir el total nomás» y poné 0.',
        tipo: TipoAviso.atencion,
      );
      return;
    }
    setState(() => _guardando = true);
    try {
      final esperado = await ref.read(libroProvider).cajaEsperada();
      if (!mounted || _salir) return;
      if (widget.momento == MomentoCaja.cerrar &&
          esperado != null &&
          esperado != total) {
        setState(() {
          _esperado = esperado;
          _contado = total;
          _paso = _Paso.comparar;
          _guardando = false;
        });
        return;
      }
      await _guardarYa(total, esperado);
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      avisar(context, avisoNoPudeLeer, tipo: TipoAviso.error);
    }
  }

  Future<void> _guardarAsi() async {
    if (_guardando || _guardado || _salir) return;
    final total = _contado;
    if (total == null) return;
    setState(() => _guardando = true);
    try {
      // Otra vez, antes de escribir: por si anuló algo al revisar.
      final esperado = await ref.read(libroProvider).cajaEsperada();
      if (!mounted || _salir) return;
      await _guardarYa(total, esperado);
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      avisar(context, avisoNoPudeLeer, tipo: TipoAviso.error);
    }
  }

  Future<void> _guardarYa(int total, int? esperado) async {
    final billetes = _porTotal
        ? null
        : {
            for (final e in _cantidades.entries)
              if (e.value > 0) e.key: e.value,
          };
    try {
      await ref.read(libroProvider).registrarConteoCaja(
        total,
        momento: widget.momento,
        billetes: billetes,
      );
    } on ReglaRota catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      avisar(context, e.mensaje, tipo: TipoAviso.error);
      return;
    }
    refrescarTodo(ref);
    if (!mounted) return;
    _contado = total;
    _esperado = esperado;
    if (widget.momento == MomentoCaja.cerrar) {
      try {
        await _cargarResumen();
      } catch (_) {
        if (mounted) avisar(context, avisoNoPudeLeer, tipo: TipoAviso.error);
        _listo();
        return;
      }
      if (!mounted) return;
      setState(() {
        _paso = _Paso.resumen;
        _guardado = true;
        _guardando = false;
      });
      return;
    }
    final frase = widget.momento == MomentoCaja.abrir
        ? 'Caja abierta con ${textoDesdeCentavos(total)}'
        : (ResultadoConteo(
                centavos: total,
                esperado: esperado,
                momento: widget.momento,
              ).frase ??
              '');
    final atencion = frase.startsWith('Faltan') || frase.startsWith('Sobran');
    avisar(
      context,
      frase,
      tipo: atencion ? TipoAviso.atencion : TipoAviso.bien,
    );
    _listo();
  }

  Future<void> _cargarResumen() async {
    final libro = ref.read(libroProvider);
    final ahora = ref.read(relojProvider)();
    final (desde, hasta) = rangoDeHoy(ahora);
    final resumen = await libro.resumenEntre(desde, hasta);
    final hist = await ref.read(estadisticasProvider).historialEntre(desde, hasta);
    final cobrosQr = hist
        .where((v) => v.forma == 'qr' && v.esCobro && !v.anulada)
        .fold<int>(0, (s, v) => s + v.totalCentavos);
    _resumen = resumen;
    _cobrosQr = cobrosQr;
  }

  void _otraVez() {
    setState(() {
      for (final d in denominacionesCentavos) {
        _cantidades[d] = 0;
      }
      _totalEscrito = null;
      _porTotal = false;
      _paso = _Paso.contando;
      _guardando = false;
    });
  }

  Future<void> _verAnotado() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PantallaHistorial()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_guardando && _puedeCerrarSolo,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _alVolver();
      },
      child: Scaffold(
        backgroundColor: Estilo.fondo,
        body: Column(
          children: [
            EncabezadoPantalla(titulo: _titulo, ayuda: Ayuda.contarCaja),
            Expanded(child: _cuerpo()),
            if (_paso == _Paso.contando) _barra(),
            if (_paso == _Paso.resumen) _botonListo(),
          ],
        ),
      ),
    );
  }

  Widget _cuerpo() => switch (_paso) {
    _Paso.contando => _listaConteo(),
    _Paso.comparar => _comparacion(),
    _Paso.resumen => _resumenDia(),
  };

  Widget _listaConteo() {
    final ayuda = widget.momento == MomentoCaja.cerrar
        ? 'Contá lo que hay. Después lo comparamos.'
        : widget.momento == MomentoCaja.abrir
        ? 'Billetes y monedas con los que abrís.'
        : 'Contá lo que hay ahora.';
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      children: [
        Text(
          ayuda,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, color: Estilo.textoOscuro),
        ),
        TextButton(
          key: const Key('escribir_total'),
          style: TextButton.styleFrom(
            minimumSize: Size.fromHeight(altoConLetra(context, 60)),
            foregroundColor: Estilo.azul,
            textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          onPressed: () => setState(() {
            _porTotal = !_porTotal;
            if (_totalEscrito != null || _cantidades.values.any((n) => n > 0)) {
              _toco = true;
            }
          }),
          child: Text(
            _porTotal ? 'Contar por billete' : 'Escribir el total nomás',
            textAlign: TextAlign.center,
          ),
        ),
        if (_porTotal)
          TecladoEnPantalla(
            alCambiar: (c) => setState(() {
              _totalEscrito = c;
              if (c != null) _toco = true;
            }),
          )
        else
          SelectorDeBilletes(
            cantidades: _cantidades,
            alCambiar: (d, n) => setState(() {
              _cantidades[d] = n;
              _toco = true;
            }),
          ),
      ],
    );
  }

  Widget _barra() {
    final total = _total;
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'TOTAL',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Estilo.azul,
                ),
              ),
              Text(
                total == null ? '—' : textoDesdeCentavos(total),
                key: const Key('total_conteo'),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Estilo.textoOscuro,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('anotar_conteo'),
                style: botonGrande(Estilo.azul, Colors.white),
                onPressed: _guardando ? null : _terminar,
                child: Text(_boton, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _comparacion() {
    final contado = _contado ?? 0;
    final esperado = _esperado ?? 0;
    final falta = contado < esperado;
    final frase = ResultadoConteo(
      centavos: contado,
      esperado: esperado,
      momento: widget.momento,
    ).frase!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          frase,
          key: const Key('diferencia_caja'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: falta ? Estilo.deuda : Estilo.textoOscuro,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Contaste ${textoDesdeCentavos(contado)}.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, color: Estilo.textoOscuro),
        ),
        Text(
          'Debería haber ${textoDesdeCentavos(esperado)}.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, color: Estilo.textoOscuro),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('contar_otra_vez'),
          style: botonGrande(Estilo.azul, Colors.white),
          onPressed: _guardando ? null : _otraVez,
          child: const Text('Contar otra vez', textAlign: TextAlign.center),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          key: const Key('ver_lo_anotado'),
          style: OutlinedButton.styleFrom(
            minimumSize: Size.fromHeight(altoConLetra(context, 60)),
            foregroundColor: Estilo.azul,
            side: const BorderSide(color: Estilo.azul, width: 2),
            textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          onPressed: _verAnotado,
          child: const Text('Ver lo que anoté', textAlign: TextAlign.center),
        ),
        const SizedBox(height: 10),
        FilledButton(
          key: const Key('guardar_asi'),
          style: botonGrande(Estilo.deuda, Colors.white),
          onPressed: _guardando ? null : _guardarAsi,
          child: const Text('Guardar así', textAlign: TextAlign.center),
        ),
      ],
    );
  }

  Widget _resumenDia() {
    final r = _resumen;
    final contado = _contado ?? 0;
    final esperado = _esperado;
    final cuadra = esperado != null && esperado == contado;
    final enBilletes = r == null ? 0 : r.ventas - (r.porQr - _cobrosQr);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (esperado != null)
          Text(
            cuadra
                ? '¡Cuadra!'
                : (ResultadoConteo(
                    centavos: contado,
                    esperado: esperado,
                    momento: widget.momento,
                  ).frase!),
            key: Key(cuadra ? 'cuadra' : 'diferencia_caja'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: cuadra
                  ? Estilo.cobrar
                  : contado < esperado
                  ? Estilo.deuda
                  : Estilo.textoOscuro,
            ),
          ),
        if (r != null) ...[
          const SizedBox(height: 12),
          _res('Vendiste', r.ventas, 'resumen_vendiste'),
          _res('En billetes', enBilletes, 'resumen_billetes'),
          _res('En QR', r.porQr, 'resumen_qr'),
          _res('Te fiaron', r.fiado, 'resumen_fiado'),
          _res('Te pagaron', r.cobros, 'resumen_pagaron'),
          _res('Gastaste', r.gastos, 'resumen_gastos'),
          if (r.puso > 0) _res('Pusiste plata', r.puso, 'resumen_puso'),
          if (r.devolvieron > 0)
            _res('Te devolvieron', r.devolvieron, 'resumen_devolvieron'),
          if (r.saco > 0) _res('Sacaste plata', r.saco, 'resumen_saco'),
          if (r.presto > 0) _res('Prestaste', r.presto, 'resumen_presto'),
          if (r.compras > 0) _res('Compraste', r.compras, 'resumen_compras'),
        ],
      ],
    );
  }

  Widget _res(String nombre, int centavos, String clave) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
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
            textoDesdeCentavos(centavos),
            key: Key(clave),
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Estilo.textoOscuro,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _botonListo() => Material(
    color: Colors.white,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          key: const Key('listo_cierre'),
          style: botonGrande(Estilo.cobrar, Colors.white),
          onPressed: _listo,
          child: const Text('Listo', textAlign: TextAlign.center),
        ),
      ),
    ),
  );
}

/// Billetes y monedas para contar o para anotar plata. Arranca en las cantidades que le pasen.
class SelectorDeBilletes extends StatelessWidget {
  const SelectorDeBilletes({
    super.key,
    required this.cantidades,
    required this.alCambiar,
  });

  final Map<int, int> cantidades;
  final void Function(int denominacion, int cantidad) alCambiar;

  void _poner(int d, int n) {
    if (n < 0 || n > 999) return;
    alCambiar(d, n);
  }

  Future<void> _escribir(BuildContext context, int d) async {
    final actual = cantidades[d] ?? 0;
    final ctrl = TextEditingController(text: actual == 0 ? '' : '$actual');
    final n = await showDialog<int>(
      context: context,
      builder: (ctx) => Dialog(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '¿Cuántos de ${textoDesdeCentavos(d)}?',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Estilo.textoOscuro,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('campo_cantidad'),
                controller: ctrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                decoration: const InputDecoration(hintText: '0'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('listo_cantidad'),
                style: botonGrande(Estilo.azul, Colors.white),
                onPressed: () {
                  final t = ctrl.text.trim();
                  if (t.isEmpty) {
                    Navigator.pop(ctx, 0);
                    return;
                  }
                  final v = int.tryParse(t);
                  if (v == null || v < 0) return;
                  Navigator.pop(ctx, v > 999 ? 999 : v);
                },
                child: const Text('Listo'),
              ),
            ],
          ),
        ),
      ),
    );
    if (n == null || !context.mounted) return;
    _poner(d, n);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _grupo(context, 'Billetes', denominacionesCentavos.where((d) => d >= 1000)),
        _grupo(context, 'Monedas', denominacionesCentavos.where((d) => d < 1000)),
      ],
    );
  }

  Widget _grupo(BuildContext context, String titulo, Iterable<int> dens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            titulo,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Estilo.azul,
            ),
          ),
        ),
        for (final d in dens) _renglon(context, d),
      ],
    );
  }

  Widget _renglon(BuildContext context, int d) {
    final n = cantidades[d] ?? 0;
    final alto = altoConLetra(context, 60);
    final boton = FilledButton.styleFrom(
      minimumSize: Size(60, alto),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: Estilo.azul,
      foregroundColor: Colors.white,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _dibujo(d),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  textoDesdeCentavos(d),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Estilo.textoOscuro,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  textoDesdeCentavos(d * n),
                  key: Key('subtotal_$d'),
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Estilo.textoOscuro,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              FilledButton(
                key: Key('menos_$d'),
                style: boton,
                onPressed: () => _poner(d, n - 1),
                child: const FittedBox(child: Icon(Icons.remove, size: 32)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  key: Key('cantidad_$d'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(0, alto),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    side: const BorderSide(color: Estilo.azul, width: 2),
                    foregroundColor: Estilo.textoOscuro,
                  ),
                  onPressed: () => _escribir(context, d),
                  child: FittedBox(
                    child: Text(
                      '$n',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: Key('mas_$d'),
                style: boton,
                onPressed: () => _poner(d, n + 1),
                child: const FittedBox(child: Icon(Icons.add, size: 32)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dibujo(int d) {
    final billete = d >= 1000;
    return Container(
      key: Key('dibujo_$d'),
      width: billete ? 56 : 40,
      height: billete ? 32 : 40,
      decoration: BoxDecoration(
        color: _color(d),
        shape: billete ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: billete ? BorderRadius.circular(4) : null,
        border: Border.all(color: Estilo.textoOscuro, width: 2),
      ),
    );
  }
}

/// Qué hacer al abrir si el último conteo fue un cierre.
enum DecisionApertura { contar, misma, cancelar }

/// Si el último conteo fue un cierre y la caja no cambió, pregunta si hay lo mismo.
/// Si cambió, o el último conteo no fue un cierre, hay que contar.
Future<DecisionApertura> decidirApertura(
  BuildContext context,
  Libro libro,
  int ahora,
) async {
  final lista = await libro.conteosCajaEntre(0, ahora + 1);
  if (lista.isEmpty) return DecisionApertura.contar;
  final ultimo = lista.last;
  if (ultimo.momento != MomentoCaja.cerrar) return DecisionApertura.contar;
  final esperada = await libro.cajaEsperada();
  if (esperada == null || esperada != ultimo.centavos) {
    return DecisionApertura.contar;
  }
  if (!context.mounted) return DecisionApertura.cancelar;
  final seguir = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Al cerrar contaste ${textoBs(ultimo.centavos)}. ¿Hay lo mismo?',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Estilo.textoOscuro,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('hay_lo_mismo'),
              style: botonGrande(Estilo.azul, Colors.white, letra: 20),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sí, hay lo mismo', textAlign: TextAlign.center),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              key: const Key('contar_de_nuevo'),
              style: OutlinedButton.styleFrom(
                minimumSize: Size.fromHeight(altoConLetra(ctx, 60)),
                foregroundColor: Estilo.azul,
                side: const BorderSide(color: Estilo.azul, width: 2),
                textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Contar de nuevo', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    ),
  );
  if (seguir != true) {
    return seguir == false ? DecisionApertura.contar : DecisionApertura.cancelar;
  }
  if (!context.mounted) return DecisionApertura.cancelar;
  try {
    await libro.registrarConteoCaja(
      ultimo.centavos,
      momento: MomentoCaja.abrir,
      billetes: ultimo.billetes.isEmpty ? null : ultimo.billetes,
    );
  } on ReglaRota catch (e) {
    if (context.mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
    return DecisionApertura.cancelar;
  }
  if (context.mounted) {
    avisar(context, 'Caja abierta con ${textoBs(ultimo.centavos)}');
  }
  return DecisionApertura.misma;
}

Color _color(int centavos) => switch (centavos) {
  20000 => const Color(0xFF8D6E63),
  10000 => const Color(0xFFB3241C),
  5000 => const Color(0xFF5E3A87),
  2000 => const Color(0xFFE07A1F),
  1000 => const Color(0xFF1F4E9A),
  500 => const Color(0xFFC4A35A),
  200 => const Color(0xFFB0B0B0),
  100 => const Color(0xFFD4A017),
  50 => const Color(0xFF8A8A8A),
  20 => const Color(0xFF9E9E9E),
  _ => const Color(0xFFBDBDBD),
};
