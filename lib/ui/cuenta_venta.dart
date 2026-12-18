import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'cobrar.dart';
import 'monto.dart';
import 'piezas/ayuda.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'venta_guardada.dart';

/// Para qué se abrió la factura. Cobrar y fiar no se saltan este paso.
enum PasoFactura { cobrar, fiar }

/// «La cuenta»: lo que lleva la venta, renglón por renglón, para revisar antes de cobrar o fiar.
/// No es una factura legal. «Está bien, cobrar» abre el cobro encima; atrás vuelve acá.
class PantallaCuenta extends ConsumerStatefulWidget {
  const PantallaCuenta({
    super.key,
    this.paso = PasoFactura.cobrar,
    this.alCobrar,
  });

  final PasoFactura paso;

  /// Abre «¿Con cuánto te paga?». Null si ella volvió atrás.
  final Future<FinCobro?> Function()? alCobrar;

  @override
  ConsumerState<PantallaCuenta> createState() => _PantallaCuentaState();
}

class _PantallaCuentaState extends ConsumerState<PantallaCuenta> {
  var _yendo = false;

  Future<void> _vaciar() async {
    final si = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Vaciar la venta?', style: TextStyle(fontSize: 24)),
        content: const Text(
          'Se saca todo lo que agregaste. No se cobra nada.',
          style: TextStyle(fontSize: 20),
        ),
        actions: [
          TextButton(
            key: const Key('vaciar_no'),
            style: TextButton.styleFrom(minimumSize: const Size(80, 60)),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No', style: TextStyle(fontSize: 22)),
          ),
          FilledButton(
            key: const Key('vaciar_si'),
            style: FilledButton.styleFrom(minimumSize: const Size(80, 60)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, vaciar', style: TextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
    if (si == true && mounted) {
      ref.read(ventaProvider.notifier).vaciar();
      Navigator.pop(context);
    }
  }

  /// Si se saca todo, no se puede cobrar: se vuelve a Vender.
  void _cambiar(void Function() accion) {
    accion();
    if (!mounted) return;
    if (ref.read(ventaProvider).vacia) Navigator.pop(context);
  }

  Future<void> _confirmar() async {
    if (_yendo) return;
    if (ref.read(ventaProvider).vacia) {
      Navigator.pop(context);
      return;
    }
    if (widget.paso == PasoFactura.fiar) {
      _yendo = true;
      Navigator.pop(context, true);
      return;
    }
    setState(() => _yendo = true);
    final seguir = widget.alCobrar;
    if (seguir == null) {
      setState(() => _yendo = false);
      return;
    }
    final fin = await seguir();
    if (!mounted) return;
    if (fin != null) {
      Navigator.pop(context, fin);
      return;
    }
    if (ref.read(ventaProvider).vacia) {
      Navigator.pop(context);
      return;
    }
    setState(() => _yendo = false);
  }

  @override
  Widget build(BuildContext context) {
    oirAvisoVenta(ref, context);
    final venta = ref.watch(ventaProvider);
    final nota = ref.read(ventaProvider.notifier);
    final ids = venta.cantidades.keys.toList();
    final fiar = widget.paso == PasoFactura.fiar;
    // Letra hasta 130 %: ya es grande, y así el monto y los botones entran en la fila.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          EncabezadoPantalla(
            titulo: 'La cuenta',
            ayuda: Ayuda.laCuenta,
            accion: venta.vacia
                ? null
                : TextButton(
                    key: const Key('vaciar'),
                    style: TextButton.styleFrom(
                      foregroundColor: Estilo.deuda,
                      minimumSize: const Size(64, 60),
                    ),
                    onPressed: _vaciar,
                    child: const Text(
                      'Vaciar',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                  ),
          ),
          Expanded(
            child: venta.vacia
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No hay nada en la cuenta.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22),
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    children: [
                      for (final id in ids)
                        if (venta.vistos[id] != null)
                          _Renglon(
                            producto: venta.vistos[id]!,
                            cantidad: venta.cantidades[id]!,
                            onRestar: () => _cambiar(() => nota.restar(id)),
                            onSumar: () => nota.sumar(venta.vistos[id]!),
                            onQuitar: () => _cambiar(() => nota.quitar(id)),
                          ),
                      for (var i = 0; i < venta.montosSueltos.length; i++)
                        _RenglonSuelto(
                          centavos: venta.montosSueltos[i],
                          onQuitar: () => _cambiar(() => nota.quitarSuelto(i)),
                        ),
                    ],
                  ),
          ),
          Material(
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total',
                            style: TextStyle(fontSize: 22, color: Estilo.textoOscuro),
                          ),
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              textoDesdeCentavos(venta.total()),
                              key: const Key('total_cuenta'),
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      key: Key(fiar ? 'esta_bien_fiar' : 'cobrar_cuenta'),
                      style: botonGrande(
                        fiar ? Estilo.deuda : Estilo.cobrar,
                        Colors.white,
                        letra: 26,
                      ),
                      onPressed: venta.vacia || _yendo ? null : _confirmar,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          fiar ? 'Está bien, fiar' : 'Está bien, cobrar',
                        ),
                      ),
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

class _Renglon extends StatelessWidget {
  const _Renglon({
    required this.producto,
    required this.cantidad,
    required this.onRestar,
    required this.onSumar,
    required this.onQuitar,
  });

  final ProductoVista producto;
  final int cantidad;
  final VoidCallback onRestar;
  final VoidCallback onSumar;
  final VoidCallback onQuitar;

  @override
  Widget build(BuildContext context) {
    final precio = producto.precioVenta ?? 0;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Row(
              children: [
                FotoProducto(
                  fotoRuta: producto.fotoRuta,
                  codigoOrigen: producto.codigoOrigen,
                  estante: producto.estante,
                  lado: 56,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombreVisible(producto.nombre),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                      Text(
                        '${textoDesdeCentavos(precio)} cada uno',
                        style: const TextStyle(
                          fontSize: 17,
                          color: Estilo.textoOscuro,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    textoDesdeCentavos(montoLinea(precio, cantidad)),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                _redondo('−', 'Quitar uno de ${nombreVisible(producto.nombre)}', onRestar),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '$cantidad',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _redondo('+', 'Agregar uno de ${nombreVisible(producto.nombre)}', onSumar),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Estilo.deuda,
                    minimumSize: const Size(64, 60),
                  ),
                  onPressed: onQuitar,
                  child: Tooltip(
                    message: 'Sacar ${nombreVisible(producto.nombre)} de la cuenta',
                    child: const Text(
                      'Sacar',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                  ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _redondo(String signo, String tooltip, VoidCallback onTap) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: Estilo.azul,
        minimumSize: const Size(60, 60),
      ),
      icon: Text(
        signo,
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _RenglonSuelto extends StatelessWidget {
  const _RenglonSuelto({required this.centavos, required this.onQuitar});

  final int centavos;
  final VoidCallback onQuitar;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Pan o caramelos',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              textoDesdeCentavos(centavos),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            Tooltip(
              message: 'Sacar pan o caramelos de la cuenta',
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Estilo.deuda,
                  minimumSize: const Size(64, 60),
                ),
                onPressed: onQuitar,
                child: const Text(
                  'Sacar',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
