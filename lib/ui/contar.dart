import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../datos/estadisticas.dart';
import '../datos/libro.dart';
import 'mercaderia.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'proveedores.dart';

const _gris = Color(0xFF4A5068);

/// Dónde se anota que esta semana ya no se ofrece contar. En las pruebas, una carpeta temporal.
final carpetaAvisosProvider = Provider<Future<Directory> Function()>(
  (ref) => getApplicationDocumentsDirectory,
);

final avisoContarProvider = Provider<AvisoContar>(
  (ref) =>
      AvisoContar(ref.watch(carpetaAvisosProvider), ref.watch(relojProvider)),
);

/// Recuerda la semana en que dijo «Ahora no» o ya contó, para no insistir hasta el lunes.
///
/// Es un archivo chico con la fecha de ese lunes, al lado de la base. No es un dato de la tienda:
/// no entra en la copia de seguridad, y si se pierde solo se vuelve a ofrecer una vez.
class AvisoContar {
  AvisoContar(this._carpeta, this._reloj);

  final Future<Directory> Function() _carpeta;
  final int Function() _reloj;

  /// Por si el archivo no se puede escribir: al menos no insiste mientras la app está abierta.
  String? _memoria;

  String _semana() {
    final l = lunesDe(_reloj());
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${l.year}-${dos(l.month)}-${dos(l.day)}';
  }

  Future<File> _archivo() async {
    final c = await _carpeta();
    return File('${c.path}${Platform.pathSeparator}contar_semana.txt');
  }

  Future<bool> escondido() async {
    final semana = _semana();
    if (_memoria == semana) return true;
    try {
      final f = await _archivo();
      // Lectura corta y sincrónica: son diez letras.
      return f.existsSync() && f.readAsStringSync().trim() == semana;
    } catch (_) {
      return false;
    }
  }

  Future<void> esconderEstaSemana() async {
    final semana = _memoria = _semana();
    try {
      (await _archivo()).writeAsStringSync(semana);
    } catch (_) {
      // Queda en la memoria; no vale la pena frenar a nadie por esto.
    }
  }
}

/// «Contar 5»: los más vendidos que no se contaron en 7 días, de a uno.
/// Se puede saltar uno o dejarlo: cada conteo queda anotado al tocarlo.
class PantallaContar extends ConsumerStatefulWidget {
  const PantallaContar({super.key});

  @override
  ConsumerState<PantallaContar> createState() => _PantallaContarState();
}

class _PantallaContarState extends ConsumerState<PantallaContar> {
  static const _maximo = 999999; // lo mismo que deja escribir el teclado

  List<ProductoVista>? _lista;
  Map<String, NivelStock> _niveles = const {};
  var _indice = 0;
  var _contados = 0;

  /// NULL = todavía no dijo cuántas quedan: se ve «?», nunca un 0 inventado.
  int? _cantidad;
  var _escribiendo = false;
  var _ocupado = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final est = ref.read(estadisticasProvider);
    try {
      final lista = await est.porContar();
      final niveles = await est.niveles();
      if (!mounted) return;
      setState(() {
        _lista = lista;
        _niveles = niveles;
        _preparar();
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'No pude leer los productos.');
    }
  }

  /// Si ya se contó antes, arranca en lo que debería quedar.
  void _preparar() {
    _escribiendo = false;
    _error = null;
    _cantidad = null;
    if (_indice >= _lista!.length) return;
    final n = _niveles[_lista![_indice].id];
    if (n != null && n.conocido) _cantidad = n.queda;
  }

  void _mover(int delta) {
    final n = (_cantidad ?? 0) + delta;
    setState(() {
      _cantidad = n.clamp(0, _maximo);
      _error = null;
    });
  }

  /// El teclado empieza vacío, así que la cantidad también.
  void _escribir() => setState(() {
    _escribiendo = true;
    _cantidad = null;
    _error = null;
  });

  void _pedirCantidad() {
    _escribir();
    setState(() => _error = 'Escribí cuántos quedan, o tocá Saltar este.');
  }

  Future<void> _seguir() async {
    final ultimo = _indice + 1 >= _lista!.length;
    if (ultimo) await ref.read(avisoContarProvider).esconderEstaSemana();
    if (!mounted) return;
    setState(() {
      _ocupado = false;
      _indice++;
      _preparar();
    });
  }

  Future<void> _anotar(ProductoVista p) async {
    final n = _cantidad;
    if (n == null || _ocupado) return;
    setState(() => _ocupado = true);
    final aviso = ref.read(avisoContarProvider);
    try {
      await ref.read(libroProvider).registrarConteo(p.id, n, nota: 'Contar 5');
    } on ReglaRota catch (e) {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _error = e.mensaje;
        });
      }
      return;
    }
    // Con uno contado ya cumplió la semana, aunque deje el resto.
    await aviso.esconderEstaSemana();
    if (!mounted) return;
    _contados++;
    refrescarTodo(ref);
    await _seguir();
  }

  Future<void> _ahoraNo() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final navegador = Navigator.of(context);
    await ref.read(avisoContarProvider).esconderEstaSemana();
    if (mounted) navegador.pop();
  }

  @override
  Widget build(BuildContext context) {
    final lista = _lista;
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Contar'),
          Expanded(
            child: lista == null
                ? Center(
                    child: _error == null
                        ? const CircularProgressIndicator()
                        : Text(_error!, style: const TextStyle(fontSize: 22)),
                  )
                : _indice >= lista.length
                ? _final(lista.isEmpty)
                : _uno(lista[_indice], lista.length),
          ),
        ],
      ),
    );
  }

  Widget _final(bool nada) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text(
        nada
            ? 'No hay nada para contar por ahora. '
                  'Se cuentan los más vendidos, una vez por semana.'
            : _contados == 0
            ? 'Listo. No anoté ningún conteo.'
            : _contados == 1
            ? 'Listo. Contaste 1 producto.'
            : 'Listo. Contaste $_contados productos.',
        key: const Key('contar_final'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 24,
          height: 1.25,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        key: const Key('listo'),
        style: botonGrande(Estilo.azul, Colors.white),
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Listo'),
      ),
    ],
  );

  Widget _uno(ProductoVista p, int total) {
    final n = _cantidad;
    return SingleChildScrollView(
      // Cada producto empieza arriba, aunque el anterior haya quedado corrido.
      key: ValueKey(p.id),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Producto ${_indice + 1} de $total. Una vez por semana.',
            key: const Key('contar_avance'),
            style: const TextStyle(fontSize: 20, color: _gris, height: 1.25),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                // Escribiendo se saca la foto: así entran el teclado y el botón.
                if (!_escribiendo) ...[
                  FotoProducto(
                    fotoRuta: p.fotoRuta,
                    codigoOrigen: p.codigoOrigen,
                    estante: p.estante,
                    lado: 120,
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  p.nombre,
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
              ],
            ),
          ),
          // Arriba del teclado: abajo quedaría fuera de la pantalla.
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Estilo.deuda,
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (_escribiendo)
            // Con clave: cuando se borra el aviso de arriba, no pierde lo escrito.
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
              child: const Text(
                'Escribir cuántos',
                textAlign: TextAlign.center,
              ),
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
            child: Text(switch (n) {
              null => 'Decí cuántos quedan',
              0 => 'No queda ninguno',
              1 => 'Queda 1',
              _ => 'Quedan $n',
            }, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const Key('saltar'),
                  style: botonGrande(Colors.white, Estilo.azul, letra: 20),
                  onPressed: _ocupado ? null : _seguir,
                  child: const Text('Saltar este', textAlign: TextAlign.center),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const Key('ahora_no'),
                  style: botonGrande(Colors.white, Estilo.azul, letra: 20),
                  onPressed: _ocupado ? null : _ahoraNo,
                  child: const Text('Ahora no', textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _paso(String signo, String etiqueta, Key clave, int delta) =>
      OutlinedButton(
        key: clave,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Estilo.azul,
          fixedSize: const Size.square(88),
          padding: EdgeInsets.zero,
          side: const BorderSide(color: Estilo.azul, width: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: () => _mover(delta),
        child: Text(
          signo,
          semanticsLabel: etiqueta,
          style: const TextStyle(
            fontSize: 44,
            height: 1,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}
