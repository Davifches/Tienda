import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../datos/orden.dart';
import '../dinero/cajon.dart';
import '../dinero/dinero.dart';
import 'piezas/ayuda.dart';
import 'piezas/ordenar.dart';
import 'cobrar.dart';
import 'cuenta_venta.dart';
import 'estantes.dart';
import 'monto.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/avisos.dart';
import 'piezas/cartelito_precio.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'proveedores.dart';
import 'venta_guardada.dart';

/// Lo que se anotó, para devolverlo a la venta si ella dice «Me equivoqué».
class _Anotada {
  _Anotada(VentaEnCurso v)
    : cantidades = Map<String, int>.of(v.cantidades),
      sueltos = List<int>.of(v.montosSueltos),
      productos = [
        for (final id in v.cantidades.keys)
          if (v.vistos[id] != null) v.vistos[id]!,
      ];

  final Map<String, int> cantidades;
  final List<int> sueltos;
  final List<ProductoVista> productos;

  /// `false` si ya empezó otra venta: no se le mezclan los productos de esta.
  bool devolver(VentaNotifier nota) =>
      nota.restaurar(cantidades, sueltos, productos);
}

enum _Vista { siempre, estante }

/// Vender: abre en «Más vendidos». Tocar la tarjeta suma 1. La venta vive en [ventaProvider]. Total y Cobrar siempre a la vista.
class PantallaVender extends ConsumerStatefulWidget {
  const PantallaVender({super.key});

  @override
  ConsumerState<PantallaVender> createState() => _PantallaVenderState();
}

class _PantallaVenderState extends ConsumerState<PantallaVender> {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargar();
      // Los precios de lo que ya estaba en la venta se leen de nuevo.
      ref.read(ventaProvider.notifier).refrescarPrecios();
    });
  }

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  void _avisar(
    String titulo, {
    String? detalle,
    TipoAviso tipo = TipoAviso.atencion,
    String? boton,
    VoidCallback? alTocarBoton,
    Key? claveBoton,
    BuildContext? donde,
  }) {
    final ctx = donde ?? context;
    if (!ctx.mounted) return;
    avisar(
      ctx,
      titulo,
      detalle: detalle,
      tipo: tipo,
      boton: boton,
      alTocarBoton: alTocarBoton,
      claveBoton: claveBoton,
    );
  }

  Future<void> _cargar() async {
    final token = ++_token;
    final libro = ref.read(libroProvider);
    final texto = _buscar.text;
    try {
      List<ProductoVista> lista;
      var sinHabituales = false;
      if (texto.trim().isNotEmpty) {
        lista = await libro.buscarProductos(
          texto,
          estados: _estados, // siempre en todos los productos, esté donde esté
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
      final idOrden = ordenRecordado('vender');
      if (idOrden != null) {
        if (idOrden == Orden.masHay.name) {
          if (!mounted || token != _token) return;
          setState(() => _lista = null);
        }
        lista = await aplicarOrdenProductos(
          lista: lista,
          ordenId: idOrden,
          busqueda: texto,
          siBuscaSinElegir: false,
          estadisticas: ref.read(estadisticasProvider),
          libro: libro,
          ahora: ref.read(relojProvider)(),
        );
      }
      if (!mounted || token != _token) return;
      ref.read(ventaProvider.notifier).recordar(lista);
      setState(() {
        _lista = lista;
        _sinHabituales = sinHabituales;
        _error = null;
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
          ayuda: nombreVisible(p.nombre),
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
      if (mounted) {
        _avisar(
          'Precio guardado: ${textoDesdeCentavos(centavos)}',
          tipo: TipoAviso.bien,
        );
      }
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
    ref.read(ventaProvider.notifier).agregarSuelto(centavos);
  }

  VentaEnCurso get _venta => ref.read(ventaProvider);

  _Anotada? _ultima;
  int _cobradoCentavos = 0;
  String? _grupoQr;

  Future<void> _cobrar() async {
    if (_ocupado) return;
    if (_venta.vacia) {
      _avisar('No hay nada para cobrar.');
      return;
    }
    setState(() => _ocupado = true);
    try {
      await ref.read(ventaProvider.notifier).refrescarPrecios();
      if (!mounted) return;
      if (_venta.vacia) {
        _avisar('No hay nada para cobrar.');
        return;
      }
      final fin = await _factura(PasoFactura.cobrar);
      if (!mounted || fin == null) return;
      _despuesDeCobrar(fin);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  /// La factura ya está abierta (tocó la cuenta): «Está bien, cobrar» va al cobro, sin otra factura.
  Future<void> _verCuenta() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      final fin = await _factura(PasoFactura.cobrar);
      if (!mounted || fin == null) return;
      _despuesDeCobrar(fin);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<FinCobro?> _factura(PasoFactura paso) {
    return Navigator.push<FinCobro>(
      context,
      MaterialPageRoute<FinCobro>(
        builder: (_) => PantallaCuenta(paso: paso, alCobrar: _pantallaCobro),
      ),
    );
  }

  /// «¿Con cuánto te paga?», encima de la factura. Atrás vuelve a la factura.
  Future<FinCobro?> _pantallaCobro() async {
    await ref.read(ventaProvider.notifier).refrescarPrecios();
    if (!mounted || _venta.vacia) return null;
    final total = _venta.total();
    _cobradoCentavos = total;
    _grupoQr = null;
    // Si no se sabe qué billetes hay, se cobra igual.
    Cajon? cajon;
    try {
      cajon = await ref.read(libroProvider).cajonEstimado();
    } catch (_) {
      cajon = null;
    }
    if (!mounted || _venta.vacia) return null;
    return Navigator.push<FinCobro>(
      context,
      MaterialPageRoute<FinCobro>(
        builder: (_) => PantallaCobrar(
          totalCentavos: total,
          cajon: cajon,
          anotar: _anotarVenta,
          anotarQr: () async {
            _grupoQr = await _anotarVenta(medio: MedioPago.qr);
          },
          anotarPago: ref.read(libroProvider).registrarPagoVenta,
          anular: (grupo) => ref
              .read(libroProvider)
              .anularGrupo(grupo, 'Me equivoqué al cobrar')
              .then((_) {}),
        ),
      ),
    );
  }

  void _despuesDeCobrar(FinCobro fin) {
    refrescarTodo(ref);
    final anotada = _ultima;
    final total = _cobradoCentavos;
    if (fin.cierre == CierreCobro.anulada) {
      if (anotada != null) anotada.devolver(ref.read(ventaProvider.notifier));
      _avisar(
        'Se anuló la venta. Los productos volvieron.',
        tipo: TipoAviso.bien,
      );
      return;
    }
    if (fin.cierre == CierreCobro.justo || fin.cierre == CierreCobro.conVuelto) {
      final pago = fin.pagoCentavos;
      final cambio = pago == null ? 0 : vuelto(total, pago);
      _avisar(
        'Cobraste ${textoDesdeCentavos(total)}',
        detalle: cambio > 0 ? 'Vuelto: ${textoDesdeCentavos(cambio)}' : null,
        tipo: TipoAviso.bien,
      );
      return;
    }
    final grupo = _grupoQr;
    if (fin.cierre == CierreCobro.qr && grupo != null && anotada != null) {
      _avisarAnotado(
        'Cobraste ${textoDesdeCentavos(total)}',
        grupo,
        anotada,
        detalle: 'En QR',
        motivo: 'Me equivoqué al cobrar',
        tecla: 'me_equivoque_qr',
        sinDevolver: 'Se anuló la venta en QR.',
      );
    }
  }

  /// Con «Me equivoqué»: anula con motivo (nunca borra) y devuelve los productos.
  void _avisarAnotado(
    String mensaje,
    String grupo,
    _Anotada anotada, {
    String? detalle,
    required String motivo,
    required String tecla,
    required String sinDevolver,
  }) {
    // El aviso sigue a la vista aunque ella salga de Vender: el Navigator de la app no se va.
    final raiz = Navigator.of(context, rootNavigator: true).context;
    final libro = ref.read(libroProvider);
    final nota = ref.read(ventaProvider.notifier);
    var tocado = false;
    Future<void> meEquivoque() async {
      if (tocado) return;
      tocado = true;
      try {
        await libro.anularGrupo(grupo, motivo);
      } on ReglaRota catch (e) {
        if (!raiz.mounted) return;
        _avisar(e.mensaje, donde: raiz);
        return;
      }
      if (mounted) refrescarTodo(ref);
      if (!raiz.mounted) return;
      // Si ya empezó otra venta, no se le mezclan los productos de esta.
      if (!anotada.devolver(nota)) {
        _avisar(sinDevolver, donde: raiz);
        return;
      }
      _avisar(
        'Se anuló la venta. Los productos volvieron.',
        tipo: TipoAviso.bien,
        donde: raiz,
      );
    }

    _avisar(
      mensaje,
      detalle: detalle,
      tipo: TipoAviso.bien,
      boton: 'Me equivoqué',
      alTocarBoton: meEquivoque,
      claveBoton: Key(tecla),
      donde: raiz,
    );
  }

  /// Anota la venta y la saca de la pantalla y del archivo enseguida: si la app se cierra
  /// justo después, no puede reaparecer para anotarla dos veces.
  Future<String> _anotarVenta({
    MedioPago medio = MedioPago.billetes,
    TipoSalida tipo = TipoSalida.venta,
    String? cuentaId,
  }) async {
    final v = _venta;
    final foto = _Anotada(v);
    final grupo = await ref
        .read(libroProvider)
        .registrarVentaVarios(
          Map<String, int>.of(v.cantidades),
          tipo: tipo,
          cuentaId: cuentaId,
          montosSueltos: List<int>.of(v.montosSueltos),
          medio: medio,
          grupoId: v.grupo,
        );
    _ultima = foto;
    ref.read(ventaProvider.notifier).vaciar();
    return grupo;
  }

  Future<void> _fiado() async {
    if (_ocupado) return;
    if (_venta.vacia) {
      _avisar('No hay nada para anotar.');
      return;
    }
    setState(() => _ocupado = true);
    try {
      await ref.read(ventaProvider.notifier).refrescarPrecios();
      if (!mounted) return;
      if (_venta.vacia) {
        _avisar('No hay nada para anotar.');
        return;
      }
      final lista = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => const PantallaCuenta(paso: PasoFactura.fiar),
        ),
      );
      if (lista != true || !mounted || _venta.vacia) return;
      final cuenta = await _elegirCliente();
      if (cuenta == null || !mounted) return;
      await _anotar(
        TipoSalida.fiado,
        cuenta,
        'Fiado anotado',
        tecla: 'me_equivoque_fiado',
        sinDevolver: 'Se anuló el fiado.',
      );
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _casa() async {
    if (_venta.vacia) {
      _avisar('No hay nada para anotar.');
      return;
    }
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final seguro = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Anotar para la casa?', style: TextStyle(fontSize: 24)),
        content: Text(
          '${textoDesdeCentavos(_venta.total())}: no se cobra, se anota que lo usó la casa.',
          style: const TextStyle(fontSize: 20),
        ),
        actions: [
          TextButton(
            key: const Key('casa_no'),
            style: TextButton.styleFrom(minimumSize: const Size(80, 60)),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No', style: TextStyle(fontSize: 22)),
          ),
          FilledButton(
            key: const Key('casa_si'),
            style: FilledButton.styleFrom(minimumSize: const Size(80, 60)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sí, anotar', style: TextStyle(fontSize: 22)),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (seguro != true) {
      setState(() => _ocupado = false);
      return;
    }
    final cuenta = await ref.read(libroProvider).cuentaPropia();
    if (!mounted) return;
    await _anotar(
      TipoSalida.consumoPropio,
      cuenta,
      'Anotado para la casa',
      tecla: 'me_equivoque_casa',
      sinDevolver: 'Se anuló lo anotado para la casa.',
    );
  }

  Future<void> _anotar(
    TipoSalida tipo,
    String cuenta,
    String aviso, {
    required String tecla,
    required String sinDevolver,
  }) async {
    setState(() => _ocupado = true);
    try {
      final grupo = await _anotarVenta(tipo: tipo, cuentaId: cuenta);
      refrescarTodo(ref);
      final foto = _ultima;
      if (foto != null) {
        _avisarAnotado(
          aviso,
          grupo,
          foto,
          motivo: 'Me equivoqué al anotar',
          tecla: tecla,
          sinDevolver: sinDevolver,
        );
      }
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
      builder: (ctx) => _DialogoClientes(clientes: clientes, libro: libro),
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
    oirAvisoVenta(ref, context);
    final buscando = _buscando;
    final venta = ref.watch(ventaProvider);
    final mostrarEstantes =
        _sinHabituales &&
        _buscar.text.trim().isEmpty &&
        _vista == _Vista.siempre;
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          _hasta130(EncabezadoPantalla(
            titulo: 'Vender',
            ayuda: Ayuda.vender,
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
          )),
          _hasta130(Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _chip(
                  'Más vendidos',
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
                  'Pan o caramelos',
                  key: const Key('ir_monto'),
                  activo: false,
                  onTap: _abrirMonto,
                ),
                BotonOrdenar(
                  pantalla: 'vender',
                  opciones: opcionesProducto,
                  chico: true,
                  alElegir: (_) => _cargar(),
                ),
              ],
            ),
          )),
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
          Expanded(
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.5,
              child: _cuerpo(mostrarEstantes, venta),
            ),
          ),
        ],
      ),
      // En bottomNavigationBar para que los avisos queden encima y no tapen Cobrar.
      bottomNavigationBar: _hasta130(_BarraVenta(
        venta: venta,
        onVerCuenta: _verCuenta,
        onCobrar: _cobrar,
        onFiado: _fiado,
        onCasa: _casa,
        onQuitarSuelto: (i) =>
            ref.read(ventaProvider.notifier).quitarSuelto(i),
      )),
    );
  }

  /// Los botones fijos ya traen letra grande: crecen hasta 130 % y no más, para dejar lugar
  /// a los productos. Los nombres crecen hasta 150 % (la lista se desliza).
  Widget _hasta130(Widget hijo) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: hijo);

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
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              texto,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cuerpo(bool mostrarEstantes, VentaEnCurso venta) {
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
    if (_lista == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (ordenRecordado('vender') == Orden.masHay.name) ...[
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
      );
    }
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
    Widget ficha(int i) {
      final p = lista[i];
      return _Ficha(
        producto: p,
        cantidad: venta.cantidades[p.id] ?? 0,
        onSumar: () {
          HapticFeedback.selectionClick();
          ref.read(ventaProvider.notifier).sumar(p);
        },
        onRestar: () => ref.read(ventaProvider.notifier).restar(p.id),
        onPrecio: () => _ponerPrecio(p),
      );
    }

    // Dos columnas que crecen con el nombre y la letra: nada queda en una caja fija.
    return ListView.builder(
      key: const Key('lista_productos'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: (lista.length + 1) ~/ 2,
      itemBuilder: (_, fila) {
        final i = fila * 2;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: ficha(i)),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < lista.length
                    ? ficha(i + 1)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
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
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: cantidad > 0 ? Estilo.azul : Colors.white,
          width: 3,
        ),
      ),
      // Toda la tarjeta suma 1 (foto, nombre, precio y el espacio vacío).
      child: InkWell(
        key: Key('producto_${producto.id}'),
        onTap: sinPrecio ? onPrecio : onSumar,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, caja) {
                  final lado = caja.maxWidth.clamp(60.0, 140.0);
                  return Column(
                    children: [
                      Stack(
                        alignment: Alignment.topRight,
                        children: [
                          Center(
                            child: FotoProducto(
                              fotoRuta: producto.fotoRuta,
                              codigoOrigen: producto.codigoOrigen,
                              estante: producto.estante,
                              lado: lado,
                            ),
                          ),
                          if (cantidad > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Estilo.azul,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$cantidad',
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nombreVisible(producto.nombre),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ],
                  );
                },
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: CartelitoPrecio(
                  centavos: producto.precioVenta,
                  confirmado: producto.precioConfirmado,
                  tamano: 18,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (cantidad > 0)
                    IconButton(
                      tooltip: 'Quitar ${nombreVisible(producto.nombre)}',
                      onPressed: onRestar,
                      style: IconButton.styleFrom(
                        backgroundColor: Estilo.azul,
                        minimumSize: const Size(60, 60),
                      ),
                      icon: const Text(
                        '−',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  if (cantidad > 0) const SizedBox(width: 6),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Estilo.azul,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 60),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        textStyle: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: sinPrecio ? onPrecio : onSumar,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: const Text('Agregar'),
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

class _BarraVenta extends StatelessWidget {
  const _BarraVenta({
    required this.venta,
    required this.onVerCuenta,
    required this.onCobrar,
    required this.onFiado,
    required this.onCasa,
    required this.onQuitarSuelto,
  });

  final VentaEnCurso venta;
  final VoidCallback onVerCuenta;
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
                  constraints: BoxConstraints(
                    maxHeight: altoConLetra(context, 120),
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: sueltos.length,
                    itemBuilder: (_, i) => Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pan o caramelos ${textoDesdeCentavos(sueltos[i])}',
                            style: const TextStyle(fontSize: 18),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Quitar pan o caramelos',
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
              InkWell(
                key: const Key('ver_cuenta'),
                onTap: onVerCuenta,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 60),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          n == 1 ? '1 producto · Ver la cuenta' : '$n productos · Ver la cuenta',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Estilo.azul,
                            fontWeight: FontWeight.w700,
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
                      const Icon(Icons.chevron_right, color: Estilo.azul, size: 32),
                    ],
                  ),
                ),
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

/// Elige a quién se le fía. Si el nombre se parece a uno que ya está, pregunta.
class _DialogoClientes extends StatefulWidget {
  const _DialogoClientes({required this.clientes, required this.libro});

  final List<CuentaVista> clientes;
  final Libro libro;

  @override
  State<_DialogoClientes> createState() => _DialogoClientesState();
}

class _DialogoClientesState extends State<_DialogoClientes> {
  final _buscar = TextEditingController();

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  Future<void> _nuevo() async {
    final escrito = await pedirTexto(context, 'Nombre', 'Cliente nuevo');
    if (escrito == null || !mounted) return;
    final nombre = escrito.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (nombre.isEmpty) return;
    final parecidos = await widget.libro.clientesParecidos(nombre);
    if (!mounted) return;
    if (parecidos.isNotEmpty) {
      final c = parecidos.first;
      final misma = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            'Ya está ${c.nombre}',
            style: const TextStyle(fontSize: 24),
          ),
          content: const Text(
            '¿Es la misma persona?',
            style: TextStyle(fontSize: 22),
          ),
          actions: [
            TextButton(
              key: const Key('es_otra'),
              style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'No, es otra persona',
                style: TextStyle(fontSize: 20),
              ),
            ),
            FilledButton(
              key: const Key('es_la_misma'),
              style: FilledButton.styleFrom(minimumSize: const Size(60, 60)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Sí, es la misma',
                style: TextStyle(fontSize: 20),
              ),
            ),
          ],
        ),
      );
      if (!mounted || misma == null) return;
      if (misma) {
        Navigator.pop(context, c.id);
        return;
      }
    }
    final id = await widget.libro.crearCuenta(nombre);
    if (mounted) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final q = normalizar(_buscar.text);
    final lista = [
      for (final c in widget.clientes)
        if (q.isEmpty || normalizar(c.nombre).contains(q)) c,
    ];
    final alto = MediaQuery.sizeOf(context).height * 0.75;
    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420, maxHeight: alto),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '¿A quién le fiás?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              if (widget.clientes.length > 8) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const Key('buscar_cliente'),
                  controller: _buscar,
                  style: const TextStyle(fontSize: 22),
                  decoration: const InputDecoration(
                    labelText: 'Buscar',
                    prefixIcon: Icon(Icons.search, size: 32),
                    floatingLabelStyle: TextStyle(fontSize: 18),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final c in lista)
                      ListTile(
                        key: Key('elegir_${c.id}'),
                        minVerticalPadding: 12,
                        title: Text(
                          c.nombre,
                          style: const TextStyle(fontSize: 22),
                        ),
                        onTap: () => Navigator.pop(context, c.id),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('cliente_nuevo'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(Estilo.botonAlto),
                  textStyle: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onPressed: _nuevo,
                child: const Text(
                  '+ Cliente nuevo',
                  textAlign: TextAlign.center,
                ),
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
