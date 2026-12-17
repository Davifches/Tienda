import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/fotos.dart';
import '../datos/libro.dart';
import 'cambiar_foto.dart';
import 'camara.dart';
import 'mercaderia.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';

/// «Repasar fotos»: uno por vez, como «Repasar precios».
class PantallaRepasoFotos extends ConsumerStatefulWidget {
  const PantallaRepasoFotos({super.key});

  @override
  ConsumerState<PantallaRepasoFotos> createState() => _PantallaRepasoFotosState();
}

class _PantallaRepasoFotosState extends ConsumerState<PantallaRepasoFotos> {
  List<ProductoVista> _cola = [];
  RepasoFotos? _datos;
  Set<String> _catalogo = const {};
  var _primera = true;
  var _ocupado = false;
  String? _error;

  /// Por dónde pasó, con lo que estaba decidido antes: para «Volver a la anterior».
  final _atras = <({String id, MarcaFoto? marca})>[];

  /// El producto al que volvió (se muestra aunque ya esté listo).
  String? _vuelto;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final catalogo = await ref.read(catalogoFotosProvider.future);
      final datos = await ref.read(fotosProvider).repaso();
      if (!mounted) return;
      refrescarTodo(ref);
      setState(() {
        _catalogo = catalogo;
        _datos = datos;
        _ocupado = false;
        _error = null;
        if (_primera) {
          _cola = [...datos.pendientes];
          _primera = false;
        } else {
          // Se respeta el orden en que ella venía.
          final faltan = {for (final p in datos.pendientes) p.id: p};
          final orden = [for (final p in _cola) ?faltan.remove(p.id)];
          _cola = [...orden, ...faltan.values];
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _error = 'No pude leer los productos.';
        });
      }
    }
  }

  /// Hace algo con [p]; si cambió algo, lo anota para poder volver y sigue.
  Future<void> _hacer(ProductoVista p, Future<bool> Function() accion) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final antes = _datos?.marcas[p.id];
    var cambio = false;
    try {
      cambio = await accion();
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
    if (cambio) {
      _atras.add((id: p.id, marca: antes));
      _vuelto = null;
    }
    await _cargar();
  }

  Future<bool> _marcar(ProductoVista p, MarcaFoto marca) async {
    await ref.read(fotosProvider).marcar(p.id, marca);
    return true;
  }

  Future<bool> _despues(ProductoVista p) async {
    await ref.read(fotosProvider).dejarParaDespues(p.id);
    final i = _cola.indexWhere((x) => x.id == p.id);
    if (i >= 0) _cola.add(_cola.removeAt(i));
    return true;
  }

  Future<void> _volver() async {
    if (_ocupado || _atras.isEmpty) return;
    setState(() => _ocupado = true);
    final paso = _atras.removeLast();
    await ref.read(fotosProvider).marcar(paso.id, paso.marca);
    _vuelto = paso.id;
    if (mounted) await _cargar();
  }

  Widget _boton(
    String clave,
    String texto,
    Color fondo,
    Color tinta,
    VoidCallback accion,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: FilledButton(
      key: Key(clave),
      style: botonGrande(fondo, tinta),
      onPressed: _ocupado ? null : accion,
      child: Text(texto, textAlign: TextAlign.center),
    ),
  );

  Widget _producto(ProductoVista p) {
    final quitada = _datos?.marcas[p.id] == MarcaFoto.quitada;
    final conFoto =
        !quitada && (p.fotoRuta != null || _catalogo.contains(p.codigoOrigen));
    final lado = math.min(MediaQuery.sizeOf(context).width - 64, 260.0);
    Future<void> foto(bool camara) =>
        _hacer(p, () => cambiarFoto(context, ref, p.id, camara: camara));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: FotoProducto(
            key: ValueKey(p.id),
            fotoRuta: p.fotoRuta,
            codigoOrigen: p.codigoOrigen,
            estante: p.estante,
            lado: lado,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          nombreVisible(p.nombre),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          conFoto ? '¿Es este?' : 'Todavía no tiene foto.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, color: Color(0xFF4A5068)),
        ),
        const SizedBox(height: 14),
        if (conFoto) ...[
          _boton(
            'foto_si',
            'Sí',
            Estilo.cobrar,
            Colors.white,
            () => _hacer(p, () => _marcar(p, MarcaFoto.lista)),
          ),
          _boton(
            'foto_otra',
            'No, sacar otra',
            Estilo.azul,
            Colors.white,
            () => foto(true),
          ),
          _boton(
            'foto_quitar',
            'Quitar la foto',
            Colors.white,
            Estilo.deuda,
            () => _hacer(p, () => _marcar(p, MarcaFoto.quitada)),
          ),
        ] else ...[
          _boton(
            'foto_sacar',
            'Sacar foto',
            Estilo.cobrar,
            Colors.white,
            () => foto(true),
          ),
          _boton(
            'foto_elegir',
            'Elegir del celular',
            Estilo.azul,
            Colors.white,
            () => foto(false),
          ),
        ],
        _boton(
          'foto_despues',
          'Después',
          Colors.white,
          Estilo.azul,
          () => _hacer(p, () => _despues(p)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final datos = _datos;
    final actual = datos?.todos[_vuelto] ?? (_cola.isEmpty ? null : _cola.first);
    final avance = datos?.avance;
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Repasar fotos'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    avance?.texto ?? '',
                    key: const Key('avance_fotos'),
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
                      value: avance == null || avance.total == 0
                          ? 0
                          : avance.listos / avance.total,
                      color: Estilo.azul,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_error != null) ...[
                    Text(
                      _error!,
                      style: const TextStyle(fontSize: 18, color: Estilo.deuda),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (datos == null && _error == null)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (actual != null)
                    _producto(actual)
                  else if (datos != null)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: Text(
                        'Ya están todas. Si una foto está mal, tocá «La foto está mal» en el producto.',
                        style: TextStyle(fontSize: 22, height: 1.25),
                      ),
                    ),
                  // Abajo de todo: aparece y no corre los botones de siempre.
                  if (_atras.isNotEmpty)
                    _boton(
                      'foto_anterior',
                      'Volver a la anterior',
                      Estilo.fondo,
                      Estilo.azul,
                      _volver,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
