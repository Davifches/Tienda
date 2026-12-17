import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../datos/orden.dart';
import '../dinero/dinero.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'piezas/ordenar.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'producto.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

export 'producto.dart';

/// Nombre claro de cada estado (regla 7). El valor de la base no cambia.
String nombreEstado(EstadoProducto e) => switch (e) {
  EstadoProducto.activo => 'Lo vendo',
  EstadoProducto.inactivo => 'Por ahora no lo vendo',
  EstadoProducto.pendienteVerificar => 'Falta mirar',
  EstadoProducto.descontinuado => 'Ya no lo traigo',
};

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

  Future<List<ProductoVista>> _leer() async {
    final libro = ref.read(libroProvider);
    final lista = await libro.buscarProductos(
      _buscar.text,
      estados: {
        EstadoProducto.activo,
        EstadoProducto.inactivo,
        EstadoProducto.pendienteVerificar,
        if (_verDescontinuados) EstadoProducto.descontinuado,
      },
    );
    return aplicarOrdenProductos(
      lista: lista,
      ordenId: ordenRecordado('productos'),
      busqueda: _buscar.text,
      siBuscaSinElegir: true,
      estadisticas: ref.read(estadisticasProvider),
      libro: libro,
      ahora: ref.read(relojProvider)(),
    );
  }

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
      avisar(
        context,
        'Escribí el nombre del producto.',
        tipo: TipoAviso.atencion,
      );
      return;
    }
    try {
      final id = await ref
          .read(libroProvider)
          .crearProducto(nombre, estado: EstadoProducto.activo);
      _releer();
      if (!mounted) return;
      avisar(context, 'Producto agregado. Ahora ponele el precio.');
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => PantallaProducto(id: id)));
      _releer();
    } on ReglaRota catch (e) {
      if (mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const _Barra('Productos'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              key: const Key('buscar'),
              controller: _buscar,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                labelText: 'Buscar producto',
                floatingLabelStyle: TextStyle(fontSize: 18),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(Icons.search, size: 32, color: Estilo.azul),
              ),
              onChanged: (_) => setState(() {
                _lista = _leer();
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: BotonOrdenar(
              pantalla: 'productos',
              opciones: opcionesProducto,
              alElegir: (_) {
                setState(() {
                  _lista = _leer();
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Ver también los que ya no traigo',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                Switch(
                  key: const Key('ver_descontinuados'),
                  value: _verDescontinuados,
                  thumbColor: WidgetStateProperty.resolveWith(
                    (s) =>
                        s.contains(WidgetState.selected) ? Colors.white : null,
                  ),
                  trackColor: WidgetStateProperty.resolveWith(
                    (s) =>
                        s.contains(WidgetState.selected) ? Estilo.azul : null,
                  ),
                  onChanged: (v) => setState(() {
                    _verDescontinuados = v;
                    _lista = _leer();
                  }),
                ),
              ],
            ),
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
                  final cargandoStock =
                      ordenRecordado('productos') == Orden.masHay.name;
                  return Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: Estilo.azul),
                          if (cargandoStock) ...[
                            const SizedBox(height: 12),
                            const Text(
                              'Cargando las cantidades…',
                              key: Key('cargando_stock'),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 20),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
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
                // builder: con 600 productos solo se arman las filas a la vista.
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  itemCount: lista.length,
                  itemBuilder: (context, i) => _Fila(
                    producto: lista[i],
                    onFavorito: () async {
                      final p = lista[i];
                      await ref
                          .read(libroProvider)
                          .marcarFavorito(p.id, !p.favorito);
                      _releer();
                    },
                    onAbrir: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PantallaProducto(id: lista[i].id),
                        ),
                      );
                      _releer();
                    },
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                key: const Key('agregar_producto'),
                style: botonGrande(Estilo.azul, Colors.white, letra: 20),
                onPressed: _agregar,
                child: const Text(
                  'Agregar producto',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.producto,
    required this.onFavorito,
    required this.onAbrir,
  });

  final ProductoVista producto;
  final VoidCallback onFavorito;
  final VoidCallback onAbrir;

  @override
  Widget build(BuildContext context) {
    final p = producto;
    final arriba = p.favorito;
    return Padding(
      key: Key('fila_${p.id}'),
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onAbrir,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 0, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                FotoProducto(
                  fotoRuta: p.fotoRuta,
                  codigoOrigen: p.codigoOrigen,
                  estante: p.estante,
                  lado: 72,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombreVisible(p.nombre),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p.precioVenta == null
                            ? 'Sin precio'
                            : textoDesdeCentavos(p.precioVenta!),
                        style: const TextStyle(
                          fontSize: 18,
                          color: Estilo.textoOscuro,
                        ),
                      ),
                      if (p.estado != EstadoProducto.activo)
                        Text(
                          nombreEstado(p.estado),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Estilo.azul,
                            height: 1.15,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: Key('estrella_${p.id}'),
                  tooltip: arriba ? 'Está arriba' : 'Ponerlo arriba',
                  iconSize: 36,
                  onPressed: onFavorito,
                  icon: Icon(
                    arriba ? Icons.star : Icons.star_border,
                    color: arriba ? const Color(0xFF8A5A00) : Estilo.azul,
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

class _Barra extends StatelessWidget {
  const _Barra(this.titulo);
  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Estilo.azul,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Volver',
                iconSize: 32,
                style: IconButton.styleFrom(
                  minimumSize: const Size(60, 60),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
