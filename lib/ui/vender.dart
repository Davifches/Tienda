import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'proveedores.dart';

/// Pantalla «Vender»: tocar la foto suma 1; abajo, el total y tres botones grandes.
/// Una venta común: tocar producto(s) → «Cobrar». (≤3 toques)
class PantallaVender extends ConsumerStatefulWidget {
  const PantallaVender({super.key});

  @override
  ConsumerState<PantallaVender> createState() => _PantallaVenderState();
}

class _PantallaVenderState extends ConsumerState<PantallaVender> {
  final Map<String, int> _carrito = {};
  bool _ocupado = false;

  int _total(List<ProductoVista> productos) {
    var t = 0;
    for (final p in productos) {
      final n = _carrito[p.id];
      if (n != null && p.precioVenta != null) {
        t += montoLinea(p.precioVenta!, n);
      }
    }
    return t;
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
      );
  }

  Future<void> _anotar(TipoSalida tipo) async {
    if (_carrito.isEmpty || _ocupado) return;
    final libro = ref.read(libroProvider);
    String? cuenta;
    if (tipo == TipoSalida.fiado) {
      cuenta = await _elegirCliente();
      if (cuenta == null) return;
    } else if (tipo == TipoSalida.consumoPropio) {
      cuenta = await libro.cuentaPropia();
    }
    setState(() => _ocupado = true);
    try {
      await libro.registrarVentaVarios(
        Map.of(_carrito),
        tipo: tipo,
        cuentaId: cuenta,
      );
      _carrito.clear();
      refrescarTodo(ref);
      _avisar(switch (tipo) {
        TipoSalida.venta => 'Venta anotada',
        TipoSalida.fiado => 'Fiado anotado',
        TipoSalida.consumoPropio => 'Anotado para vos',
      });
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<String?> _elegirCliente() async {
    final libro = ref.read(libroProvider);
    final clientes = await libro.cuentasClientes();
    if (!mounted) return null;
    return showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('¿A quién le fiás?'),
        children: [
          for (final c in clientes)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, c.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(c.nombre, style: const TextStyle(fontSize: 22)),
              ),
            ),
          SimpleDialogOption(
            onPressed: () async {
              final nombre = await _pedirTexto(
                ctx,
                'Nombre del cliente',
                'Cliente nuevo',
              );
              if (nombre == null || nombre.trim().isEmpty) return;
              final id = await libro.crearCuenta(nombre);
              if (ctx.mounted) Navigator.pop(ctx, id);
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('+ Cliente nuevo', style: TextStyle(fontSize: 22)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _ponerPrecio(ProductoVista p) async {
    final texto = await _pedirTexto(
      context,
      'Precio de venta (Bs)',
      p.nombre,
      teclado: const TextInputType.numberWithOptions(decimal: true),
    );
    if (texto == null) return;
    try {
      final centavos = centavosDesdeTexto(texto);
      await ref
          .read(libroProvider)
          .nuevoPrecio(p.id, esVenta: true, centavos: centavos);
      refrescarTodo(ref);
      _avisar('Precio guardado: ${textoDesdeCentavos(centavos)}');
    } on MontoInvalido catch (e) {
      _avisar('No entendí el precio: ${e.motivo}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final productos = ref.watch(productosVentaProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Vender')),
      body: productos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (lista) => lista.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Todavía no hay productos.',
                    style: TextStyle(fontSize: 22),
                  ),
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  childAspectRatio: 0.8,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: lista.length,
                itemBuilder: (_, i) => _Tarjeta(
                  producto: lista[i],
                  cantidad: _carrito[lista[i].id] ?? 0,
                  onTocar: () => lista[i].precioVenta == null
                      ? _ponerPrecio(lista[i])
                      : setState(
                          () => _carrito.update(
                            lista[i].id,
                            (n) => n + 1,
                            ifAbsent: () => 1,
                          ),
                        ),
                  onQuitar: () => setState(() {
                    final n = (_carrito[lista[i].id] ?? 0) - 1;
                    n <= 0
                        ? _carrito.remove(lista[i].id)
                        : _carrito[lista[i].id] = n;
                  }),
                ),
              ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Total: ${textoDesdeCentavos(_total(productos.value ?? const []))}',
                key: const Key('total'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      key: const Key('cobrar'),
                      onPressed: _carrito.isEmpty || _ocupado
                          ? null
                          : () => _anotar(TipoSalida.venta),
                      child: const Text('Cobrar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('fiado'),
                      onPressed: _carrito.isEmpty || _ocupado
                          ? null
                          : () => _anotar(TipoSalida.fiado),
                      child: const Text('Fiado'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('para_mi'),
                      onPressed: _carrito.isEmpty || _ocupado
                          ? null
                          : () => _anotar(TipoSalida.consumoPropio),
                      child: const Text('Para mí'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.producto,
    required this.cantidad,
    required this.onTocar,
    required this.onQuitar,
  });
  final ProductoVista producto;
  final int cantidad;
  final VoidCallback onTocar;
  final VoidCallback onQuitar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final foto = producto.fotoRuta;
    final imagen = foto != null && File(foto).existsSync()
        ? Image.file(File(foto), fit: BoxFit.cover, cacheWidth: 400)
        : ColoredBox(
            color: esquema.surfaceContainerHighest,
            child: Icon(
              Icons.shopping_basket,
              size: 56,
              color: esquema.primary,
            ),
          );
    return Card(
      clipBehavior: Clip.antiAlias,
      color: cantidad > 0 ? esquema.primaryContainer : null,
      child: InkWell(
        onTap: onTocar,
        onLongPress: cantidad > 0 ? onQuitar : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  imagen,
                  if (cantidad > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: CircleAvatar(
                        radius: 22,
                        backgroundColor: esquema.primary,
                        child: Text(
                          '$cantidad',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: esquema.onPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                  ),
                  Text(
                    producto.precioVenta == null
                        ? 'Poner precio'
                        : textoDesdeCentavos(producto.precioVenta!),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: producto.precioVenta == null
                          ? esquema.error
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Diálogo simple para escribir un texto (precio, nombre, motivo).
Future<String?> _pedirTexto(
  BuildContext context,
  String etiqueta,
  String titulo, {
  TextInputType? teclado,
}) {
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: teclado,
        style: const TextStyle(fontSize: 22),
        decoration: InputDecoration(labelText: etiqueta),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text),
          child: const Text('Listo'),
        ),
      ],
    ),
  );
}

Future<String?> pedirTexto(
  BuildContext context,
  String etiqueta,
  String titulo, {
  TextInputType? teclado,
}) => _pedirTexto(context, etiqueta, titulo, teclado: teclado);
