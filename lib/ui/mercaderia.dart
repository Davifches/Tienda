import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'fiado_piezas.dart';
import 'llego.dart';
import 'pedido.dart';
import 'piezas/ayuda.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';

/// Barra con volver. El título puede partirse en dos líneas: no se corta.
class BarraVolver extends StatelessWidget {
  const BarraVolver(
    this.titulo, {
    super.key,
    this.ayuda,
    this.fondo = Colors.white,
    this.tinta = Estilo.azul,
  });

  final String titulo;
  final Ayuda? ayuda;
  final Color fondo;
  final Color tinta;

  @override
  Widget build(BuildContext context) {
    final btn = ayuda == null ? null : BotonAyuda(ayuda!);
    return Material(
      color: fondo,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                tooltip: 'Volver',
                iconSize: 32,
                style: IconButton.styleFrom(
                  minimumSize: const Size(60, 60),
                  foregroundColor: tinta,
                ),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(Icons.arrow_back, color: tinta),
              ),
              Expanded(
                child: TituloEncabezado(
                  titulo,
                  estilo: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: tinta,
                    height: 1.15,
                  ),
                ),
              ),
              ?btn,
            ],
          ),
        ),
      ),
    );
  }
}

final _tecla = FilledButton.styleFrom(
  minimumSize: const Size(0, Estilo.botonAlto),
  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
  backgroundColor: Colors.white,
  foregroundColor: Estilo.azul,
  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
);

ButtonStyle _relleno(Color fondo, Color tinta) => FilledButton.styleFrom(
  minimumSize: const Size(0, Estilo.botonAlto),
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
  backgroundColor: fondo,
  foregroundColor: tinta,
);

/// «Llegó mercadería» desde Inicio: buscar un producto y anotar la llegada,
/// o anotar solo el total pagado.
class PantallaMercaderia extends ConsumerStatefulWidget {
  const PantallaMercaderia({super.key});

  @override
  ConsumerState<PantallaMercaderia> createState() => _PantallaMercaderiaState();
}

const _tituloSeccion = TextStyle(fontSize: 24, fontWeight: FontWeight.w800);

class _PantallaMercaderiaState extends ConsumerState<PantallaMercaderia> {
  final _buscar = TextEditingController();
  late Future<List<ProductoVista>> _lista;
  late Future<List<PedidoVista>> _esperando;
  late Future<List<LlegadaVista>> _llegadas;

  @override
  void initState() {
    super.initState();
    _lista = _leer();
    _recargarListas();
  }

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  Future<List<ProductoVista>> _leer() => ref
      .read(libroProvider)
      .buscarProductos(
        _buscar.text,
        estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
      );

  void _recargarListas() {
    final libro = ref.read(libroProvider);
    final hasta = ref.read(relojProvider)() + const Duration(days: 2).inMilliseconds;
    _esperando = libro.pedidos();
    _llegadas = libro.llegadasEntre(0, hasta);
  }

  Future<void> _abrir(Widget pantalla) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => pantalla),
    );
    if (!mounted) return;
    setState(_recargarListas);
  }

  @override
  Widget build(BuildContext context) {
    final ahora = ref.watch(relojProvider)();
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Mercadería', ayuda: Ayuda.mercaderia),
          Expanded(
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  const Text('Estoy esperando', style: _tituloSeccion),
                  const SizedBox(height: 8),
                  FutureBuilder<List<PedidoVista>>(
                    future: _esperando,
                    builder: (context, snap) => _bloqueEsperando(snap, ahora),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('llego_sin_pedido'),
                    style: botonGrande(Estilo.azul, Colors.white),
                    onPressed: () => _abrir(const PantallaLlego()),
                    child: const Text(
                      'Llegó mercadería',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    key: const Key('anotar_pedido'),
                    style: botonGrande(Colors.white, Estilo.azul),
                    onPressed: () => _abrir(const PantallaPedido()),
                    child: const Text(
                      'Anotar un pedido',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    key: const Key('solo_total'),
                    style: _relleno(Estilo.azul, Colors.white),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PantallaPagoSuelto(),
                      ),
                    ),
                    child: const Text(
                      'Solo el total pagado',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Lo que llegó', style: _tituloSeccion),
                  const SizedBox(height: 8),
                  FutureBuilder<List<LlegadaVista>>(
                    future: _llegadas,
                    builder: (context, snap) => _bloqueLlegadas(snap),
                  ),
                  const SizedBox(height: 20),
                  const Text('Llegó un solo producto', style: _tituloSeccion),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('buscar'),
                    controller: _buscar,
                    style: const TextStyle(fontSize: 22),
                    decoration: const InputDecoration(
                      labelText: 'Buscar producto',
                      floatingLabelStyle: TextStyle(fontSize: 18),
                      prefixIcon: Icon(Icons.search, size: 32),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onChanged: (_) => setState(() {
                      _lista = _leer();
                    }),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<List<ProductoVista>>(
                    future: _lista,
                    builder: (context, snap) {
                      if (snap.hasError) {
                        return const Text(
                          'No pude leer esto. Cerrá la pantalla y abrila de nuevo.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 22, height: 1.25),
                        );
                      }
                      final lista = snap.data;
                      if (lista == null) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (lista.isEmpty) {
                        return const Text(
                          'No hay productos con ese nombre.',
                          style: TextStyle(fontSize: 22),
                        );
                      }
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final p in lista)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: FilledButton(
                                key: Key('mercaderia_${p.id}'),
                                style: _relleno(Colors.white, Estilo.azul),
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        PantallaLlegada(productoId: p.id),
                                  ),
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    p.precioVenta == null
                                        ? nombreVisible(p.nombre)
                                        : '${nombreVisible(p.nombre)}\n${textoDesdeCentavos(p.precioVenta!)}',
                                    textAlign: TextAlign.left,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bloqueEsperando(AsyncSnapshot<List<PedidoVista>> snap, int ahora) {
    if (snap.hasError) {
      return const Text(
        'No pude leer los pedidos.',
        style: TextStyle(fontSize: 20, height: 1.25),
      );
    }
    final lista = snap.data;
    if (lista == null) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (lista.isEmpty) {
      return const Text(
        'No estás esperando nada.',
        style: TextStyle(fontSize: 20, height: 1.25),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (final p in lista) _tarjetaPedido(p, ahora)],
    );
  }

  Widget _tarjetaPedido(PedidoVista p, int ahora) {
    final primeros = p.renglones.take(3).toList();
    final extra = p.renglones.length - primeros.length;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tituloDePedido(p),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Estilo.azul,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              textoParaCuando(p.paraCuando, ahora),
              style: const TextStyle(fontSize: 18, height: 1.25),
            ),
            const SizedBox(height: 8),
            for (final r in primeros) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FotoProducto(fotoRuta: r.fotoRuta, lado: 56),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${nombreVisible(r.nombre)}\n${r.cantidad == null ? 'No dijo cuántos' : '× ${r.cantidad}'}',
                      style: const TextStyle(fontSize: 18, height: 1.2, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (extra > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  extra == 1 ? 'y 1 más' : 'y $extra más',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            FilledButton(
              key: Key('llego_${p.id}'),
              style: botonGrande(Estilo.azul, Colors.white),
              onPressed: () => _abrir(PantallaLlego(pedidoId: p.id)),
              child: const Text('Llegó', textAlign: TextAlign.center),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: Key('ver_${p.id}'),
              style: botonGrande(Estilo.fondo, Estilo.azul, letra: 20),
              onPressed: () => _abrir(PantallaPedido(pedidoId: p.id)),
              child: const Text('Ver el pedido', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bloqueLlegadas(AsyncSnapshot<List<LlegadaVista>> snap) {
    if (snap.hasError) {
      return const Text(
        'No pude leer las llegadas.',
        style: TextStyle(fontSize: 20, height: 1.25),
      );
    }
    final lista = snap.data;
    if (lista == null) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (lista.isEmpty) {
      return const Text(
        'Todavía no anotaste una llegada.',
        style: TextStyle(fontSize: 20, height: 1.25),
      );
    }
    final recientes = lista.take(20);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final l in recientes)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FilledButton(
              key: Key('llegada_${l.id}'),
              style: _relleno(Colors.white, Estilo.textoOscuro),
              onPressed: () => _abrir(PantallaFacturaLlegada(llegada: l)),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _textoLlegada(l),
                  textAlign: TextAlign.left,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: Estilo.textoOscuro,
                    decoration: l.anulada ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _textoLlegada(LlegadaVista l) {
    final d = DateTime.fromMillisecondsSinceEpoch(l.fecha);
    final hora = '${dos(d.hour)}:${dos(d.minute)}';
    final quien = (l.proveedor == null || l.proveedor!.trim().isEmpty)
        ? 'Sin proveedor'
        : l.proveedor!.trim();
    final n = l.renglones.length;
    final cosas = n == 1 ? '1 producto' : '$n productos';
    var unidades = 0;
    for (final r in l.renglones) {
      unidades += r.cantidad ?? 0;
    }
    final pago = l.pagadoCentavos == null
        ? 'No salió de la caja'
        : textoDesdeCentavos(l.pagadoCentavos!);
    final base = '${fechaCorta(l.fecha)} $hora\n$quien\n$cosas · $unidades en total · $pago';
    return l.anulada ? '$base\nAnulada' : base;
  }
}

/// Solo el total, sin producto. Sale de la caja.
class PantallaPagoSuelto extends ConsumerStatefulWidget {
  const PantallaPagoSuelto({super.key});

  @override
  ConsumerState<PantallaPagoSuelto> createState() => _PantallaPagoSueltoState();
}

class _PantallaPagoSueltoState extends ConsumerState<PantallaPagoSuelto> {
  int? _monto;
  String? _aviso;
  String? _error;
  bool _ocupado = false;
  var _salir = false;

  bool get _montoEscrito => _aviso == null && _monto != null;

  Future<void> _alVolver() async {
    if (_salir) return;
    if (_montoEscrito && !await confirmarSalir(context)) return;
    if (!mounted) return;
    setState(() => _salir = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _anotar() async {
    final monto = _monto;
    if (monto == null || monto <= 0) {
      setState(() => _error = 'Escribí cuánto pagaste.');
      return;
    }
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final libro = ref.read(libroProvider);
    try {
      await libro.registrarCompra(monto, nota: 'Llegó mercadería');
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
    setState(() {
      _ocupado = false;
      _error = null;
      _aviso = 'Anotado. Salieron ${textoDesdeCentavos(monto)} de la caja.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _salir || !_montoEscrito,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _alVolver();
      },
      child: Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Llegó mercadería'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                if (_aviso != null) ...[
                  Text(
                    _aviso!,
                    key: const Key('aviso'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Estilo.deuda,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('listo'),
                    style: _relleno(Estilo.azul, Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Listo'),
                  ),
                ] else ...[
                  const Text(
                    '¿Cuánto pagaste en total?',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Sale de la caja. No hace falta elegir un producto.',
                    style: TextStyle(fontSize: 18, height: 1.25),
                  ),
                  const SizedBox(height: 12),
                  TecladoMonto(
                    alCambiar: (c) => setState(() => _monto = c),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: const TextStyle(fontSize: 18, color: Estilo.deuda),
                    ),
                  ],
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('anotar_pago'),
                    style: _relleno(Estilo.cobrar, Colors.white),
                    onPressed: _ocupado ? null : _anotar,
                    child: const Text('Anotar', textAlign: TextAlign.center),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// Cuántos llegaron y, si se sabe, cuánto se pagó.
/// Con monto: una compra (sale de la caja).
/// «No sé» y ya contado (cero o más): conteo nuevo = lo que había + lo que llegó.
/// «No sé» sin contar, o con stock negativo: pregunta el total. Nunca se asume 0.
class PantallaLlegada extends ConsumerStatefulWidget {
  const PantallaLlegada({
    super.key,
    required this.productoId,
    this.soloConteo = false,
  });

  final String productoId;

  /// «Contar»: solo cuántos hay ahora. No es una compra.
  final bool soloConteo;

  @override
  ConsumerState<PantallaLlegada> createState() => _PantallaLlegadaState();
}

enum _Paso { cuantos, pago, total, aviso }

class _PantallaLlegadaState extends ConsumerState<PantallaLlegada> {
  _Paso _paso = _Paso.cuantos;
  String? _nombre;
  int? _numero;
  int? _llegaron;
  int? _monto;
  String? _aviso;
  String? _error;
  bool _ocupado = false;
  bool _cargo = false;
  bool _stockNegativo = false;
  var _preguntando = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final libro = ref.read(libroProvider);
    final todos = await libro.buscarProductos(
      '',
      estados: EstadoProducto.values.toSet(),
    );
    if (!mounted) return;
    String? nombre;
    for (final p in todos) {
      if (p.id == widget.productoId) nombre = nombreVisible(p.nombre);
    }
    setState(() {
      _nombre = nombre;
      _cargo = true;
    });
  }

  Future<void> _atras() async {
    if (_preguntando) return;
    if (_paso == _Paso.pago) {
      if (_monto != null) {
        _preguntando = true;
        final seguir = await confirmarSalir(context);
        _preguntando = false;
        if (!seguir || !mounted) return;
      }
      setState(() {
        _paso = _Paso.cuantos;
        _numero = _llegaron;
        _monto = null;
        _error = null;
      });
    } else if (_paso == _Paso.total) {
      setState(() {
        _paso = _Paso.pago;
        _stockNegativo = false;
        _error = null;
      });
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _listoCantidad() async {
    final n = _numero;
    if (widget.soloConteo || _paso == _Paso.total) {
      if (n == null) {
        setState(
          () => _error = widget.soloConteo
              ? 'Escribí cuántos hay.'
              : 'Escribí cuántos hay en total.',
        );
        return;
      }
      await _anotarConteo(n, llego: _paso == _Paso.total);
      return;
    }
    if (n == null || n < 1) {
      setState(() => _error = 'Escribí cuántos llegaron.');
      return;
    }
    setState(() {
      _llegaron = n;
      _paso = _Paso.pago;
      _monto = null;
      _error = null;
    });
  }

  Future<void> _anotarConteo(int n, {required bool llego}) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final libro = ref.read(libroProvider);
    try {
      await libro.registrarConteo(
        widget.productoId,
        n,
        nota: llego ? 'Total contado al llegar, sin monto' : 'Conté',
      );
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
    setState(() {
      _ocupado = false;
      _paso = _Paso.aviso;
      _aviso = llego
          ? 'Conteo anotado: $n. No anoté un pago.'
          : 'Conteo anotado: $n.';
    });
  }

  Future<void> _anotarPago() async {
    final monto = _monto;
    final llegaron = _llegaron;
    if (monto == null || monto <= 0 || llegaron == null) {
      setState(
        () => _error = 'Escribí cuánto pagaste o tocá No sé cuánto pagué.',
      );
      return;
    }
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final libro = ref.read(libroProvider);
    try {
      await libro.registrarCompra(
        monto,
        productoId: widget.productoId,
        cantidad: llegaron,
        nota: 'Llegaron más',
      );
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
    setState(() {
      _ocupado = false;
      _paso = _Paso.aviso;
      _aviso = 'Anotado. Salieron ${textoDesdeCentavos(monto)} de la caja.';
    });
  }

  Future<void> _noSe() async {
    final llegaron = _llegaron;
    if (llegaron == null || _ocupado) return;
    setState(() => _ocupado = true);
    final libro = ref.read(libroProvider);
    final habia = await libro.stock(widget.productoId);
    if (!mounted) return;
    if (habia == null || habia < 0) {
      setState(() {
        _ocupado = false;
        _paso = _Paso.total;
        _numero = null;
        _stockNegativo = habia != null;
        _error = null;
      });
      return;
    }
    final total = habia + llegaron;
    try {
      await libro.registrarConteo(
        widget.productoId,
        total,
        nota: 'Llegaron $llegaron, sin monto',
      );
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
    setState(() {
      _ocupado = false;
      _paso = _Paso.aviso;
      _aviso = 'Conteo anotado: $total. No anoté un pago.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.soloConteo ? 'Contar' : 'Llegaron más';
    return PopScope(
      canPop: _paso == _Paso.cuantos || _paso == _Paso.aviso,
      onPopInvokedWithResult: (salio, _) {
        if (salio) return;
        _atras();
      },
      child: Scaffold(
        backgroundColor: Estilo.fondo,
        body: Column(
          children: [
            BarraVolver(titulo),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  if (!_cargo)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_nombre == null)
                    const Text(
                      'No está ese producto.',
                      style: TextStyle(fontSize: 22),
                    )
                  else ...[
                    Text(
                      _nombre!,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Estilo.azul,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_paso == _Paso.aviso) ...[
                      Text(
                        _aviso ?? '',
                        key: const Key('aviso'),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        key: const Key('listo'),
                        style: _relleno(Estilo.azul, Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Listo'),
                      ),
                    ] else if (_paso == _Paso.pago) ...[
                      Text(
                        'Llegaron $_llegaron.',
                        style: const TextStyle(fontSize: 22),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '¿Cuánto pagaste?',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Si ponés el monto, sale de la caja.',
                        style: TextStyle(fontSize: 18, height: 1.25),
                      ),
                      const SizedBox(height: 12),
                      TecladoMonto(
                        alCambiar: (c) => setState(() => _monto = c),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        key: const Key('anotar_pago'),
                        style: _relleno(Estilo.cobrar, Colors.white),
                        onPressed: _ocupado ? null : _anotarPago,
                        child: const Text(
                          'Anotar',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        key: const Key('no_se'),
                        style: _relleno(Colors.white, Estilo.azul),
                        onPressed: _ocupado ? null : _noSe,
                        child: const Text(
                          'No sé cuánto pagué',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Del cajón no sale nada',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, height: 1.25),
                      ),
                    ] else ...[
                      Text(
                        _paso == _Paso.total
                            ? 'Llegaron $_llegaron.'
                            : (widget.soloConteo
                                  ? '¿Cuántos hay ahora?'
                                  : '¿Cuántos llegaron?'),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      if (_paso == _Paso.total) ...[
                        const SizedBox(height: 8),
                        Text(
                          _stockNegativo
                              ? 'Se vendió más de lo contado. ¿Cuántos hay en total ahora?'
                              : '¿Cuántos hay en total?',
                          key: _stockNegativo
                              ? const Key('stock_negativo')
                              : null,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Si no lo escribís, no anoto nada.',
                          style: TextStyle(fontSize: 18, height: 1.25),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TecladoCantidad(
                        key: ValueKey(_paso),
                        inicial: _numero,
                        alCambiar: (n) => _numero = n,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        key: const Key('cant_listo'),
                        style: _relleno(Estilo.azul, Colors.white),
                        onPressed: _ocupado ? null : _listoCantidad,
                        child: const Text('Listo', textAlign: TextAlign.center),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Estilo.deuda,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Teclado de un monto. Mismas teclas que el de piezas (`tecla_1`, `tecla_borrar`).
/// La etiqueta «Borrar» entra en 360 px con la letra al 130 %.
class TecladoMonto extends StatefulWidget {
  const TecladoMonto({super.key, required this.alCambiar});

  final ValueChanged<int?> alCambiar;

  @override
  State<TecladoMonto> createState() => _TecladoMontoState();
}

class _TecladoMontoState extends State<TecladoMonto> {
  String _texto = '';

  void _tocar(String t) {
    var nuevo = _texto;
    if (t == 'borrar') {
      nuevo = _texto.isEmpty ? '' : _texto.substring(0, _texto.length - 1);
    } else if (t == ',') {
      if (_texto.contains(',')) return;
      nuevo = _texto.isEmpty ? '0,' : '$_texto,';
    } else {
      final partes = _texto.split(',');
      if (partes.length > 1 && partes[1].length >= 2) return;
      if (partes[0].length >= 7) return;
      nuevo = _texto + t;
    }
    setState(() => _texto = nuevo);
    widget.alCambiar(_centavos());
  }

  int? _centavos() {
    if (_texto.isEmpty) return null;
    try {
      return centavosDesdeTexto(_texto);
    } on MontoInvalido {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget tecla(String t, {String? etiqueta}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FilledButton(
          key: Key('tecla_$t'),
          style: _tecla,
          onPressed: () => _tocar(t),
          child: Text(
            etiqueta ?? t,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: etiqueta == null ? 26 : 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
    Widget fila(List<String> ts) =>
        Row(children: [for (final t in ts) tecla(t)]);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: Text(
            _texto.isEmpty ? '—' : 'Bs $_texto',
            key: const Key('monto_escrito'),
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Estilo.azul,
            ),
          ),
        ),
        fila(['1', '2', '3']),
        fila(['4', '5', '6']),
        fila(['7', '8', '9']),
        Row(
          children: [
            tecla(','),
            tecla('0'),
            tecla('borrar', etiqueta: 'Borrar'),
          ],
        ),
      ],
    );
  }
}

/// Números enteros: cuántos hay o cuántos llegaron. Vacío no es 0.
class TecladoCantidad extends StatefulWidget {
  const TecladoCantidad({super.key, required this.alCambiar, this.inicial});

  final ValueChanged<int?> alCambiar;

  /// Lo que ya había escrito, para no perderlo al volver del monto.
  final int? inicial;

  @override
  State<TecladoCantidad> createState() => _TecladoCantidadState();
}

class _TecladoCantidadState extends State<TecladoCantidad> {
  late String _texto = widget.inicial == null ? '' : '${widget.inicial}';

  void _tocar(String t) {
    final nuevo = t == 'borrar'
        ? (_texto.isEmpty ? '' : _texto.substring(0, _texto.length - 1))
        : (_texto.length >= 6 ? _texto : _texto + t);
    setState(() => _texto = nuevo);
    widget.alCambiar(_texto.isEmpty ? null : int.parse(_texto));
  }

  @override
  Widget build(BuildContext context) {
    Widget tecla(String t, {String? etiqueta}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FilledButton(
          key: Key('cant_$t'),
          style: _tecla,
          onPressed: () => _tocar(t),
          child: Text(
            etiqueta ?? t,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: etiqueta == null ? 26 : 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
    Widget fila(List<String> ts) =>
        Row(children: [for (final t in ts) tecla(t)]);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: Text(
            _texto.isEmpty ? '—' : _texto,
            key: const Key('cantidad_escrita'),
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: Estilo.azul,
            ),
          ),
        ),
        fila(['1', '2', '3']),
        fila(['4', '5', '6']),
        fila(['7', '8', '9']),
        Row(
          children: [
            tecla('borrar', etiqueta: 'Borrar'),
            tecla('0'),
            const Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }
}
