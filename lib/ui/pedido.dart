import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import 'elegir_varios.dart';
import 'fiado_piezas.dart';
import 'mercaderia.dart';
import 'piezas/ayuda.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';

const _dias = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

/// «lunes 14», con el día en que se anotó o en que tiene que llegar.
String diaYNumero(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${_dias[d.weekday - 1]} ${d.day}';
}

DateTime _soloDia(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return DateTime(d.year, d.month, d.day);
}

/// Cuándo se espera. Si la fecha ya pasó, lo dice con palabras.
String textoParaCuando(int? paraCuando, int ahoraMs) {
  if (paraCuando == null) return 'No sé cuándo';
  final diff = _soloDia(paraCuando).difference(_soloDia(ahoraMs)).inDays;
  if (diff == 0) return 'Para hoy';
  if (diff == 1) return 'Mañana';
  if (diff == -1) return 'Tenía que llegar ayer';
  if (diff < -1) return 'Tenía que llegar el ${diaYNumero(paraCuando)}';
  return 'Para el ${diaYNumero(paraCuando)}';
}

/// Proveedor, o «Pedido del lunes 14» si no dijo de quién es.
String tituloDePedido(PedidoVista p) {
  final quien = p.proveedor?.trim();
  if (quien != null && quien.isNotEmpty) return quien;
  return 'Pedido del ${diaYNumero(p.fecha)}';
}

enum _Cuando { manana, dias, dia, noSe }

/// Anotar lo que pidió, o ver un pedido abierto y cerrarlo si ya no viene.
class PantallaPedido extends ConsumerStatefulWidget {
  const PantallaPedido({super.key, this.pedidoId});

  /// Si viene, es un pedido ya anotado: se puede cerrar con «Ya no viene».
  final String? pedidoId;

  @override
  ConsumerState<PantallaPedido> createState() => _PantallaPedidoState();
}

class _PantallaPedidoState extends ConsumerState<PantallaPedido> {
  final _proveedor = TextEditingController();
  final _items = <ProductoVista, int?>{};
  var _cuando = _Cuando.noSe;
  DateTime? _dia;
  var _nombres = <String>[];
  var _cargoNombres = false;
  PedidoVista? _abierto;
  var _cargoPedido = false;
  String? _error;
  var _guardando = false;
  var _preguntando = false;

  bool get _editando => widget.pedidoId != null;

  bool get _sucio {
    if (_editando) return false;
    return _items.isNotEmpty ||
        _proveedor.text.trim().isNotEmpty ||
        _cuando != _Cuando.noSe;
  }

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _proveedor.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    final libro = ref.read(libroProvider);
    final hasta = ref.read(relojProvider)() + const Duration(days: 400).inMilliseconds;
    final pedidos = await libro.pedidos(soloAbiertos: false);
    final llegadas = await libro.llegadasEntre(0, hasta);
    if (!mounted) return;
    final vistos = <String>{};
    final nombres = <String>[];
    void sumar(String? s) {
      final t = s?.trim();
      if (t == null || t.isEmpty || !vistos.add(t)) return;
      nombres.add(t);
    }

    for (final p in pedidos) {
      sumar(p.proveedor);
    }
    for (final l in llegadas) {
      sumar(l.proveedor);
    }
    PedidoVista? abierto;
    if (widget.pedidoId != null) {
      for (final p in pedidos) {
        if (p.id == widget.pedidoId) abierto = p;
      }
    }
    setState(() {
      _nombres = nombres;
      _cargoNombres = true;
      _abierto = abierto;
      _cargoPedido = true;
    });
  }

  int? _paraCuando() {
    final ahora = ref.read(relojProvider)();
    final hoy = _soloDia(ahora);
    return switch (_cuando) {
      _Cuando.manana => hoy.add(const Duration(days: 1)).millisecondsSinceEpoch,
      _Cuando.dias => hoy.add(const Duration(days: 3)).millisecondsSinceEpoch,
      _Cuando.dia => _dia == null
          ? null
          : DateTime(_dia!.year, _dia!.month, _dia!.day).millisecondsSinceEpoch,
      _Cuando.noSe => null,
    };
  }

  Future<void> _elegir() async {
    final libro = ref.read(libroProvider);
    final r = await elegirConDuda(context, libro, elegidos: Map.of(_items));
    if (r == null || !mounted) return;
    setState(() {
      _items
        ..clear()
        ..addAll(r);
      _error = null;
    });
  }

  Future<void> _elegirDia() async {
    final ahora = DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)());
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final d = await showDatePicker(
      context: context,
      initialDate: _dia ?? hoy.add(const Duration(days: 1)),
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
      helpText: '¿Qué día llega?',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (d == null || !mounted) return;
    setState(() {
      _dia = d;
      _cuando = _Cuando.dia;
      _error = null;
    });
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    if (_items.isEmpty) {
      setState(() => _error = 'Elegí qué pediste.');
      return;
    }
    if (_cuando == _Cuando.dia && _dia == null) {
      setState(() => _error = 'Elegí el día, o tocá No sé.');
      return;
    }
    _guardando = true;
    setState(() => _error = null);
    final libro = ref.read(libroProvider);
    try {
      await libro.registrarPedido(
        {for (final e in _items.entries) e.key.id: e.value},
        proveedor: _proveedor.text,
        paraCuando: _paraCuando(),
      );
    } on ReglaRota catch (e) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = e.mensaje;
        });
      }
      return;
    } catch (_) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = 'No se anotó. Probá otra vez.';
        });
      }
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<bool> _preguntarNoViene() async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Ya no viene?', style: TextStyle(fontSize: 24)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Se cierra el pedido. No cambia la caja ni cuánto hay.',
                style: TextStyle(fontSize: 20, height: 1.25),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('confirmar_no_viene'),
                style: botonGrande(Estilo.deuda, Colors.white, letra: 20),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Ya no viene', textAlign: TextAlign.center),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('seguir_pedido'),
                style: botonGrande(Estilo.fondo, Estilo.azul, letra: 20),
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('No, sigue en pie', textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
    return r ?? false;
  }

  Future<void> _yaNoViene() async {
    final p = _abierto;
    if (p == null || _guardando || _preguntando) return;
    _preguntando = true;
    final ok = await _preguntarNoViene();
    _preguntando = false;
    if (!ok || !mounted) return;
    _guardando = true;
    setState(() => _error = null);
    try {
      await ref.read(libroProvider).cancelarPedido(p.id);
    } on ReglaRota catch (e) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = e.mensaje;
        });
      }
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _atras() async {
    if (_preguntando || _guardando) return;
    if (_sucio) {
      _preguntando = true;
      final ok = await confirmarSalir(context);
      _preguntando = false;
      if (!ok || !mounted) return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_sucio && !_guardando,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _atras();
      },
      child: Scaffold(
        backgroundColor: Estilo.fondo,
        body: Column(
          children: [
            BarraVolver(
              _editando ? 'El pedido' : 'Anotar un pedido',
              ayuda: Ayuda.pedido,
            ),
            Expanded(
              child: _editando ? _vistaAbierto() : _formulario(),
            ),
            Material(
              color: Colors.white,
              elevation: 8,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_error != null) ...[
                        Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 18,
                            height: 1.25,
                            color: Estilo.deuda,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (_editando)
                        FilledButton(
                          key: const Key('ya_no_viene'),
                          style: botonGrande(Estilo.deuda, Colors.white),
                          onPressed: (_guardando || _abierto == null || !_abierto!.abierto)
                              ? null
                              : _yaNoViene,
                          child: const Text('Ya no viene', textAlign: TextAlign.center),
                        )
                      else
                        FilledButton(
                          key: const Key('guardar_pedido'),
                          style: botonGrande(Estilo.azul, Colors.white),
                          onPressed: _guardando ? null : _guardar,
                          child: const Text(
                            'Anotar el pedido',
                            textAlign: TextAlign.center,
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

  Widget _vistaAbierto() {
    if (!_cargoPedido) {
      return const Center(child: CircularProgressIndicator());
    }
    final p = _abierto;
    if (p == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Ese pedido no existe.', style: TextStyle(fontSize: 22)),
      );
    }
    if (!p.abierto) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Ese pedido ya está cerrado.',
          style: TextStyle(fontSize: 22),
        ),
      );
    }
    final ahora = ref.watch(relojProvider)();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Text(
          tituloDePedido(p),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Estilo.azul),
        ),
        const SizedBox(height: 4),
        Text(
          textoParaCuando(p.paraCuando, ahora),
          style: const TextStyle(fontSize: 20, height: 1.25),
        ),
        const SizedBox(height: 12),
        for (final r in p.renglones) _renglonLeido(r),
      ],
    );
  }

  Widget _renglonLeido(RenglonMercaderia r) {
    final cuanto = r.cantidad == null ? 'No dijo cuántos' : '× ${r.cantidad}';
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FotoProducto(fotoRuta: r.fotoRuta, lado: 56),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${nombreVisible(r.nombre)}\n$cuanto',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formulario() {
    final ahora = ref.watch(relojProvider)();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        const Text(
          'Un pedido no sale de la caja ni cambia cuánto hay. Eso pasa cuando llega.',
          style: TextStyle(fontSize: 18, height: 1.25),
        ),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('elegir_productos'),
          style: botonGrande(Estilo.azul, Colors.white),
          onPressed: _elegir,
          child: Text(
            _items.isEmpty ? 'Elegir productos' : 'Cambiar productos',
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        for (final e in _items.entries) _renglonElegido(e.key, e.value),
        const SizedBox(height: 8),
        TextField(
          key: const Key('proveedor'),
          controller: _proveedor,
          style: const TextStyle(fontSize: 22),
          decoration: const InputDecoration(
            labelText: 'Proveedor (si querés)',
            floatingLabelStyle: TextStyle(fontSize: 18),
            filled: true,
            fillColor: Colors.white,
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (!_cargoNombres)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          for (final nombre in _nombres) ...[
            const SizedBox(height: 8),
            FilledButton(
              key: Key('prov_$nombre'),
              style: botonGrande(
                _proveedor.text.trim() == nombre ? Estilo.azul : Colors.white,
                _proveedor.text.trim() == nombre ? Colors.white : Estilo.azul,
                letra: 20,
              ),
              onPressed: () => setState(() => _proveedor.text = nombre),
              child: Text(
                _proveedor.text.trim() == nombre ? '$nombre · elegido' : nombre,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        const SizedBox(height: 16),
        const Text(
          '¿Para cuándo?',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        _opcion(_Cuando.manana, 'Mañana', const Key('cuando_manana')),
        const SizedBox(height: 8),
        _opcion(_Cuando.dias, 'En unos días', const Key('cuando_dias')),
        const SizedBox(height: 8),
        _opcion(
          _Cuando.dia,
          _dia == null
              ? 'Elegir el día'
              : 'Elegir el día · ${diaYNumero(_dia!.millisecondsSinceEpoch)}',
          const Key('cuando_dia'),
          alTocar: _elegirDia,
        ),
        const SizedBox(height: 8),
        _opcion(_Cuando.noSe, 'No sé', const Key('cuando_no_se')),
        if (_cuando == _Cuando.dia && _dia != null) ...[
          const SizedBox(height: 8),
          Text(
            textoParaCuando(_paraCuando(), ahora),
            style: const TextStyle(fontSize: 18, height: 1.25),
          ),
        ],
      ],
    );
  }

  Widget _renglonElegido(ProductoVista p, int? cantidad) {
    final cuanto = cantidad == null ? 'No dijo cuántos' : '× $cantidad';
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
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
              child: Text(
                '${nombreVisible(p.nombre)}\n$cuanto',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _opcion( _Cuando c, String texto, Key clave, {VoidCallback? alTocar}) {
    final elegido = _cuando == c;
    final letra = elegido ? '$texto · elegido' : texto;
    return FilledButton(
      key: clave,
      style: botonGrande(
        elegido ? Estilo.azul : Colors.white,
        elegido ? Colors.white : Estilo.azul,
        letra: 20,
      ),
      onPressed: () {
        if (alTocar != null) {
          alTocar();
          return;
        }
        setState(() {
          _cuando = c;
          _error = null;
        });
      },
      child: Text(letra, textAlign: TextAlign.center),
    );
  }
}
