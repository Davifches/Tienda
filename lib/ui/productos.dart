import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'producto.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

export 'producto.dart';

/// Nombre claro de cada estado (regla 7). El valor de la base no cambia.
String nombreEstado(EstadoProducto e) => switch (e) {
  EstadoProducto.activo => 'Lo vendo',
  EstadoProducto.inactivo => 'Ahora no',
  EstadoProducto.pendienteVerificar => 'Falta mirar',
  EstadoProducto.descontinuado => 'Ya no lo traigo',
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
                floatingLabelStyle: TextStyle(fontSize: 18),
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
              'Ver también los que ya no traigo',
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
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No pude leer esto. Cerrá la pantalla y abrila de nuevo.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22),
                      ),
                    ),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final lista = snap.data!;
                if (lista.isEmpty) {
                  final busco = _buscar.text.trim().isNotEmpty;
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        busco
                            ? 'No hay productos con ese nombre.'
                            : 'Todavía no hay productos.',
                        key: const Key('lista_vacia'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22),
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
                            style: const TextStyle(fontSize: 18),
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
