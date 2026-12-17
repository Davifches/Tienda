import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'fiado_piezas.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';

/// Elige varios productos y cuántos de cada uno. Null si vuelve sin confirmar.
Future<Map<ProductoVista, int>?> elegirVarios(
  BuildContext context,
  Libro libro, {
  Map<ProductoVista, int> elegidos = const <ProductoVista, int>{},
}) {
  return Navigator.of(context).push<Map<ProductoVista, int>>(
    MaterialPageRoute(
      builder: (_) => PantallaElegirVarios(libro: libro, elegidos: elegidos),
    ),
  );
}

/// Buscador arriba, lista con foto y, abajo fijo, el total y «Listo».
class PantallaElegirVarios extends StatefulWidget {
  const PantallaElegirVarios({super.key, required this.libro, this.elegidos = const <ProductoVista, int>{}});

  final Libro libro;
  final Map<ProductoVista, int> elegidos;

  @override
  State<PantallaElegirVarios> createState() => _PantallaElegirVariosState();
}

class _PantallaElegirVariosState extends State<PantallaElegirVarios> {
  final _ctrl = TextEditingController();
  final _porId = <String, ProductoVista>{};
  final _cant = <String, int>{};
  late final Map<String, int> _inicial;
  var _busqueda = 0;
  List<ProductoVista> _lista = [];

  @override
  void initState() {
    super.initState();
    for (final e in widget.elegidos.entries) {
      if (e.value <= 0 || e.key.precioVenta == null) continue;
      _porId[e.key.id] = e.key;
      _cant[e.key.id] = e.value;
    }
    _inicial = Map<String, int>.from(_cant);
    _buscar('');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get _distinto {
    if (_cant.length != _inicial.length) return true;
    for (final e in _cant.entries) {
      if (_inicial[e.key] != e.value) return true;
    }
    return false;
  }

  int get _unidades => _cant.values.fold(0, (s, n) => s + n);

  int get _total {
    var t = 0;
    for (final e in _cant.entries) {
      final precio = _porId[e.key]?.precioVenta;
      if (precio == null || e.value <= 0) continue;
      t += montoLinea(precio, e.value);
    }
    return t;
  }

  String get _frase {
    final n = _unidades;
    final palabra = n == 1 ? '1 producto' : '$n productos';
    return '$palabra · ${textoDesdeCentavos(_total)}';
  }

  Map<ProductoVista, int> _resultado() => {
    for (final e in _cant.entries)
      if (e.value > 0 && _porId[e.key]?.precioVenta != null) _porId[e.key]!: e.value,
  };

  Future<void> _buscar(String t) async {
    final n = ++_busqueda;
    final r = await widget.libro.buscarProductos(
      t,
      estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
    );
    if (!mounted || n != _busqueda) return;
    setState(() => _lista = r);
  }

  void _sumar(ProductoVista p) {
    if (p.precioVenta == null) {
      avisar(context, 'Todavía no tiene precio. Anotalo como monto.', tipo: TipoAviso.atencion);
      return;
    }
    setState(() {
      _porId[p.id] = p;
      _cant[p.id] = (_cant[p.id] ?? 0) + 1;
    });
  }

  void _restar(String id) {
    final n = (_cant[id] ?? 0) - 1;
    setState(() {
      if (n <= 0) {
        _cant.remove(id);
      } else {
        _cant[id] = n;
      }
    });
  }

  Future<void> _alVolver() async {
    if (_distinto && !await confirmarSalir(context)) return;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _alVolver();
      },
      child: Scaffold(
        backgroundColor: Estilo.fondo,
        appBar: AppBar(
          toolbarHeight: altoConLetra(context, 64),
          title: const Text('Elegir productos'),
          leading: BackButton(onPressed: _alVolver),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                key: const Key('buscar_varios'),
                controller: _ctrl,
                style: const TextStyle(fontSize: 22),
                decoration: const InputDecoration(
                  labelText: 'Buscar producto',
                  prefixIcon: Icon(Icons.search, size: 32),
                  filled: true,
                  fillColor: Colors.white,
                  floatingLabelStyle: TextStyle(fontSize: 18),
                ),
                onChanged: _buscar,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [for (final p in _lista) _fila(p)],
              ),
            ),
            Material(
              color: Colors.white,
              elevation: 8,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _frase,
                        key: const Key('resumen_varios'),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        key: const Key('listo_varios'),
                        style: botonGrande(Estilo.azul, Colors.white),
                        onPressed: () => Navigator.of(context).pop(_resultado()),
                        child: const Text('Listo', textAlign: TextAlign.center),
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

  Widget _fila(ProductoVista p) {
    final n = _cant[p.id] ?? 0;
    final precio = p.precioVenta;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: Key('producto_${p.id}'),
              onTap: () => _sumar(p),
              child: Row(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nombreVisible(p.nombre),
                          key: Key('nombre_${p.id}'),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.15),
                        ),
                        Text(
                          precio == null ? 'Sin precio' : textoDesdeCentavos(precio),
                          style: const TextStyle(fontSize: 18, color: Estilo.textoOscuro),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (n > 0) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  signoCantidad('−', Key('menos_${p.id}'), () => _restar(p.id)),
                  Expanded(
                    child: Text(
                      '$n',
                      key: Key('cant_${p.id}'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                  ),
                  signoCantidad('+', Key('mas_${p.id}'), () => _sumar(p)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// «−» o «+» de 64. La letra grande se achica adentro para no desbordar.
Widget signoCantidad(String signo, Key clave, VoidCallback onTap) {
  return FilledButton(
    key: clave,
    style: FilledButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size.square(64),
      maximumSize: const Size.square(64),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      backgroundColor: Estilo.azul,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    onPressed: onTap,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(signo, style: const TextStyle(fontSize: 32, height: 1, fontWeight: FontWeight.w800)),
    ),
  );
}
