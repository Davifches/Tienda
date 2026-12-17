import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import 'mercaderia.dart';
import 'piezas/cartelito_precio.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'producto.dart';
import 'proveedores.dart';

/// «Repasar precios»: uno por vez. Se puede salir y seguir otro día.
class PantallaRepaso extends ConsumerStatefulWidget {
  const PantallaRepaso({super.key});

  @override
  ConsumerState<PantallaRepaso> createState() => _PantallaRepasoState();
}

class _PantallaRepasoState extends ConsumerState<PantallaRepaso> {
  List<ProductoVista> _cola = [];
  List<ProductoVista> _vendibles = [];
  AvanceRepaso? _avance;
  var _primera = true;
  var _cargando = true;
  var _ocupado = false;
  String? _error;
  var _sinAnotar = false;
  ({String id, EstadoProducto anterior, String nombre})? _deshacer;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final libro = ref.read(libroProvider);
    try {
      final sinPrecio = await libro.productosSinPrecio();
      final lista = await libro.productosParaRepasar();
      final sinIds = {for (final p in sinPrecio) p.id};
      final ordenada = <ProductoVista>[
        ...sinPrecio,
        for (final p in lista)
          if (!sinIds.contains(p.id)) p,
      ];
      final avance = await libro.avanceRepaso();
      final vendibles = await libro.buscarProductos(
        '',
        estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
      );
      if (!mounted) return;
      refrescarTodo(ref);
      setState(() {
        _cargando = false;
        _ocupado = false;
        _error = null;
        _sinAnotar = false;
        _avance = avance;
        _vendibles = vendibles;
        final porId = {for (final p in ordenada) p.id: p};
        if (_primera) {
          _cola = ordenada;
          _primera = false;
        } else {
          final orden = <ProductoVista>[
            for (final p in _cola)
              if (porId.containsKey(p.id)) porId[p.id]!,
          ];
          final ya = {for (final p in orden) p.id};
          final nuevos = [
            for (final p in ordenada)
              if (!ya.contains(p.id)) p,
          ];
          _cola = [...nuevos, ...orden];
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _ocupado = false;
        _error = 'No pude leer esto. Cerrá la pantalla y abrila de nuevo.';
      });
    }
  }

  Future<void> _si(ProductoVista p) async {
    if (p.precioVenta == null) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PantallaProducto(id: p.id)),
      );
      if (mounted) await _cargar();
      return;
    }
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final libro = ref.read(libroProvider);
    try {
      await libro.confirmarPrecio(p.id);
    } on ReglaRota catch (e) {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _error = e.mensaje;
        });
      }
      return;
    }
    if (mounted) await _cargar();
  }

  Future<void> _noVendo(ProductoVista p) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final libro = ref.read(libroProvider);
    final anterior = p.estado;
    try {
      await libro.cambiarEstado(p.id, EstadoProducto.inactivo);
    } on ReglaRota catch (e) {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _error = e.mensaje;
        });
      }
      return;
    }
    if (!mounted) return;
    _deshacer = (id: p.id, anterior: anterior, nombre: p.nombre);
    await _cargar();
  }

  Future<void> _deshacerAhora() async {
    final d = _deshacer;
    if (d == null || _ocupado) return;
    setState(() => _ocupado = true);
    final libro = ref.read(libroProvider);
    try {
      await libro.cambiarEstado(d.id, d.anterior);
    } on ReglaRota catch (e) {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _error = e.mensaje;
        });
      }
      return;
    }
    if (!mounted) return;
    _deshacer = null;
    await _cargar();
  }

  void _despues() {
    setState(() {
      _error = null;
      _sinAnotar = true;
      if (_cola.length >= 2) {
        final actual = _cola.removeAt(0);
        _cola.add(actual);
      }
    });
  }

  Future<void> _cambiar(ProductoVista p) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => PantallaProducto(id: p.id)));
    if (mounted) await _cargar();
  }

  String _progreso(ProductoVista? p) {
    if (p?.estante != null) {
      final mismo = _vendibles.where((x) => x.estante == p!.estante);
      final listos = mismo.where((x) => x.precioConfirmado).length;
      return '${p!.estante}: $listos de ${mismo.length} listos';
    }
    final a = _avance;
    if (a == null) return '';
    return '${a.confirmados} de ${a.total} listos';
  }

  double _fraccion(ProductoVista? p) {
    if (p?.estante != null) {
      final mismo = _vendibles.where((x) => x.estante == p!.estante).toList();
      if (mismo.isEmpty) return 0;
      final listos = mismo.where((x) => x.precioConfirmado).length;
      return listos / mismo.length;
    }
    final a = _avance;
    if (a == null || a.total == 0) return 0;
    return a.confirmados / a.total;
  }

  @override
  Widget build(BuildContext context) {
    final actual = _cola.isEmpty ? null : _cola.first;
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Repasar precios'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                if (_deshacer != null) ...[
                  Text(
                    '«${nombreVisible(_deshacer!.nombre)}» ya no lo vendés.',
                    style: const TextStyle(fontSize: 20, height: 1.25),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    key: const Key('deshacer'),
                    style: _boton(Colors.white, Estilo.azul),
                    onPressed: _ocupado ? null : _deshacerAhora,
                    child: const Text('Deshacer', textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  _progreso(actual),
                  key: const Key('avance'),
                  style: const TextStyle(
                    fontSize: 18,
                    color: Color(0xFF4A5068),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 12,
                    value: _fraccion(actual),
                    color: Estilo.azul,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                if (_cargando)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  Text(
                    _error!,
                    style: const TextStyle(fontSize: 18, color: Estilo.deuda),
                  )
                else if (actual == null)
                  const Text(
                    'No queda ninguno por repasar. Podés salir y seguir otro día.',
                    style: TextStyle(fontSize: 22, height: 1.25),
                  )
                else ...[
                  Center(
                    child: FotoProducto(
                      fotoRuta: actual.fotoRuta,
                      codigoOrigen: actual.codigoOrigen,
                      estante: actual.estante,
                      lado: 140,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    nombreVisible(actual.nombre),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: CartelitoPrecio(
                      centavos: actual.precioVenta,
                      confirmado: actual.precioConfirmado,
                      tamano: 36,
                    ),
                  ),
                  if (actual.precioVenta != null) ...[
                    const SizedBox(height: 8),
                    const Text(
                      '¿Lo vendés a este precio?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Color(0xFF4A5068)),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (_sinAnotar)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        'No anoté nada.',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  FilledButton(
                    key: Key(
                      actual.precioVenta == null
                          ? 'poner_precio'
                          : 'si_esta_bien',
                    ),
                    style: _boton(Estilo.cobrar, Colors.white),
                    onPressed: _ocupado ? null : () => _si(actual),
                    child: Text(
                      actual.precioVenta == null
                          ? 'Poner precio'
                          : 'Sí, está bien',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    key: const Key('cambiar_precio'),
                    style: _boton(Estilo.azul, Colors.white),
                    onPressed: _ocupado ? null : () => _cambiar(actual),
                    child: const Text(
                      'Cambiar precio',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          key: const Key('ya_no_vendo'),
                          style: _boton(Colors.white, Estilo.deuda),
                          onPressed: _ocupado ? null : () => _noVendo(actual),
                          child: const Text(
                            'Ya no lo vendo',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          key: const Key('despues'),
                          style: _boton(Colors.white, Estilo.azul),
                          onPressed: _ocupado ? null : _despues,
                          child: const Text(
                            'Después',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

ButtonStyle _boton(Color fondo, Color tinta) => FilledButton.styleFrom(
  minimumSize: const Size(0, Estilo.botonAlto),
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
  textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
  backgroundColor: fondo,
  foregroundColor: tinta,
);
