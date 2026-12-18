import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'elegir_varios.dart';
import 'fiado_piezas.dart';
import 'mercaderia.dart';
import 'piezas/ayuda.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';

class _Linea {
  _Linea({
    required this.id,
    required this.nombre,
    required this.cantidad,
    this.fotoRuta,
    this.codigo,
    this.estante,
  });

  final String id;
  final String nombre;
  final String? fotoRuta;
  final String? codigo;
  final String? estante;
  int? cantidad;
}

class _Origen {
  _Origen(this.id, this.nombre, this.pedida);
  final String id;
  final String nombre;
  final int? pedida;
}

class _Falta {
  _Falta(this.id, this.nombre, this.faltan);
  final String id;
  final String nombre;
  final int faltan;
}

enum _Paso { carga, productos, pago, resumen, faltante, contar, listo }

String _fraseFaltante(List<_Falta> fs) {
  final partes = [
    for (final f in fs) f.faltan == 1 ? '1 ${f.nombre}' : '${f.faltan} ${f.nombre}',
  ];
  final lista = partes.length == 1
      ? partes.single
      : '${partes.sublist(0, partes.length - 1).join(', ')} y ${partes.last}';
  final verbo = fs.length == 1 && fs.single.faltan == 1 ? 'Faltó' : 'Faltaron';
  final pregunta = fs.length == 1 ? '¿Las seguís esperando?' : '¿Los seguís esperando?';
  return '$verbo $lista. $pregunta';
}

String _fraseSinContar(List<_Linea> ls) {
  final nombres = [for (final l in ls) l.nombre];
  final lista = nombres.length == 1
      ? nombres.single
      : '${nombres.sublist(0, nombres.length - 1).join(', ')} y ${nombres.last}';
  return 'De estos no sé cuántos tenés: $lista.';
}

/// Llegó mercadería: varios productos, como una factura, y un solo pago.
class PantallaLlego extends ConsumerStatefulWidget {
  const PantallaLlego({super.key, this.pedidoId});

  /// Si viene de un pedido, los productos ya están puestos.
  final String? pedidoId;

  @override
  ConsumerState<PantallaLlego> createState() => _PantallaLlegoState();
}

class _PantallaLlegoState extends ConsumerState<PantallaLlego> {
  var _paso = _Paso.carga;
  var _lineas = <_Linea>[];
  var _origen = <_Origen>[];
  String? _proveedor;
  int? _paraCuando;
  String _inicial = '';
  int? _pagado;
  var _eligioNoPagar = false;
  var _muestraTeclado = false;
  var _guardando = false;
  var _ocupadoPedido = false;
  var _preguntando = false;
  String? _error;
  String? _errorCarga;
  String _aviso = '';
  var _faltantes = <_Falta>[];
  var _sinContar = <_Linea>[];

  String _firma() => _lineas.map((l) => '${l.id}=${l.cantidad}').join(';');

  bool get _sucio {
    if (_paso == _Paso.faltante || _paso == _Paso.contar || _paso == _Paso.listo) {
      return false;
    }
    if (_pagado != null || _eligioNoPagar) return true;
    return _firma() != _inicial;
  }

  bool get _libre {
    if (_paso == _Paso.carga ||
        _paso == _Paso.faltante ||
        _paso == _Paso.contar ||
        _paso == _Paso.listo) {
      return true;
    }
    if (_paso == _Paso.pago || _paso == _Paso.resumen || _guardando) return false;
    return _errorCarga != null || !_sucio;
  }

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    if (widget.pedidoId == null) {
      _inicial = _firma();
      if (mounted) setState(() => _paso = _Paso.productos);
      return;
    }
    final lista = await ref.read(libroProvider).pedidos(
      soloAbiertos: false,
      id: widget.pedidoId,
    );
    if (!mounted) return;
    if (lista.isEmpty || !lista.single.abierto) {
      setState(() {
        _paso = _Paso.productos;
        _errorCarga = lista.isEmpty
            ? 'Ese pedido no existe.'
            : 'Ese pedido ya está cerrado.';
      });
      return;
    }
    final p = lista.single;
    _proveedor = p.proveedor;
    _paraCuando = p.paraCuando;
    _origen = [
      for (final r in p.renglones)
        _Origen(r.productoId, nombreVisible(r.nombre), r.cantidad),
    ];
    _lineas = [
      for (final r in p.renglones)
        _Linea(
          id: r.productoId,
          nombre: nombreVisible(r.nombre),
          fotoRuta: r.fotoRuta,
          cantidad: r.cantidad,
        ),
    ];
    _inicial = _firma();
    setState(() => _paso = _Paso.productos);
  }

  Future<void> _atras() async {
    if (_preguntando || _guardando) return;
    if (_paso == _Paso.resumen) {
      setState(() => _paso = _Paso.pago);
      return;
    }
    if (_paso == _Paso.pago) {
      if (_pagado != null) {
        _preguntando = true;
        final ok = await confirmarSalir(context);
        _preguntando = false;
        if (!ok || !mounted) return;
      }
      setState(() {
        _paso = _Paso.productos;
        _muestraTeclado = false;
        _pagado = null;
      });
      return;
    }
    if (!_sucio) {
      Navigator.of(context).pop();
      return;
    }
    _preguntando = true;
    final ok = await confirmarSalir(context);
    _preguntando = false;
    if (ok && mounted) Navigator.of(context).pop();
  }

  void _sumar(_Linea l) {
    setState(() {
      final n = l.cantidad;
      l.cantidad = n == null ? 1 : (n >= 999999 ? n : n + 1);
      _error = null;
    });
  }

  void _restar(_Linea l) {
    final n = l.cantidad;
    if (n == null || n <= 1) return;
    setState(() {
      l.cantidad = n - 1;
      _error = null;
    });
  }

  void _sacar(_Linea l) {
    setState(() {
      _lineas.remove(l);
      _error = null;
    });
  }

  Future<void> _agregar() async {
    final libro = ref.read(libroProvider);
    final todos = await libro.buscarProductos(
      '',
      estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
    );
    if (!mounted) return;
    final porId = {for (final p in todos) p.id: p};
    final actual = <ProductoVista, int?>{};
    for (final l in _lineas) {
      final p = porId[l.id];
      if (p != null) actual[p] = l.cantidad;
    }
    final r = await elegirConDuda(context, libro, elegidos: actual);
    if (r == null || !mounted) return;
    final ids = {for (final p in r.keys) p.id};
    setState(() {
      _lineas = [
        for (final l in _lineas)
          if (!ids.contains(l.id) && porId[l.id] == null) l,
        for (final e in r.entries)
          _Linea(
            id: e.key.id,
            nombre: nombreVisible(e.key.nombre),
            fotoRuta: e.key.fotoRuta,
            codigo: e.key.codigoOrigen,
            estante: e.key.estante,
            cantidad: e.value,
          ),
      ];
      _error = null;
    });
  }

  void _aPago() {
    if (_lineas.isEmpty) {
      setState(() => _error = 'Elegí qué llegó.');
      return;
    }
    for (final l in _lineas) {
      if (l.cantidad == null) {
        setState(() => _error = 'Decí cuántos llegaron de ${l.nombre}.');
        return;
      }
      if (l.cantidad! < 1) {
        setState(() => _error = 'La cantidad tiene que ser 1 o más.');
        return;
      }
    }
    setState(() {
      _paso = _Paso.pago;
      _error = null;
    });
  }

  void _verResumen() {
    if (_pagado == null || _pagado! <= 0) {
      setState(() => _error = 'Escribí cuánto pagaste.');
      return;
    }
    setState(() {
      _eligioNoPagar = false;
      _paso = _Paso.resumen;
      _error = null;
    });
  }

  void _noPague() {
    setState(() {
      _pagado = null;
      _eligioNoPagar = true;
      _muestraTeclado = false;
      _paso = _Paso.resumen;
      _error = null;
    });
  }

  List<_Falta> _calcularFaltantes() {
    final llegados = {for (final l in _lineas) l.id: l.cantidad ?? 0};
    return [
      for (final o in _origen)
        if (o.pedida != null && (llegados[o.id] ?? 0) < o.pedida!)
          _Falta(o.id, o.nombre, o.pedida! - (llegados[o.id] ?? 0)),
    ];
  }

  String _resumen() {
    final lineas = [for (final l in _lineas) '${l.nombre}: ${l.cantidad}'];
    final total = _lineas.fold<int>(0, (s, l) => s + (l.cantidad ?? 0));
    final caja = _pagado == null
        ? 'De la caja no sale nada.'
        : 'Sale de la caja: ${textoDesdeCentavos(_pagado!)}.';
    final quien = _proveedor == null ? '' : 'De $_proveedor\n';
    return '$quien${lineas.join('\n')}\nTotal: $total\n$caja';
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    _guardando = true;
    setState(() => _error = null);
    final libro = ref.read(libroProvider);
    try {
      await libro.registrarLlegada(
        {for (final l in _lineas) l.id: l.cantidad!},
        pedidoId: widget.pedidoId,
        proveedor: _proveedor,
        pagadoCentavos: _pagado,
      );
      final sin = <_Linea>[];
      for (final l in _lineas) {
        final stock = await libro.stock(l.id);
        if (stock == null) sin.add(l);
      }
      if (!mounted) return;
      _faltantes = _calcularFaltantes();
      _sinContar = sin;
      _aviso = _pagado == null
          ? 'Anoté la llegada. De la caja no salió nada.'
          : 'Anoté la llegada. Salieron ${textoDesdeCentavos(_pagado!)} de la caja.';
      setState(() {
        _paso = _faltantes.isNotEmpty
            ? _Paso.faltante
            : (sin.isNotEmpty ? _Paso.contar : _Paso.listo);
      });
    } on ReglaRota catch (e) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = e.mensaje;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = 'No se anotó. Probá otra vez.';
      });
    }
  }

  Future<void> _seguirEsperando() async {
    if (_ocupadoPedido) return;
    _ocupadoPedido = true;
    setState(() => _error = null);
    try {
      await ref.read(libroProvider).registrarPedido(
        {for (final f in _faltantes) f.id: f.faltan},
        proveedor: _proveedor,
        paraCuando: _paraCuando,
      );
    } on ReglaRota catch (e) {
      if (mounted) {
        setState(() {
          _ocupadoPedido = false;
          _error = e.mensaje;
        });
      }
      return;
    }
    if (!mounted) return;
    _aviso = '$_aviso Lo que falta quedó anotado.';
    setState(() => _paso = _sinContar.isEmpty ? _Paso.listo : _Paso.contar);
  }

  void _noEsperar() {
    setState(() => _paso = _sinContar.isEmpty ? _Paso.listo : _Paso.contar);
  }

  Future<void> _contar(_Linea l) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PantallaLlegada(productoId: l.id, soloConteo: true),
      ),
    );
    if (!mounted) return;
    final stock = await ref.read(libroProvider).stock(l.id);
    if (!mounted || stock == null) return;
    setState(() {
      _sinContar.removeWhere((x) => x.id == l.id);
      if (_sinContar.isEmpty) _paso = _Paso.listo;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _libre,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _atras();
      },
      child: Scaffold(
        backgroundColor: Estilo.fondo,
        body: Column(
          children: [
            const BarraVolver('Llegó mercadería', ayuda: Ayuda.llego),
            Expanded(child: _cuerpo()),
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
                      ..._botones(),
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

  List<Widget> _botones() {
    if (_errorCarga != null) return const [];
    return switch (_paso) {
      _Paso.carga => const [],
      _Paso.productos => [
        FilledButton(
          key: const Key('siguiente_llegada'),
          style: botonGrande(Estilo.azul, Colors.white),
          onPressed: _aPago,
          child: const Text('Siguiente', textAlign: TextAlign.center),
        ),
      ],
      _Paso.pago => [
        if (_muestraTeclado)
          FilledButton(
            key: const Key('ver_resumen'),
            style: botonGrande(Estilo.azul, Colors.white),
            onPressed: _verResumen,
            child: const Text('Ver el resumen', textAlign: TextAlign.center),
          ),
      ],
      _Paso.resumen => [
        FilledButton(
          key: const Key('guardar_llegada'),
          style: botonGrande(Estilo.cobrar, Colors.white),
          onPressed: _guardando ? null : _guardar,
          child: const Text('Guardar', textAlign: TextAlign.center),
        ),
      ],
      _Paso.faltante => [
        FilledButton(
          key: const Key('seguir_esperando'),
          style: botonGrande(Estilo.azul, Colors.white),
          onPressed: _ocupadoPedido ? null : _seguirEsperando,
          child: const Text('Sí', textAlign: TextAlign.center),
        ),
        const SizedBox(height: 8),
        FilledButton(
          key: const Key('no_esperar'),
          style: botonGrande(Estilo.fondo, Estilo.azul),
          onPressed: _ocupadoPedido ? null : _noEsperar,
          child: const Text('No', textAlign: TextAlign.center),
        ),
      ],
      _Paso.contar => [
        FilledButton(
          key: const Key('despues'),
          style: botonGrande(Estilo.fondo, Estilo.azul),
          onPressed: () => setState(() => _paso = _Paso.listo),
          child: const Text('Después', textAlign: TextAlign.center),
        ),
      ],
      _Paso.listo => [
        FilledButton(
          key: const Key('listo'),
          style: botonGrande(Estilo.azul, Colors.white),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Listo', textAlign: TextAlign.center),
        ),
      ],
    };
  }

  Widget _cuerpo() {
    if (_paso == _Paso.carga) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorCarga != null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(_errorCarga!, style: const TextStyle(fontSize: 22, height: 1.25)),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: switch (_paso) {
        _Paso.pago => _pago(),
        _Paso.resumen => _paginaResumen(),
        _Paso.faltante => _paginaFaltante(),
        _Paso.contar => _paginaContar(),
        _Paso.listo => _paginaListo(),
        _ => _productos(),
      },
    );
  }

  List<Widget> _productos() {
    return [
      if (_proveedor != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'De $_proveedor',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Estilo.azul),
          ),
        ),
      if (_lineas.isEmpty)
        const Text(
          'Elegí qué llegó.',
          style: TextStyle(fontSize: 20, height: 1.25),
        ),
      for (final l in _lineas) _renglon(l),
      FilledButton(
        key: const Key('agregar_producto'),
        style: botonGrande(Colors.white, Estilo.azul),
        onPressed: _agregar,
        child: const Text('Agregar otro', textAlign: TextAlign.center),
      ),
    ];
  }

  Future<void> _escribir(_Linea l) async {
    final r = await escribirCantidad(context, inicial: l.cantidad);
    if (r == null || r.numero == null || !mounted) return;
    setState(() => l.cantidad = r.numero);
  }

  Widget _renglon(_Linea l) {
    final n = l.cantidad;
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FotoProducto(
                  fotoRuta: l.fotoRuta,
                  codigoOrigen: l.codigo,
                  estante: l.estante,
                  lado: 56,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.nombre,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2),
                  ),
                ),
              ],
            ),
            if (n == null) ...[
              const SizedBox(height: 8),
              const Text(
                '¿Cuántos llegaron?',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                signoCantidad('−', Key('menos_${l.id}'), () => _restar(l)),
                Expanded(child: numeroCantidad(l.id, n, () => _escribir(l))),
                signoCantidad('+', Key('mas_${l.id}'), () => _sumar(l)),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: Key('sacar_${l.id}'),
              style: botonGrande(Estilo.fondo, Estilo.deuda, letra: 20),
              onPressed: () => _sacar(l),
              child: const Text('Sacar', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _pago() {
    return [
      const Text(
        '¿Cuánto pagaste?',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      const Text(
        'Si pagaste de la caja, ese monto sale. Si todavía no pagaste, no sale nada.',
        style: TextStyle(fontSize: 18, height: 1.25),
      ),
      const SizedBox(height: 12),
      FilledButton(
        key: const Key('pague_caja'),
        style: botonGrande(Estilo.cobrar, Colors.white),
        onPressed: () => setState(() {
          if (!_muestraTeclado) _pagado = null;
          _muestraTeclado = true;
          _eligioNoPagar = false;
          _error = null;
        }),
        child: const Text('Pagué de la caja', textAlign: TextAlign.center),
      ),
      const SizedBox(height: 8),
      FilledButton(
        key: const Key('no_pague'),
        style: botonGrande(Colors.white, Estilo.azul),
        onPressed: _noPague,
        child: const Text('Todavía no pagué', textAlign: TextAlign.center),
      ),
      if (_muestraTeclado) ...[
        const SizedBox(height: 12),
        TecladoMonto(alCambiar: (c) => _pagado = c),
      ],
    ];
  }

  List<Widget> _paginaResumen() {
    return [
      const Text(
        'Revisá antes de guardar',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      Text(
        _resumen(),
        key: const Key('resumen_llegada'),
        style: const TextStyle(fontSize: 20, height: 1.3, fontWeight: FontWeight.w800),
      ),
    ];
  }

  List<Widget> _paginaFaltante() {
    return [
      Text(
        _fraseFaltante(_faltantes),
        key: const Key('faltante'),
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.25),
      ),
    ];
  }

  List<Widget> _paginaContar() {
    return [
      Text(
        _fraseSinContar(_sinContar),
        key: const Key('sin_contar'),
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.25),
      ),
      const SizedBox(height: 8),
      const Text(
        'No anoto un cero. Si no los contás ahora, sigue sin saberse.',
        style: TextStyle(fontSize: 18, height: 1.25),
      ),
      const SizedBox(height: 12),
      for (final l in _sinContar) ...[
        FilledButton(
          key: Key('contar_${l.id}'),
          style: botonGrande(Estilo.azul, Colors.white, letra: 20),
          onPressed: () => _contar(l),
          child: Text('Contar ${l.nombre}', textAlign: TextAlign.center),
        ),
        const SizedBox(height: 8),
      ],
    ];
  }

  List<Widget> _paginaListo() {
    return [
      Text(
        _aviso,
        key: const Key('aviso_llegada'),
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.25),
      ),
    ];
  }
}

/// La llegada entera, como una factura. Se puede anular con motivo.
class PantallaFacturaLlegada extends ConsumerStatefulWidget {
  const PantallaFacturaLlegada({super.key, required this.llegada});

  final LlegadaVista llegada;

  @override
  ConsumerState<PantallaFacturaLlegada> createState() => _PantallaFacturaLlegadaState();
}

class _PantallaFacturaLlegadaState extends ConsumerState<PantallaFacturaLlegada> {
  var _anulada = false;
  var _ocupado = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _anulada = widget.llegada.anulada;
  }

  Future<void> _anular() async {
    if (_ocupado || _anulada) return;
    final motivo = await pedirMotivoAnular(
      context,
      titulo: '¿Anular esta llegada?',
      aviso: 'Deja de sumar y, si pagaste, la plata vuelve a la caja.',
    );
    if (motivo == null || !mounted) return;
    _ocupado = true;
    setState(() => _error = null);
    try {
      await ref.read(libroProvider).anularLlegada(widget.llegada.id, motivo);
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
      _anulada = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.llegada;
    final pago = l.pagadoCentavos == null
        ? 'No salió de la caja'
        : 'Salió de la caja: ${textoDesdeCentavos(l.pagadoCentavos!)}';
    final estilo = TextStyle(
      fontSize: 20,
      height: 1.25,
      fontWeight: FontWeight.w800,
      decoration: _anulada ? TextDecoration.lineThrough : null,
      color: Estilo.textoOscuro,
    );
    final cuando = DateTime.fromMillisecondsSinceEpoch(l.fecha);
    final hora =
        '${dos(cuando.hour)}:${dos(cuando.minute)}';
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('La llegada'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                Text(
                  '${fechaCorta(l.fecha)} $hora',
                  style: estilo,
                ),
                const SizedBox(height: 4),
                Text(l.proveedor ?? 'Sin proveedor', style: estilo),
                const SizedBox(height: 12),
                for (final r in l.renglones)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FotoProducto(fotoRuta: r.fotoRuta, lado: 56),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${nombreVisible(r.nombre)}\n× ${r.cantidad}',
                            style: estilo,
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(pago, style: estilo),
                if (_anulada) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Anulada',
                    key: Key('anulada'),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.lineThrough,
                      color: Estilo.textoOscuro,
                    ),
                  ),
                ],
              ],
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
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Estilo.deuda,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (!_anulada)
                      FilledButton(
                        key: const Key('anular_llegada'),
                        style: botonGrande(Estilo.deuda, Colors.white),
                        onPressed: _ocupado ? null : _anular,
                        child: const Text('Anular', textAlign: TextAlign.center),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
