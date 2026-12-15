import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

/// Nombre claro de cada estado (regla 7).
String nombreEstado(EstadoProducto e) => switch (e) {
  EstadoProducto.activo => 'Activo',
  EstadoProducto.inactivo => 'Inactivo',
  EstadoProducto.pendienteVerificar => 'Pendiente de verificar',
  EstadoProducto.descontinuado => 'Descontinuado',
};

void _avisar(BuildContext context, String texto) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
    );
}

/// «Productos»: buscar, agregar y abrir un producto para cambiarle precio, estado o stock.
class PantallaProductos extends ConsumerStatefulWidget {
  const PantallaProductos({super.key});

  @override
  ConsumerState<PantallaProductos> createState() => _PantallaProductosState();
}

class _PantallaProductosState extends ConsumerState<PantallaProductos> {
  final _buscar = TextEditingController();
  bool _verDescontinuados = false;
  late Future<List<ProductoVista>> _lista = _leer();

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  Future<List<ProductoVista>> _leer() => ref
      .read(libroProvider)
      .buscarProductos(
        _buscar.text,
        estados: {
          EstadoProducto.activo,
          EstadoProducto.inactivo,
          EstadoProducto.pendienteVerificar,
          if (_verDescontinuados) EstadoProducto.descontinuado,
        },
      );

  void _releer() {
    refrescarTodo(ref);
    setState(() {
      _lista = _leer();
    });
  }

  Future<void> _agregar() async {
    final nombre = await pedirTexto(
      context,
      'Nombre (ejemplo: Arroz 1 kg)',
      'Producto nuevo',
    );
    if (nombre == null || !mounted) return;
    if (nombre.trim().isEmpty) {
      _avisar(context, 'Escribí el nombre del producto.');
      return;
    }
    try {
      final id = await ref
          .read(libroProvider)
          .crearProducto(nombre, estado: EstadoProducto.activo);
      _releer();
      if (!mounted) return;
      _avisar(context, 'Producto agregado. Ahora ponele el precio.');
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => PantallaProducto(id: id)));
      _releer();
    } on ReglaRota catch (e) {
      if (mounted) _avisar(context, e.mensaje);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('agregar_producto'),
        onPressed: _agregar,
        icon: const Icon(Icons.add, size: 32),
        label: const Text('Agregar producto', style: TextStyle(fontSize: 20)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              key: const Key('buscar'),
              controller: _buscar,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                labelText: 'Buscar producto',
                prefixIcon: Icon(Icons.search, size: 32),
              ),
              onChanged: (_) => setState(() {
                _lista = _leer();
              }),
            ),
          ),
          SwitchListTile(
            key: const Key('ver_descontinuados'),
            title: const Text(
              'Ver también los descontinuados',
              style: TextStyle(fontSize: 18),
            ),
            value: _verDescontinuados,
            onChanged: (v) => setState(() {
              _verDescontinuados = v;
              _lista = _leer();
            }),
          ),
          Expanded(
            child: FutureBuilder(
              future: _lista,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final lista = snap.data!;
                if (lista.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No hay productos con ese nombre.',
                        style: TextStyle(fontSize: 22),
                      ),
                    ),
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  children: [
                    for (final p in lista)
                      Card(
                        child: ListTile(
                          minVerticalPadding: 12,
                          title: Text(p.nombre, style: estilo.titleMedium),
                          subtitle: Text(
                            '${p.precioVenta == null ? 'Sin precio' : textoDesdeCentavos(p.precioVenta!)}'
                            ' · ${nombreEstado(p.estado)}',
                            style: const TextStyle(fontSize: 16),
                          ),
                          leading: IconButton(
                            tooltip: p.favorito
                                ? 'Quitar de favoritos'
                                : 'Marcar favorito',
                            iconSize: 36,
                            icon: Icon(
                              p.favorito ? Icons.star : Icons.star_border,
                              color: p.favorito ? Colors.amber.shade800 : null,
                            ),
                            onPressed: () async {
                              await ref
                                  .read(libroProvider)
                                  .marcarFavorito(p.id, !p.favorito);
                              _releer();
                            },
                          ),
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PantallaProducto(id: p.id),
                              ),
                            );
                            _releer();
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Un producto: foto (todavía no), precio, estado, favorito y stock.
class PantallaProducto extends ConsumerStatefulWidget {
  const PantallaProducto({super.key, required this.id});
  final String id;

  @override
  ConsumerState<PantallaProducto> createState() => _PantallaProductoState();
}

class _PantallaProductoState extends ConsumerState<PantallaProducto> {
  late Future<(ProductoVista, int?)> _datos = _leer();

  Future<(ProductoVista, int?)> _leer() async {
    final libro = ref.read(libroProvider);
    final todos = await libro.buscarProductos(
      '',
      estados: EstadoProducto.values.toSet(),
    );
    final p = todos.firstWhere((x) => x.id == widget.id);
    return (p, await libro.stock(widget.id));
  }

  void _releer() {
    refrescarTodo(ref);
    setState(() {
      _datos = _leer();
    });
  }

  Future<void> _cambiarPrecio(ProductoVista p) async {
    final texto = await pedirTexto(
      context,
      'Precio de venta (Bs)',
      'Precio de ${p.nombre}',
      teclado: const TextInputType.numberWithOptions(decimal: true),
    );
    if (texto == null || !mounted) return;
    try {
      final centavos = centavosDesdeTexto(texto);
      // Fila nueva: el precio anterior queda en el historial (regla 2).
      await ref
          .read(libroProvider)
          .nuevoPrecio(p.id, esVenta: true, centavos: centavos);
      _releer();
      if (mounted) {
        _avisar(context, 'Precio guardado: ${textoDesdeCentavos(centavos)}');
      }
    } on MontoInvalido catch (e) {
      if (mounted) _avisar(context, 'No entendí el precio: ${e.motivo}');
    }
  }

  Future<void> _cambiarEstado(ProductoVista p) async {
    final nuevo = await showDialog<EstadoProducto>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('¿En qué estado está?'),
        children: [
          for (final e in EstadoProducto.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, e),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      e == p.estado
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        nombreEstado(e),
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    if (nuevo == null || nuevo == p.estado) return;
    await ref.read(libroProvider).cambiarEstado(p.id, nuevo);
    _releer();
  }

  Future<void> _conte(ProductoVista p) async {
    final texto = await pedirTexto(
      context,
      '¿Cuántos hay ahora?',
      'Conté ${p.nombre}',
      teclado: TextInputType.number,
    );
    if (texto == null || !mounted) return;
    final n = int.tryParse(texto.trim());
    if (n == null || n < 0) {
      _avisar(context, 'Escribí solo el número de unidades que contaste.');
      return;
    }
    await ref.read(libroProvider).registrarConteo(p.id, n);
    _releer();
    if (mounted) _avisar(context, 'Conteo anotado: $n');
  }

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme;
    Widget boton(String texto, IconData icono, VoidCallback f, Key key) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: SizedBox(
            height: 72,
            child: FilledButton.icon(
              key: key,
              onPressed: f,
              icon: Icon(icono, size: 32),
              label: Text(texto, style: const TextStyle(fontSize: 22)),
            ),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Producto')),
      body: FutureBuilder(
        future: _datos,
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Error: ${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (p, stock) = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // TODO(foto): sacar la foto con la cámara cuando se decida el paquete.
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.photo_camera,
                  size: 56,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(p.nombre, style: estilo.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Precio: ${p.precioVenta == null ? 'sin precio' : textoDesdeCentavos(p.precioVenta!)}',
                key: const Key('precio'),
                style: estilo.bodyLarge,
              ),
              Text(
                'Estado: ${nombreEstado(p.estado)}',
                key: const Key('estado'),
                style: estilo.bodyLarge,
              ),
              Text(
                stock == null ? 'Stock: sin contar' : 'Stock: $stock',
                key: const Key('stock'),
                style: estilo.bodyLarge,
              ),
              const SizedBox(height: 12),
              boton(
                'Cambiar precio',
                Icons.attach_money,
                () => _cambiarPrecio(p),
                const Key('cambiar_precio'),
              ),
              boton(
                'Cambiar estado',
                Icons.swap_horiz,
                () => _cambiarEstado(p),
                const Key('cambiar_estado'),
              ),
              boton(
                'Conté',
                Icons.inventory_2,
                () => _conte(p),
                const Key('conte'),
              ),
              SwitchListTile(
                key: const Key('favorito'),
                title: const Text('Favorito', style: TextStyle(fontSize: 22)),
                value: p.favorito,
                onChanged: (v) async {
                  await ref.read(libroProvider).marcarFavorito(p.id, v);
                  _releer();
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
