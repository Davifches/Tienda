import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/estadisticas.dart';
import '../datos/libro.dart';
import 'mercaderia.dart';
import 'piezas/ayuda.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';

const _gris = Color(0xFF4A5068);

/// Lo que se le dice de un producto, antes de contar. Sin inventar un 0.
String fraseConteo(ConsejoConteo c) {
  final nombre = nombreVisible(c.producto.nombre);
  if (c.stock != null && c.stock! < 0) {
    return 'Te conviene contar $nombre: se vendió más de lo contado.';
  }
  if (c.vendidosSemana > 0) {
    return 'Te conviene contar $nombre: vendiste ${c.vendidosSemana} esta semana';
  }
  return 'Te conviene contar $nombre: vendiste ${c.vendidos30} en 30 días';
}

/// «Repasar cantidades»: de a un producto. «Después» lo deja para mañana.
/// Al terminar lo aconsejado: «Por hoy está bien» y un buscador.
class PantallaContar extends ConsumerStatefulWidget {
  const PantallaContar({super.key});

  @override
  ConsumerState<PantallaContar> createState() => _PantallaContarState();
}

class _PantallaContarState extends ConsumerState<PantallaContar> {
  static const _maximo = 999999;

  ConsejoConteo? _consejo;
  ProductoVista? _contando;
  int? _stock;
  var _volverAlFin = false;
  var _fin = false;
  var _listo = false;
  String? _errorCarga;

  /// NULL = todavía no dijo cuántas quedan: se ve «?», nunca un 0 inventado.
  int? _cantidad;
  var _escribiendo = false;
  var _ocupado = false;
  String? _error;

  final _buscar = TextEditingController();
  var _busquedaId = 0;
  List<ProductoVista> _resultados = [];

  @override
  void initState() {
    super.initState();
    _cargarConsejo();
  }

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  Future<void> _cargarConsejo() async {
    try {
      final c = await ref.read(estadisticasProvider).consejoDeConteo();
      if (!mounted) return;
      setState(() {
        _listo = true;
        _errorCarga = null;
        _consejo = c;
        _contando = null;
        _fin = c == null;
        _volverAlFin = false;
        _preparar();
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _listo = true;
          _errorCarga = 'No pude leer los productos.';
        });
      }
    }
  }

  void _preparar() {
    _escribiendo = false;
    _error = null;
    _cantidad = null;
    _ocupado = false;
  }

  Future<void> _entrar(ProductoVista p, {required bool alFin}) async {
    final stock = await ref.read(libroProvider).stock(p.id);
    if (!mounted) return;
    setState(() {
      _contando = p;
      _stock = stock;
      _volverAlFin = alFin;
      _fin = false;
      _preparar();
    });
  }

  void _mover(int delta) {
    // Con «?» el «−» no inventa un 0: todavía no dijo cuántos quedan.
    if (_cantidad == null && delta < 0) return;
    final n = (_cantidad ?? 0) + delta;
    setState(() {
      _cantidad = n.clamp(0, _maximo);
      _error = null;
    });
  }

  void _escribir() => setState(() {
    _escribiendo = true;
    _cantidad = null;
    _error = null;
  });

  void _pedirCantidad() {
    _escribir();
    setState(() => _error = 'Escribí cuántos quedan, o tocá Después.');
  }

  Future<void> _anotar(ProductoVista p) async {
    final n = _cantidad;
    if (n == null || _ocupado) return;
    setState(() => _ocupado = true);
    try {
      await ref.read(libroProvider).registrarConteo(
        p.id,
        n,
        nota: 'Repasar cantidades',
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
    refrescarTodo(ref);
    if (_volverAlFin) {
      setState(() {
        _contando = null;
        _fin = true;
        _preparar();
      });
      return;
    }
    await _cargarConsejo();
  }

  Future<void> _despues(ProductoVista p) async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    await ref.read(estadisticasProvider).despuesContar(p.id);
    if (!mounted) return;
    if (_volverAlFin) {
      setState(() {
        _contando = null;
        _fin = true;
        _preparar();
      });
      return;
    }
    await _cargarConsejo();
  }

  Future<void> _alBuscar(String texto) async {
    final id = ++_busquedaId;
    final q = texto.trim();
    if (q.isEmpty) {
      if (mounted) setState(() => _resultados = []);
      return;
    }
    final lista = await ref.read(libroProvider).buscarProductos(
      q,
      estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
    );
    if (!mounted || id != _busquedaId) return;
    setState(() {
      _resultados = [
        for (final p in lista)
          if (p.codigoOrigen != codigoVarios) p,
      ].take(30).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Repasar cantidades', ayuda: Ayuda.repasar),
          Expanded(child: _cuerpo()),
        ],
      ),
    );
  }

  Widget _cuerpo() {
    if (!_listo) return const Center(child: CircularProgressIndicator());
    if (_errorCarga != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _errorCarga!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22),
          ),
        ),
      );
    }
    final contando = _contando;
    if (contando != null) return _uno(contando);
    if (_fin || _consejo == null) return _final();
    return _consejoDe(_consejo!);
  }

  Widget _hoja(List<Widget> children, {Key? key}) => SingleChildScrollView(
    key: key,
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _consejoDe(ConsejoConteo c) {
    final p = c.producto;
    return _hoja([
        Center(
          child: FotoProducto(
            fotoRuta: p.fotoRuta,
            codigoOrigen: p.codigoOrigen,
            estante: p.estante,
            lado: 140,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          fraseConteo(c),
          key: const Key('contar_frase'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            height: 1.25,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('contar_este'),
          style: botonGrande(Estilo.cobrar, Colors.white),
          onPressed: _ocupado ? null : () => _entrar(p, alFin: false),
          child: const Text('Contar', textAlign: TextAlign.center),
        ),
        const SizedBox(height: 10),
        FilledButton(
          key: const Key('despues_contar'),
          style: botonGrande(Colors.white, Estilo.azul),
          onPressed: _ocupado ? null : () => _despues(p),
          child: const Text('Después', textAlign: TextAlign.center),
        ),
      ],
    );
  }

  Widget _final() => _hoja([
      const Text(
        'Por hoy está bien',
        key: Key('contar_final'),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 24,
          height: 1.25,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 8),
      const Text(
        'Si querés, contá otro.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 20, color: _gris, height: 1.25),
      ),
      const SizedBox(height: 16),
      TextField(
        key: const Key('buscar_contar'),
        controller: _buscar,
        style: const TextStyle(fontSize: 22),
        decoration: const InputDecoration(
          labelText: 'Buscar producto',
          floatingLabelStyle: TextStyle(fontSize: 18),
          filled: true,
          fillColor: Colors.white,
          prefixIcon: Icon(Icons.search, size: 32, color: Estilo.azul),
        ),
        onChanged: _alBuscar,
      ),
      const SizedBox(height: 12),
      for (final p in _resultados)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: Key('buscar_${p.id}'),
              borderRadius: BorderRadius.circular(14),
              onTap: () => _entrar(p, alFin: true),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    FotoProducto(
                      fotoRuta: p.fotoRuta,
                      codigoOrigen: p.codigoOrigen,
                      estante: p.estante,
                      lado: 64,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        nombreVisible(p.nombre),
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _uno(ProductoVista p) {
    final n = _cantidad;
    final ofreceCalculo =
        !_escribiendo && n == null && _stock != null && _stock! >= 0;
    return _hoja(
      [
        Center(
          child: FotoProducto(
            fotoRuta: p.fotoRuta,
            codigoOrigen: p.codigoOrigen,
            estante: p.estante,
            lado: _escribiendo ? 72 : 120,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          nombreVisible(p.nombre),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '¿Cuántos te quedan?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 21, color: _gris),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Estilo.deuda,
              ),
            ),
          ),
        const SizedBox(height: 16),
        if (_escribiendo)
          TecladoCantidad(
            key: const Key('teclado_conteo'),
            alCambiar: (x) => setState(() {
              _cantidad = x;
              _error = null;
            }),
          )
        else ...[
          Row(
            children: [
              _paso('−', 'Uno menos', const Key('uno_menos'), -1),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    n == null ? '?' : '$n',
                    key: const Key('cantidad'),
                    style: const TextStyle(
                      fontSize: 72,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              _paso('+', 'Uno más', const Key('uno_mas'), 1),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton(
            key: const Key('escribir_cantidad'),
            style: botonGrande(Colors.white, Estilo.azul, letra: 20),
            onPressed: _escribir,
            child: const Text('Escribir cuántos', textAlign: TextAlign.center),
          ),
        ],
        if (ofreceCalculo) ...[
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('aceptar_calculo'),
            style: botonGrande(Colors.white, Estilo.azul, letra: 22),
            onPressed: _ocupado
                ? null
                : () => setState(() {
                    _cantidad = _stock;
                    _error = null;
                  }),
            child: Text('Sí, hay $_stock', textAlign: TextAlign.center),
          ),
          const SizedBox(height: 6),
          const Text(
            'Es el cálculo de la app. No es un conteo hasta que lo guardás.',
            key: Key('aviso_calculo'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: _gris, height: 1.25),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('anotar_conteo'),
          style: botonGrande(Estilo.cobrar, Colors.white),
          onPressed: _ocupado
              ? null
              : n == null
              ? _pedirCantidad
              : () => _anotar(p),
          child: Text(
            switch (n) {
              null => 'Decí cuántos quedan',
              0 => 'No queda ninguno',
              1 => 'Queda 1',
              _ => 'Quedan $n',
            },
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(
          key: const Key('despues_contar'),
          style: botonGrande(Colors.white, Estilo.azul, letra: 20),
          onPressed: _ocupado ? null : () => _despues(p),
          child: const Text('Después', textAlign: TextAlign.center),
        ),
      ],
    );
  }

  Widget _paso(String signo, String etiqueta, Key clave, int delta) {
    final lado = altoConLetra(context, 64);
    return OutlinedButton(
      key: clave,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Estilo.azul,
        minimumSize: Size.square(lado),
        padding: EdgeInsets.zero,
        side: const BorderSide(color: Estilo.azul, width: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () => _mover(delta),
      child: Text(
        signo,
        semanticsLabel: etiqueta,
        style: const TextStyle(
          fontSize: 36,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
