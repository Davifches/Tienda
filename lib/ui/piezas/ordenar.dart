import 'package:material_ui/material_ui.dart';

import '../../datos/estadisticas.dart';
import '../../datos/libro.dart';
import '../../datos/orden.dart';
import 'estilo.dart';

/// Lo elegido en cada pantalla, mientras la app siga abierta.
final memoriaOrden = <String, String>{};

String? ordenRecordado(String pantalla) => memoriaOrden[pantalla];

void recordarOrden(String pantalla, String id) => memoriaOrden[pantalla] = id;

void olvidarOrdenes() => memoriaOrden.clear();

typedef OpcionOrden = ({String id, String texto});

List<OpcionOrden> get opcionesProducto => [
  for (final o in Orden.values) (id: o.name, texto: nombreOrden(o)),
];

List<OpcionOrden> get opcionesVendido => [
  for (final o in OrdenVendido.values) (id: o.name, texto: nombreOrdenVendido(o)),
];

/// Aplica el orden guardado. Sin elección, la lista queda igual,
/// salvo [siBuscaSinElegir]: ahí manda el texto buscado.
Future<List<ProductoVista>> aplicarOrdenProductos({
  required List<ProductoVista> lista,
  required String? ordenId,
  required String busqueda,
  required bool siBuscaSinElegir,
  required Estadisticas estadisticas,
  required Libro libro,
  required int ahora,
}) async {
  if (ordenId == null) {
    if (siBuscaSinElegir && busqueda.trim().isNotEmpty) {
      return ordenarAlBuscar(lista, busqueda);
    }
    return lista;
  }
  final orden = Orden.values.byName(ordenId);
  Map<String, int>? vendidos;
  Map<String, int>? ultima;
  Map<String, int?>? stock;
  if (orden == Orden.masVendidos || orden == Orden.vendidosHacePoco) {
    final det = await estadisticas.vendidoEntre(
      ahora - 30 * Duration.millisecondsPerDay,
      ahora + 1,
    );
    vendidos = {
      for (final v in det)
        if (v.productoId != null) v.productoId!: v.cantidad,
    };
    ultima = {
      for (final v in det)
        if (v.productoId != null) v.productoId!: v.ultimaFecha,
    };
  }
  if (orden == Orden.masHay) {
    stock = <String, int?>{};
    for (final p in lista) {
      stock[p.id] = await libro.stock(p.id);
    }
  }
  return ordenar(
    lista,
    orden,
    vendidos: vendidos,
    ultimaVenta: ultima,
    stock: stock,
  );
}

/// Botón que abre las formas de ordenar. [chico] cabe al lado de otros botones.
class BotonOrdenar extends StatelessWidget {
  const BotonOrdenar({
    super.key,
    required this.pantalla,
    required this.opciones,
    required this.alElegir,
    this.porDefecto,
    this.chico = false,
  });

  final String pantalla;
  final List<OpcionOrden> opciones;
  final ValueChanged<String> alElegir;

  /// Si todavía no eligió, este id es el que se muestra y se usa.
  final String? porDefecto;
  final bool chico;

  String? get _marca => ordenRecordado(pantalla) ?? porDefecto;

  String get _etiqueta {
    final id = _marca;
    if (id == null) return 'Ordenar';
    final texto = opciones.where((o) => o.id == id).map((o) => o.texto).firstOrNull;
    return texto == null ? 'Ordenar' : 'Ordenar: $texto';
  }

  Future<void> _abrir(BuildContext context) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (ctx) {
        final alto = MediaQuery.sizeOf(ctx).height * 0.92;
        final marca = _marca;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: alto),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Ordenar',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  for (final o in opciones)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _Opcion(
                        opcion: o,
                        elegido: o.id == marca,
                        alTocar: () => Navigator.pop(ctx, o.id),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (id == null) return;
    recordarOrden(pantalla, id);
    alElegir(id);
  }

  @override
  Widget build(BuildContext context) {
    final boton = OutlinedButton(
      key: Key('ordenar_$pantalla'),
      style: OutlinedButton.styleFrom(
        foregroundColor: Estilo.azul,
        minimumSize: chico ? const Size(96, 60) : const Size.fromHeight(60),
        padding: EdgeInsets.symmetric(horizontal: chico ? 4 : 12, vertical: 8),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        side: const BorderSide(color: Estilo.azul, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () => _abrir(context),
      child: chico
          ? FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _etiqueta,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            )
          : Text(
              _etiqueta,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
    );
    if (!chico) return boton;
    return SizedBox(width: 96, height: 60, child: boton);
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({required this.opcion, required this.elegido, required this.alTocar});

  final OpcionOrden opcion;
  final bool elegido;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: elegido,
      button: true,
      child: FilledButton(
        key: Key('orden_${opcion.id}'),
        style: FilledButton.styleFrom(
          backgroundColor: elegido ? Estilo.azul : Estilo.fondo,
          foregroundColor: elegido ? Colors.white : Estilo.azul,
          minimumSize: const Size.fromHeight(60),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: alTocar,
        child: Text(
          elegido ? '${opcion.texto} · Elegido' : opcion.texto,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            decoration: elegido ? TextDecoration.underline : null,
            decorationColor: Colors.white,
          ),
        ),
      ),
    );
  }
}
