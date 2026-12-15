import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'cobrar.dart';
import 'estantes.dart';
import 'monto.dart';
import 'piezas/cartelito_precio.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'proveedores.dart';

/// Lo que se está vendiendo. Cambiar de estante no lo vacía.
class VentaEnCurso {
  final Map<String, int> cantidades = {};
  final List<int> montosSueltos = [];
  final Map<String, ProductoVista> vistos = {};

  bool get vacia => cantidades.isEmpty && montosSueltos.isEmpty;

  int get piezas =>
      cantidades.values.fold<int>(0, (s, n) => s + n) + montosSueltos.length;

  int total() {
    var t = 0;
    for (final e in cantidades.entries) {
      final precio = vistos[e.key]?.precioVenta;
      if (precio == null || e.value <= 0) continue;
      t += montoLinea(precio, e.value);
    }
    for (final m in montosSueltos) {
      t += m;
    }
    return t;
  }

  void recordar(Iterable<ProductoVista> lista) {
    for (final p in lista) {
      vistos[p.id] = p;
    }
  }

  void sumar(ProductoVista p) {
    if (p.precioVenta == null) return;
    vistos[p.id] = p;
    cantidades.update(p.id, (n) => n + 1, ifAbsent: () => 1);
  }

  void restar(String id) {
    final n = (cantidades[id] ?? 0) - 1;
    if (n <= 0) {
      cantidades.remove(id);
    } else {
      cantidades[id] = n;
    }
  }

  void limpiar() {
    cantidades.clear();
    montosSueltos.clear();
  }
}

enum _Vista { siempre, estante }

/// Vender: abre en «De siempre». Tocar la foto suma 1. Total y Cobrar siempre a la vista.
class PantallaVender extends ConsumerStatefulWidget {
  const PantallaVender({super.key});

  @override
  ConsumerState<PantallaVender> createState() => _PantallaVenderState();
}

class _PantallaVenderState extends ConsumerState<PantallaVender> {
  final _venta = VentaEnCurso();
  final _buscar = TextEditingController();
  _Vista _vista = _Vista.siempre;
  String? _estante;
  bool _buscando = false;
  bool _ocupado = false;
  int _token = 0;
  List<ProductoVista>? _lista;
  bool _sinHabituales = false;
  String? _error;

  static const _estados = {
    EstadoProducto.activo,
    EstadoProducto.pendienteVerificar,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
      );
  }

  Future<void> _cargar() async {
    final token = ++_token;
    final libro = ref.read(libroProvider);
    final texto = _buscar.text;
    try {
      final List<ProductoVista> lista;
      var sinHabituales = false;
      if (texto.trim().isNotEmpty) {
        lista = await libro.buscarProductos(
          texto,
          estante: _vista == _Vista.estante ? _estante : null,
          estados: _estados,
        );
      } else if (_vista == _Vista.estante && _estante != null) {
        lista = await libro.buscarProductos(
          '',
          estante: _estante,
          estados: _estados,
        );
      } else {
        final todos = await libro.buscarProductos('', estados: _estados);
        final fav = todos.where((p) => p.favorito).toList();
        final top = await libro.masVendidos();
        final ids = {for (final p in fav) p.id};
        lista = [
          ...fav,
          for (final p in top)
            if (!ids.contains(p.id)) p,
        ];
        sinHabituales = lista.isEmpty;
      }
      if (!mounted || token != _token) return;
      setState(() {
        _lista = lista;
        _sinHabituales = sinHabituales;
        _error = null;
        _venta.recordar(lista);
      });
    } catch (e) {
      if (!mounted || token != _token) return;
      setState(() => _error = '$e');
    }
  }

  Future<void> _ponerPrecio(ProductoVista p) async {
    final centavos = await Navigator.push<int>(
      context,
      MaterialPageRoute<int>(
        builder: (_) => PantallaEscribirMonto(
          titulo: 'Poner precio',
          ayuda: p.nombre,
          boton: 'Guardar precio',
          botonKey: const Key('guardar_precio'),
        ),
      ),
    );
    if (centavos == null || !mounted) return;
    if (centavos <= 0) {
      _avisar('El precio tiene que ser mayor que cero.');
      return;
    }
    try {
      await ref
          .read(libroProvider)
          .nuevoPrecio(p.id, esVenta: true, centavos: centavos);
      refrescarTodo(ref);
      await _cargar();
      if (mounted) _avisar('Precio guardado: ${textoDesdeCentavos(centavos)}');
    } on ReglaRota catch (e) {
      if (mounted) _avisar(e.mensaje);
    }
  }

  Future<void> _abrirEstantes() async {
    final elegido = await Navigator.push<String>(
      context,
      MaterialPageRoute<String>(builder: (_) => const PantallaEstantes()),
    );
    if (elegido == null || !mounted) return;
    setState(() {
      _vista = _Vista.estante;
      _estante = elegido;
    });
    await _cargar();
  }

  Future<void> _abrirMonto() async {
    final centavos = await Navigator.push<int>(
      context,
      MaterialPageRoute<int>(builder: (_) => const PantallaMonto()),
    );
    if (centavos == null || !mounted) return;
    setState(() => _venta.montosSueltos.add(centavos));
  }

  Future<void> _cobrar() async {
    if (_venta.vacia) {
      _avisar('No hay nada para cobrar.');
      return;
    }
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final total = _venta.total();
    String? grupoQr;
    final cierre = await Navigator.push<CierreCobro>(
      context,
      MaterialPageRoute<CierreCobro>(
        builder: (_) => PantallaCobrar(
          totalCentavos: total,
          anotar: _anotarVenta,
          anotarQr: () async =>
              grupoQr = await _anotarVenta(medio: MedioPago.qr),
          anular: (grupo) => ref
              .read(libroProvider)
              .anularGrupo(grupo, 'Me equivoqué al cobrar')
              .then((_) {}),
        ),
      ),
    );
    if (mounted) setState(() => _ocupado = false);
    if (!mounted || cierre == null) return;
    refrescarTodo(ref);
    if (cierre == CierreCobro.anulada) {
      setState(() {});
      _avisar('Se anuló la venta. Los productos volvieron.');
      return;
    }
    final cantidades = Map<String, int>.of(_venta.cantidades);
    final sueltos = List<int>.of(_venta.montosSueltos);
    setState(_venta.limpiar);
    if (cierre == CierreCobro.justo) _avisar('Venta anotada');
    final grupo = grupoQr;
    if (cierre == CierreCobro.qr && grupo != null) {
      _avisarQr(total, grupo, cantidades, sueltos);
    }
  }

  /// «Anotado: Bs 13,00 en QR», con «Me equivoqué» ahí mismo. Después se anula desde el historial.
  void _avisarQr(
    int total,
    String grupo,
    Map<String, int> cantidades,
    List<int> sueltos,
  ) {
    // El aviso sigue a la vista aunque ella salga de Vender: no puede depender de esta pantalla.
    final avisos = ScaffoldMessenger.of(context);
    final libro = ref.read(libroProvider);
    void decir(String texto) => avisos
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
      );

    var tocado = false;
    Future<void> meEquivoque() async {
      if (tocado) return;
      tocado = true;
      try {
        await libro.anularGrupo(grupo, 'Me equivoqué al cobrar');
      } on ReglaRota catch (e) {
        decir(e.mensaje);
        return;
      }
      if (!mounted) {
        decir('Se anuló la venta en QR.');
        return;
      }
      refrescarTodo(ref);
      // Si ya empezó otra venta, no se le mezclan los productos de esta.
      if (!_venta.vacia) {
        decir('Se anuló la venta en QR.');
        return;
      }
      setState(() {
        _venta.cantidades.addAll(cantidades);
        _venta.montosSueltos.addAll(sueltos);
      });
      decir('Se anuló la venta. Los productos volvieron.');
    }

    avisos
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 10),
          persist: false,
          // Botón propio: el de SnackBarAction es bajo y con letra grande se corta.
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Anotado: ${textoDesdeCentavos(total)} en QR',
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 10),
              FilledButton(
                key: const Key('me_equivoque_qr'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Estilo.deuda,
                  minimumSize: const Size.fromHeight(Estilo.botonAlto),
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onPressed: meEquivoque,
                child: const Text('Me equivoqué'),
              ),
            ],
          ),
        ),
      );
  }

  Future<String> _anotarVenta({MedioPago medio = MedioPago.billetes}) {
    return ref
        .read(libroProvider)
        .registrarVentaVarios(
          Map<String, int>.of(_venta.cantidades),
          montosSueltos: List<int>.of(_venta.montosSueltos),
          medio: medio,
        );
  }

  Future<void> _fiado() async {
    if (_venta.vacia) {
      _avisar('No hay nada para anotar.');
      return;
    }
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final cuenta = await _elegirCliente();
    if (cuenta == null || !mounted) {
      if (mounted) setState(() => _ocupado = false);
      return;
    }
    await _anotar(TipoSalida.fiado, cuenta, 'Fiado anotado');
  }

  Future<void> _casa() async {
    if (_venta.vacia) {
      _avisar('No hay nada para anotar.');
      return;
    }
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final cuenta = await ref.read(libroProvider).cuentaPropia();
    if (!mounted) return;
    await _anotar(TipoSalida.consumoPropio, cuenta, 'Anotado para la casa');
  }

  Future<void> _anotar(TipoSalida tipo, String cuenta, String aviso) async {
    setState(() => _ocupado = true);
    try {
      await ref
          .read(libroProvider)
          .registrarVentaVarios(
            Map<String, int>.of(_venta.cantidades),
            tipo: tipo,
            cuentaId: cuenta,
            montosSueltos: List<int>.of(_venta.montosSueltos),
          );
      refrescarTodo(ref);
      setState(_venta.limpiar);
      _avisar(aviso);
      await _cargar();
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
        title: const Text('¿A quién le fiás?', style: TextStyle(fontSize: 24)),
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
              final nombre = await pedirTexto(ctx, 'Nombre', 'Cliente nuevo');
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

  void _deSiempre() {
    setState(() {
      _vista = _Vista.siempre;
      _estante = null;
    });
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final buscando = _buscando;
    final mostrarEstantes =
        _sinHabituales &&
        _buscar.text.trim().isEmpty &&
        _vista == _Vista.siempre;
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          EncabezadoPantalla(
            titulo: 'Vender',
            accion: TextButton.icon(
              key: const Key('buscar'),
              style: TextButton.styleFrom(
                foregroundColor: Estilo.azul,
                minimumSize: const Size(64, 60),
              ),
              onPressed: () {
                setState(() => _buscando = !_buscando);
                if (!_buscando) {
                  _buscar.clear();
                  _cargar();
                }
              },
              icon: const Icon(Icons.search),
              label: const Text(
                'Buscar',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _chip(
                  'De siempre',
                  key: const Key('de_siempre'),
                  activo: _vista == _Vista.siempre,
                  onTap: _deSiempre,
                ),
                _chip(
                  'Estantes',
                  key: const Key('ir_estantes'),
                  activo: _vista == _Vista.estante,
                  onTap: _abrirEstantes,
                ),
                _chip(
                  'Monto suelto',
                  key: const Key('ir_monto'),
                  activo: false,
                  onTap: _abrirMonto,
                ),
              ],
            ),
          ),
          if (_estante != null && _vista == _Vista.estante)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Text(
                _estante!,
                key: const Key('nombre_estante'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Estilo.azul,
                ),
              ),
            ),
          if (buscando)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: TextField(
                key: const Key('campo_buscar'),
                controller: _buscar,
                autofocus: true,
                style: const TextStyle(fontSize: 22),
                decoration: const InputDecoration(
                  hintText: 'Nombre del producto',
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (_) => _cargar(),
              ),
            ),
          Expanded(child: _cuerpo(mostrarEstantes)),
        ],
      ),
      // En bottomNavigationBar para que los avisos queden encima y no tapen Cobrar.
      bottomNavigationBar: _BarraVenta(
        venta: _venta,
        onCobrar: _cobrar,
        onFiado: _fiado,
        onCasa: _casa,
        onQuitarSuelto: (i) => setState(() => _venta.montosSueltos.removeAt(i)),
      ),
    );
  }

  Widget _chip(
    String texto, {
    required Key key,
    required bool activo,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          key: key,
          style: FilledButton.styleFrom(
            backgroundColor: activo ? Estilo.azul : Colors.white,
            foregroundColor: activo ? Colors.white : Estilo.azul,
            minimumSize: const Size(0, Estilo.botonAlto),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onTap,
          child: Text(texto, textAlign: TextAlign.center, maxLines: 2),
        ),
      ),
    );
  }

  Widget _cuerpo(bool mostrarEstantes) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No pude leer los productos.',
            style: const TextStyle(fontSize: 22),
          ),
        ),
      );
    }
    if (_lista == null) return const Center(child: CircularProgressIndicator());
    if (mostrarEstantes) {
      return GrillaEstantes(
        alElegir: (nombre) {
          setState(() {
            _vista = _Vista.estante;
            _estante = nombre;
          });
          _cargar();
        },
      );
    }
    if (_lista!.isEmpty) {
      final vacio = _buscar.text.trim().isEmpty
          ? 'No hay productos en este estante.'
          : 'No encontré ese producto.';
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            vacio,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22),
          ),
        ),
      );
    }
    final lista = _lista!;
    return GridView.builder(
      key: const Key('lista_productos'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 330,
      ),
      itemCount: lista.length,
      itemBuilder: (_, i) {
        final p = lista[i];
        final n = _venta.cantidades[p.id] ?? 0;
        return _Ficha(
          producto: p,
          cantidad: n,
          onSumar: () => setState(() => _venta.sumar(p)),
          onRestar: () => setState(() => _venta.restar(p.id)),
          onPrecio: () => _ponerPrecio(p),
        );
      },
    );
  }
}

class _Ficha extends StatelessWidget {
  const _Ficha({
    required this.producto,
    required this.cantidad,
    required this.onSumar,
    required this.onRestar,
    required this.onPrecio,
  });

  final ProductoVista producto;
  final int cantidad;
  final VoidCallback onSumar;
  final VoidCallback onRestar;
  final VoidCallback onPrecio;

  @override
  Widget build(BuildContext context) {
    final sinPrecio = producto.precioVenta == null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cantidad > 0 ? Estilo.azul : Colors.white,
          width: 3,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              key: Key('producto_${producto.id}'),
              onTap: sinPrecio ? onPrecio : onSumar,
              child: Column(
                children: [
                  FotoProducto(
                    fotoRuta: producto.fotoRuta,
                    codigoOrigen: producto.codigoOrigen,
                    estante: producto.estante,
                    lado: 76,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    producto.nombre,
                    maxLines: 4,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: sinPrecio
                  ? InkWell(
                      onTap: onPrecio,
                      child: CartelitoPrecio(
                        centavos: producto.precioVenta,
                        confirmado: producto.precioConfirmado,
                        tamano: 18,
                      ),
                    )
                  : CartelitoPrecio(
                      centavos: producto.precioVenta,
                      confirmado: producto.precioConfirmado,
                      tamano: 18,
                    ),
            ),
            const Spacer(),
            if (cantidad > 0)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Estilo.azul,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Quitar ${producto.nombre}',
                      onPressed: onRestar,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(60, 60),
                      ),
                      color: Colors.white,
                      icon: const Text(
                        '−',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '$cantidad',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Agregar ${producto.nombre}',
                      onPressed: onSumar,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(60, 60),
                      ),
                      color: Colors.white,
                      icon: const Text(
                        '+',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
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

class _BarraVenta extends StatelessWidget {
  const _BarraVenta({
    required this.venta,
    required this.onCobrar,
    required this.onFiado,
    required this.onCasa,
    required this.onQuitarSuelto,
  });

  final VentaEnCurso venta;
  final VoidCallback onCobrar;
  final VoidCallback onFiado;
  final VoidCallback onCasa;
  final ValueChanged<int> onQuitarSuelto;

  @override
  Widget build(BuildContext context) {
    final n = venta.piezas;
    final sueltos = venta.montosSueltos;
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (sueltos.isNotEmpty)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 120),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: sueltos.length,
                    itemBuilder: (_, i) => Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Suelto ${textoDesdeCentavos(sueltos[i])}',
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Quitar monto suelto',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(60, 60),
                          ),
                          onPressed: () => onQuitarSuelto(i),
                          icon: const Text(
                            '−',
                            style: TextStyle(fontSize: 28, color: Estilo.azul),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      n == 1 ? '1 producto' : '$n productos',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Estilo.textoOscuro,
                      ),
                    ),
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        textoDesdeCentavos(venta.total()),
                        key: const Key('total'),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('cobrar'),
                style: FilledButton.styleFrom(
                  backgroundColor: Estilo.cobrar,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(76),
                  textStyle: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onCobrar,
                child: const Text('Cobrar'),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('fiado'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Estilo.deuda,
                        minimumSize: const Size(0, Estilo.botonAlto),
                        side: const BorderSide(color: Estilo.deuda, width: 2),
                        textStyle: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: onFiado,
                      child: const Text('Fiado', textAlign: TextAlign.center),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('para_la_casa'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Estilo.azul,
                        minimumSize: const Size(0, Estilo.botonAlto),
                        side: const BorderSide(color: Estilo.azul, width: 2),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 8,
                        ),
                      ),
                      onPressed: onCasa,
                      child: const Text(
                        'Para la casa',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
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

/// Diálogo simple para escribir un texto (nombre, motivo). Lo usan Fiado, Productos y Caja.
Future<String?> pedirTexto(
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
        decoration: InputDecoration(
          labelText: etiqueta,
          floatingLabelStyle: const TextStyle(fontSize: 18),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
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
