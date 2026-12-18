import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'elegir_varios.dart';
import 'fiado_piezas.dart';
import 'piezas/ayuda.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';

/// Lo que se guardó del cuaderno, para poder deshacerlo de un toque.
class CuadernoGuardado {
  const CuadernoGuardado({required this.grupos, required this.centavos});
  final List<String> grupos;
  final int centavos;
}

class _Linea {
  _Linea(this.producto, this.cantidad);
  final ProductoVista producto;
  int cantidad;
}

class _Monto {
  _Monto() : texto = TextEditingController();
  final TextEditingController texto;
  void dispose() => texto.dispose();
}

enum _MontoEstado { vacio, mal, bien }

/// Deuda vieja de una persona, como una factura: productos juntos y montos sueltos.
class PantallaDelCuaderno extends ConsumerStatefulWidget {
  const PantallaDelCuaderno({super.key, required this.cuenta});
  final CuentaVista cuenta;

  @override
  ConsumerState<PantallaDelCuaderno> createState() => _DelCuadernoState();
}

class _DelCuadernoState extends ConsumerState<PantallaDelCuaderno> {
  final _lineas = <_Linea>[];
  final _montos = <_Monto>[];
  var _guardando = false;

  @override
  void dispose() {
    for (final m in _montos) {
      m.dispose();
    }
    super.dispose();
  }

  bool get _sucio =>
      _lineas.isNotEmpty || _montos.any((m) => m.texto.text.trim().isNotEmpty);

  ({_MontoEstado estado, int centavos}) _leer(String t) {
    final s = t.trim();
    if (s.isEmpty) return (estado: _MontoEstado.vacio, centavos: 0);
    try {
      final c = centavosDesdeTexto(s);
      if (c <= 0) return (estado: _MontoEstado.mal, centavos: 0);
      return (estado: _MontoEstado.bien, centavos: c);
    } on MontoInvalido {
      return (estado: _MontoEstado.mal, centavos: 0);
    }
  }

  int _lineaCentavos(_Linea l) {
    final precio = l.producto.precioVenta;
    if (precio == null || l.cantidad <= 0) return 0;
    return montoLinea(precio, l.cantidad);
  }

  int get _total {
    var t = 0;
    for (final l in _lineas) {
      t += _lineaCentavos(l);
    }
    for (final m in _montos) {
      final leido = _leer(m.texto.text);
      if (leido.estado == _MontoEstado.bien) t += leido.centavos;
    }
    return t;
  }

  void _avisar(String t) => avisar(context, t, tipo: TipoAviso.atencion);

  Future<void> _alVolver() async {
    if (_guardando) return;
    if (_sucio && !await confirmarSalir(context)) return;
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _agregarProductos() async {
    final actual = {for (final l in _lineas) l.producto: l.cantidad};
    final r = await elegirVarios(
      context,
      ref.read(libroProvider),
      elegidos: actual,
    );
    if (r == null || !mounted) return;
    setState(() {
      _lineas
        ..clear()
        ..addAll([
          for (final e in r.entries)
            if (e.value > 0 && e.key.precioVenta != null) _Linea(e.key, e.value),
        ]);
    });
  }

  void _sumar(_Linea l) => setState(() => l.cantidad += 1);

  void _restar(int i) {
    setState(() {
      final l = _lineas[i];
      if (l.cantidad <= 1) {
        _lineas.removeAt(i);
      } else {
        l.cantidad -= 1;
      }
    });
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    setState(() => _guardando = true);
    try {
      final montos = <int>[];
      for (final m in _montos) {
        final leido = _leer(m.texto.text);
        if (leido.estado == _MontoEstado.vacio) continue;
        if (leido.estado == _MontoEstado.mal) {
          _avisar('No entendí un monto.');
          return;
        }
        montos.add(leido.centavos);
      }
      final cantidades = <String, int>{
        for (final l in _lineas)
          if (l.cantidad > 0 && l.producto.precioVenta != null) l.producto.id: l.cantidad,
      };
      if (montos.isEmpty && cantidades.isEmpty) {
        _avisar('Agregá un producto o un monto.');
        return;
      }
      final libro = ref.read(libroProvider);
      final grupos = <String>[];
      var centavos = 0;
      await libro.db.transaction(() async {
        if (cantidades.isNotEmpty) {
          grupos.add(
            await libro.registrarDelCuaderno(widget.cuenta.id, cantidades: cantidades),
          );
          for (final l in _lineas) {
            centavos += _lineaCentavos(l);
          }
        }
        for (final m in montos) {
          grupos.add(await libro.registrarDelCuaderno(widget.cuenta.id, montoSuelto: m));
          centavos += m;
        }
      });
      if (!mounted) return;
      Navigator.of(context).pop(CuadernoGuardado(grupos: grupos, centavos: centavos));
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    } catch (_) {
      avisar(context, 'No se anotó. Probá otra vez.', tipo: TipoAviso.error);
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
          toolbarHeight: altoConLetra(context, 72),
          title: const Text('Deuda vieja', softWrap: true, maxLines: 2),
          leading: BackButton(onPressed: _alVolver),
          actions: const [BotonAyuda(Ayuda.deudaVieja)],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const Material(
              color: Estilo.cartelito,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Esto es deuda vieja: no cuenta como venta de hoy',
                  key: Key('aviso_cuaderno'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Estilo.textoOscuro,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.cuenta.nombre,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('agregar_productos'),
              style: botonGrande(Estilo.azul, Colors.white),
              onPressed: _guardando ? null : _agregarProductos,
              child: const Text('Agregar productos', textAlign: TextAlign.center),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < _lineas.length; i++) _producto(i),
            OutlinedButton(
              key: const Key('agregar_monto'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(64)),
              onPressed: _guardando ? null : () => setState(() => _montos.add(_Monto())),
              child: const Text('Agregar un monto', textAlign: TextAlign.center, style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < _montos.length; i++) _monto(i),
            const SizedBox(height: 16),
            Text(
              'Total: ${textoDesdeCentavos(_total)}',
              key: const Key('total_cuaderno'),
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('guardar_cuaderno'),
              style: botonGrande(Estilo.azul, Colors.white),
              onPressed: _guardando ? null : _guardar,
              child: const Text('Guardar', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _producto(int i) {
    final l = _lineas[i];
    final p = l.producto;
    final precio = p.precioVenta ?? 0;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FotoProducto(
                  fotoRuta: p.fotoRuta,
                  codigoOrigen: p.codigoOrigen,
                  estante: p.estante,
                  lado: 56,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    nombreVisible(p.nombre),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${textoDesdeCentavos(precio)} × ${l.cantidad}',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              textoDesdeCentavos(_lineaCentavos(l)),
              key: Key('linea_${p.id}'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                signoCantidad('−', Key('cuaderno_menos_${p.id}'), () => _restar(i)),
                Expanded(
                  child: Text(
                    '${l.cantidad}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                ),
                signoCantidad('+', Key('cuaderno_mas_${p.id}'), () => _sumar(l)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _monto(int i) {
    final m = _montos[i];
    final mal = _leer(m.texto.text).estado == _MontoEstado.mal;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: Key('monto_$i'),
              controller: m.texto,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 26),
              decoration: InputDecoration(
                labelText: '¿Cuánto? (Bs)',
                errorText: mal ? 'No entendí ese monto' : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: Key('quitar_monto_$i'),
                onPressed: () => setState(() => _montos.removeAt(i).dispose()),
                child: const Text('Quitar', style: TextStyle(fontSize: 20)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
