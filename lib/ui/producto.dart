import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/estadisticas.dart';
import '../datos/fotos.dart';
import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'cambiar_foto.dart';
import 'camara.dart';
import 'mercaderia.dart';
import 'monto.dart';
import 'piezas/anillo_stock.dart';
import 'piezas/cartelito_precio.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';

const _pasoCentavos = 50;

const _meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

class _Ficha {
  const _Ficha(
    this.producto,
    this.anillo,
    this.costo,
    this.referencias,
    this.marcaFoto,
    this.hayCatalogo,
  );
  final MarcaFoto? marcaFoto;
  final bool hayCatalogo;
  final ProductoVista producto;
  final AnilloStock anillo;
  final int? costo;
  final List<ReferenciaVista> referencias;

  /// NULL = sin contar (regla 4).
  int? get stock => anillo.stock;
}

/// Un producto: foto, nombre, estante, favorito, precio y guía.
/// El + y el − (de a 0,50) y el teclado solo cambian el número. Se escribe al guardar.
class PantallaProducto extends ConsumerStatefulWidget {
  const PantallaProducto({super.key, required this.id, this.elegirFoto});

  final String id;

  /// Si está, la usa la prueba en vez de la cámara. true = cámara.
  final Future<String?> Function(bool camara)? elegirFoto;

  @override
  ConsumerState<PantallaProducto> createState() => _PantallaProductoState();
}

class _PantallaProductoState extends ConsumerState<PantallaProducto> {
  final _nombre = TextEditingController();
  late Future<_Ficha?> _datos = _leer();
  var _nombreListo = false;
  var _precioListo = false;
  int? _precioVisto;

  /// El precio de la base, tal cual. NULL = todavía no tiene. Nunca se sube a 0,50 solo.
  int? _borrador;
  var _ticket = 0;
  String? _error;

  @override
  void didUpdateWidget(PantallaProducto anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.id != widget.id) {
      // Otro producto en el mismo lugar: se lee de nuevo desde cero.
      _nombreListo = false;
      _precioListo = false;
      _precioVisto = null;
      _error = null;
      _datos = _leer();
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<_Ficha?> _leer() async {
    final ticket = ++_ticket;
    final libro = ref.read(libroProvider);
    final todos = await libro.buscarProductos(
      '',
      estados: EstadoProducto.values.toSet(),
    );
    ProductoVista? p;
    for (final x in todos) {
      if (x.id == widget.id) p = x;
    }
    if (p == null) return null;
    final anillo = await ref.read(estadisticasProvider).anillo(p.id);
    final costo = await libro.precioActual(p.id, esVenta: false);
    final refs = await libro.referencias(p.id);
    final marca = (await ref.read(fotosProvider).marcas())[p.id];
    final catalogo = await ref.read(catalogoFotosProvider.future);
    final ficha = _Ficha(
      p,
      anillo,
      costo,
      refs,
      marca,
      catalogo.contains(p.codigoOrigen),
    );
    if (!mounted || ticket != _ticket) return ficha;
    if (!_nombreListo) {
      _nombre.text = p.nombre;
      _nombreListo = true;
    }
    if (!_precioListo || _precioVisto != p.precioVenta) {
      _precioListo = true;
      _precioVisto = p.precioVenta;
      _borrador = p.precioVenta;
    }
    return ficha;
  }

  void _releer() {
    refrescarTodo(ref);
    setState(() {
      _datos = _leer();
    });
  }

  void _mover(int delta) {
    final n = (_borrador ?? 0) + delta;
    if (n < _pasoCentavos) return;
    setState(() {
      _borrador = n;
      _error = null;
    });
  }

  Future<void> _escribirPrecio() async {
    final centavos = await Navigator.push<int>(
      context,
      MaterialPageRoute<int>(
        builder: (_) => const PantallaEscribirMonto(
          titulo: 'Precio',
          ayuda: 'Escribí el precio de venta',
          boton: 'Usar este precio',
          botonKey: Key('usar_precio'),
        ),
      ),
    );
    if (!mounted || centavos == null) return;
    if (centavos <= 0) {
      setState(() => _error = 'Poné un precio.');
      return;
    }
    setState(() {
      _borrador = centavos;
      _error = null;
    });
  }

  Future<void> _guardar(ProductoVista p) async {
    final n = _borrador;
    if (n == null || n <= 0) {
      setState(() => _error = 'Poné un precio.');
      return;
    }
    final libro = ref.read(libroProvider);
    final igual = p.precioVenta != null && n == p.precioVenta;
    try {
      if (igual) {
        await libro.confirmarPrecio(p.id);
      } else {
        await libro.nuevoPrecio(p.id, esVenta: true, centavos: n);
      }
    } on ReglaRota catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
      return;
    }
    if (mounted) _releer();
  }

  Future<void> _guardarNombre() async {
    final nombre = _nombre.text;
    if (nombre.trim().isEmpty) {
      setState(() => _error = 'El nombre no puede quedar vacío.');
      return;
    }
    final libro = ref.read(libroProvider);
    try {
      await libro.renombrar(widget.id, nombre);
    } on ReglaRota catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
      return;
    }
    if (!mounted) return;
    _nombre.text = nombre.trim();
    setState(() => _error = null);
    _releer();
  }

  Future<void> _foto(bool camara) async {
    final guardo = await cambiarFoto(
      context,
      ref,
      widget.id,
      camara: camara,
      elegir: widget.elegirFoto,
    );
    if (guardo && mounted) _releer();
  }

  Future<void> _decidirFoto(Future<void> Function(Fotos) accion) async {
    try {
      await accion(ref.read(fotosProvider));
    } on ReglaRota catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
      return;
    }
    olvidarFotosLeidas();
    if (mounted) _releer();
  }

  Future<void> _fotoMal(_Ficha ficha) async {
    final p = ficha.producto;
    final elegido = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Estilo.fondo,
      builder: (hoja) {
        Widget opcion(String valor, String texto, Color fondo, Color tinta) =>
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FilledButton(
                key: Key('foto_$valor'),
                style: _relleno(fondo, tinta),
                onPressed: () => Navigator.of(hoja).pop(valor),
                child: Text(texto, textAlign: TextAlign.center),
              ),
            );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                opcion('otra', 'Sacar otra foto', Estilo.azul, Colors.white),
                opcion(
                  'elegir',
                  'Elegir del celular',
                  Estilo.azul,
                  Colors.white,
                ),
                if (ficha.hayCatalogo && p.fotoRuta != null)
                  opcion(
                    'catalogo',
                    'Poner la foto que ya venía',
                    Colors.white,
                    Estilo.azul,
                  ),
                opcion('quitar', 'Quitar la foto', Colors.white, Estilo.deuda),
                opcion('nada', 'Dejarla así', Colors.white, Estilo.textoOscuro),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted) return;
    switch (elegido) {
      case 'otra':
        await _foto(true);
      case 'elegir':
        await _foto(false);
      case 'catalogo':
        await _decidirFoto((f) => f.usarCatalogo(p.id));
      case 'quitar':
        await _decidirFoto((f) => f.marcar(p.id, MarcaFoto.quitada));
    }
  }

  /// Con foto a la vista: «La foto está mal». Quitada por error: ponerla de nuevo.
  Widget? _botonFoto(_Ficha ficha) {
    final p = ficha.producto;
    final hayAlguna = ficha.hayCatalogo || p.fotoRuta != null;
    if (!hayAlguna) return null;
    if (ficha.marcaFoto != MarcaFoto.quitada) {
      return FilledButton(
        key: const Key('foto_mal'),
        style: _relleno(Colors.white, Estilo.deuda),
        onPressed: () => _fotoMal(ficha),
        child: const Text('La foto está mal', textAlign: TextAlign.center),
      );
    }
    return FilledButton(
      key: const Key('foto_volver_a_poner'),
      style: _relleno(Estilo.azul, Colors.white),
      onPressed: () => _decidirFoto(
        (f) => ficha.hayCatalogo
            ? f.usarCatalogo(p.id)
            : f.marcar(p.id, MarcaFoto.lista),
      ),
      child: Text(
        ficha.hayCatalogo
            ? 'Poner la foto que ya venía'
            : 'Volver a poner mi foto',
        textAlign: TextAlign.center,
      ),
    );
  }

  Future<void> _estante(String nombre) async {
    final libro = ref.read(libroProvider);
    try {
      await libro.ponerEstante(widget.id, nombre);
    } on ReglaRota catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
      return;
    }
    if (mounted) _releer();
  }

  Future<void> _estado(EstadoProducto nuevo) async {
    final id = widget.id;
    try {
      await ref.read(libroProvider).cambiarEstado(id, nuevo);
      refrescarTodo(ref);
      if (mounted) _releer();
    } on ReglaRota catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    }
  }

  Future<void> _favorito(ProductoVista p) async {
    final libro = ref.read(libroProvider);
    await libro.marcarFavorito(p.id, !p.favorito);
    if (mounted) _releer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const _Barra('Producto'),
          Expanded(
            child: FutureBuilder(
              future: _datos,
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
                if (!snap.hasData &&
                    snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final ficha = snap.data;
                if (ficha == null) {
                  return const Center(
                    child: Text(
                      'No está ese producto.',
                      style: TextStyle(fontSize: 22),
                    ),
                  );
                }
                return _cuerpo(ficha);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _cuerpo(_Ficha ficha) {
    final p = ficha.producto;
    final borrador = _borrador;
    final cambio = borrador != null && borrador != p.precioVenta;
    final guardar = borrador != null && cambio
        ? 'Guardar ${textoDesdeCentavos(borrador)}'
        : null;
    // Columna entera (no ListView perezosa): son pocos renglones y así todo existe para leerse.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: FotoProducto(
              fotoRuta: p.fotoRuta,
              codigoOrigen: p.codigoOrigen,
              estante: p.estante,
              lado: 140,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const Key('camara'),
                  style: _relleno(Estilo.azul, Colors.white),
                  onPressed: () => _foto(true),
                  child: const Text('Sacar foto', textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const Key('galeria'),
                  style: _relleno(Colors.white, Estilo.azul),
                  onPressed: () => _foto(false),
                  child: const Text(
                    'Elegir del celular',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          if (_botonFoto(ficha) case final boton?) ...[
            const SizedBox(height: 8),
            boton,
          ],
          const SizedBox(height: 12),
          if (nombreVisible(p.nombre) != p.nombre.trimRight()) ...[
            const Text(
              'Falta revisar el nombre',
              key: Key('falta_revisar_nombre'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Estilo.deuda,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 8),
          ],
          TextField(
            key: const Key('nombre'),
            controller: _nombre,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              floatingLabelStyle: TextStyle(fontSize: 18),
              filled: true,
              fillColor: Colors.white,
            ),
            onSubmitted: (_) => _guardarNombre(),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('guardar_nombre'),
            style: _relleno(Estilo.azul, Colors.white),
            onPressed: _guardarNombre,
            child: Text(
              nombreVisible(p.nombre) != p.nombre.trimRight()
                  ? 'Corregir el nombre'
                  : 'Guardar nombre',
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('favorito'),
            style: _relleno(Colors.white, Estilo.textoOscuro),
            onPressed: () => _favorito(p),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  p.favorito ? Icons.star : Icons.star_border,
                  color: Estilo.azul,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    p.favorito ? 'Está arriba' : 'Ponerlo arriba',
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: borrador != null && cambio
                ? Column(
                    children: [
                      Text(
                        textoDesdeCentavos(borrador),
                        key: const Key('precio_numero'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text('Sin guardar', style: TextStyle(fontSize: 18)),
                    ],
                  )
                : CartelitoPrecio(
                    centavos: p.precioVenta,
                    confirmado: p.precioConfirmado,
                    tamano: 32,
                  ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const Key('menos_050'),
                  style: _relleno(Colors.white, Estilo.azul),
                  onPressed: () => _mover(-_pasoCentavos),
                  child: const Text('− 0,50', textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const Key('mas_050'),
                  style: _relleno(Colors.white, Estilo.azul),
                  onPressed: () => _mover(_pasoCentavos),
                  child: const Text('+ 0,50', textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton(
            key: const Key('escribir_precio'),
            style: _relleno(Colors.white, Estilo.azul),
            onPressed: _escribirPrecio,
            child: const Text(
              'Escribir el precio',
              textAlign: TextAlign.center,
            ),
          ),
          if (guardar != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('guardar_precio'),
              style: _relleno(Estilo.azul, Colors.white),
              onPressed: () => _guardar(p),
              child: Text(guardar, textAlign: TextAlign.center),
            ),
          ] else if (p.precioVenta != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('guardar_precio'),
              style: _relleno(Estilo.azul, Colors.white),
              onPressed: () => _guardar(p),
              child: const Text(
                'Este precio está bien',
                textAlign: TextAlign.center,
              ),
            ),
          ],
          ..._guia(ficha.costo, ficha.referencias),
          const Divider(height: 32, thickness: 2),
          const Text(
            'Cuántos hay',
            style: TextStyle(fontSize: 18, color: Color(0xFF4A5068)),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              // El texto de al lado dice lo mismo: en voz alta se lee una sola vez.
              ExcludeSemantics(child: AnilloCantidad(ficha.anillo)),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  ficha.stock == null
                      ? 'Sin contar'
                      : ficha.stock! < 0
                      ? 'Contá de nuevo'
                      : '${ficha.stock}',
                  key: const Key('stock'),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: (ficha.stock ?? 0) < 0 ? Estilo.deuda : null,
                  ),
                ),
              ),
            ],
          ),
          if ((ficha.stock ?? 0) < 0)
            Text(
              'Vendiste más de lo que habías contado. Contá de nuevo.',
              key: const Key('stock_revisar'),
              style: const TextStyle(fontSize: 18, color: Estilo.deuda),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const Key('contar'),
                  style: _relleno(Estilo.azul, Colors.white),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            PantallaLlegada(productoId: p.id, soloConteo: true),
                      ),
                    );
                    if (mounted) _releer();
                  },
                  child: const Text('Contar', textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const Key('llegaron'),
                  style: _relleno(Estilo.azul, Colors.white),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PantallaLlegada(productoId: p.id),
                      ),
                    );
                    if (mounted) _releer();
                  },
                  child: const Text(
                    'Llegaron más',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Estante',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final nombre in Estilo.estantes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton(
                key: Key('estante_$nombre'),
                style: _relleno(
                  p.estante == nombre ? Estilo.azul : Colors.white,
                  p.estante == nombre ? Colors.white : Estilo.azul,
                ),
                onPressed: () => _estante(nombre),
                child: Text(
                  p.estante == nombre ? '$nombre, elegido' : nombre,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (p.estado == EstadoProducto.activo)
            FilledButton(
              key: const Key('ya_no_lo_vendo'),
              style: _relleno(Colors.white, Estilo.deuda),
              onPressed: () => _estado(EstadoProducto.inactivo),
              child: const Text('Ya no lo vendo', textAlign: TextAlign.center),
            ),
          if (p.estado == EstadoProducto.inactivo)
            FilledButton(
              key: const Key('volver_a_vender'),
              style: _relleno(Estilo.azul, Colors.white),
              onPressed: () => _estado(EstadoProducto.activo),
              child: const Text('Volver a vender', textAlign: TextAlign.center),
            ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(fontSize: 18, color: Estilo.deuda),
            ),
          ],
        ],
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

ButtonStyle _relleno(Color fondo, Color tinta) => FilledButton.styleFrom(
  minimumSize: const Size(0, Estilo.botonAlto),
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
  backgroundColor: fondo,
  foregroundColor: tinta,
);

List<Widget> _guia(int? costo, List<ReferenciaVista> refs) {
  final elegidas = _unaPorTipo(refs);
  if (costo == null && elegidas.isEmpty) return const [];
  return [
    const Divider(height: 32, thickness: 2),
    if (costo != null)
      _linea('Te costó', textoDesdeCentavos(costo), 'guia_te_costo'),
    for (final r in elegidas)
      _linea(_etiqueta(r.lugarTipo), _textoRef(r), 'guia_${r.lugarTipo}'),
  ];
}

/// La más nueva de cada tipo. [refs] ya viene de la más nueva a la más vieja.
List<ReferenciaVista> _unaPorTipo(List<ReferenciaVista> refs) {
  final porTipo = <String, ReferenciaVista>{};
  for (final r in refs) {
    porTipo.putIfAbsent(r.lugarTipo, () => r);
  }
  const orden = ['supermercado', 'mercado', 'barrio'];
  return [
    for (final t in orden)
      if (porTipo.containsKey(t)) porTipo[t]!,
    for (final e in porTipo.entries)
      if (!orden.contains(e.key)) e.value,
  ];
}

String _etiqueta(String tipo) => switch (tipo) {
  'supermercado' => 'En supermercado',
  'mercado' => 'En mercado',
  'barrio' => 'En barrio',
  _ => 'En $tipo',
};

String _textoRef(ReferenciaVista r) {
  final precio = textoDesdeCentavos(r.centavos);
  final fecha = r.fecha;
  if (fecha == null) return precio;
  final mes = _meses[DateTime.fromMillisecondsSinceEpoch(fecha).month - 1];
  return '$precio en $mes';
}

Widget _linea(String titulo, String valor, String clave) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        titulo,
        style: const TextStyle(fontSize: 18, color: Color(0xFF4A5068)),
      ),
      Text(
        valor,
        key: Key(clave),
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      ),
    ],
  ),
);
