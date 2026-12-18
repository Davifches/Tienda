import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import 'contar_caja.dart';
import 'fiado_piezas.dart';
import 'monto.dart';
import 'piezas/ayuda.dart';
import 'piezas/aviso_caja.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';
import 'vender.dart' show pedirTexto;

/// Poner, sacar, prestar o anotar una devolución de plata de la caja.
/// Un préstamo no es fiado: no se suma a lo que deben.
class PantallaPlataCaja extends ConsumerStatefulWidget {
  const PantallaPlataCaja({super.key});

  @override
  ConsumerState<PantallaPlataCaja> createState() => _PantallaPlataCajaState();
}

enum _Paso { menu, monto }

class _Elegida {
  const _Elegida(this.id, this.nombre, this.deben);
  final String id;
  final String nombre;
  final int? deben;
}

class _PantallaPlataCajaState extends ConsumerState<PantallaPlataCaja> {
  var _paso = _Paso.menu;
  var _cargando = true;
  var _guardando = false;
  var _escribir = false;
  var _tecla = 0;
  QuePlata? _que;
  String? _cuentaId;
  String? _cuentaNombre;
  int? _deben;
  int? _escrito;
  List<SaldoCuenta> _prestamos = const [];
  final _nota = TextEditingController();
  final Map<int, int> _cantidades = {
    for (final d in denominacionesCentavos) d: 0,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    try {
      final lista = await ref.read(libroProvider).prestamosPendientes();
      if (!mounted) return;
      setState(() {
        _prestamos = lista;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargando = false);
      avisar(context, avisoNoPudeLeer, tipo: TipoAviso.error);
    }
  }

  int? get _total {
    if (_escribir) return _escrito;
    var s = 0;
    for (final e in _cantidades.entries) {
      s += e.key * e.value;
    }
    return s;
  }

  void _limpiarMonto() {
    for (final d in denominacionesCentavos) {
      _cantidades[d] = 0;
    }
    _escrito = null;
    _escribir = false;
    _tecla++;
    _nota.clear();
  }

  void _irMonto(QuePlata que, {String? id, String? nombre, int? deben}) {
    setState(() {
      _que = que;
      _cuentaId = id;
      _cuentaNombre = nombre;
      _deben = deben;
      _paso = _Paso.monto;
      _limpiarMonto();
    });
  }

  Future<void> _empezar(QuePlata que) async {
    if (que == QuePlata.devolvio && _prestamos.isEmpty) return;
    if (que == QuePlata.presto || que == QuePlata.devolvio) {
      final e = await Navigator.of(context).push<_Elegida>(
        MaterialPageRoute(
          builder: (_) => _PantallaPersona(soloQuienesDeben: que == QuePlata.devolvio),
        ),
      );
      if (e == null || !mounted) return;
      _irMonto(que, id: e.id, nombre: e.nombre, deben: e.deben);
      return;
    }
    _irMonto(que);
  }

  Future<bool> _preguntarIgual(int esperada) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'En la caja debería haber ${textoBs(esperada)}. ¿Anotar igual?',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Estilo.textoOscuro,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                key: const Key('anotar_igual'),
                style: botonGrande(Estilo.azul, Colors.white, letra: 20),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Anotar igual', textAlign: TextAlign.center),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('no_anotar'),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.fromHeight(altoConLetra(ctx, 60)),
                  foregroundColor: Estilo.azul,
                  side: const BorderSide(color: Estilo.azul, width: 2),
                  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('No, volver', textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
    return r ?? false;
  }

  Future<void> _anotar() async {
    if (_guardando) return;
    final que = _que;
    final total = _total;
    if (que == null || total == null || total <= 0) {
      avisar(context, 'Poné cuánta plata fue.', tipo: TipoAviso.atencion);
      return;
    }
    setState(() => _guardando = true);
    try {
      final libro = ref.read(libroProvider);
      if (que == QuePlata.saco || que == QuePlata.presto) {
        final esperada = await libro.cajaEsperada();
        if (!mounted) return;
        if (esperada != null && total > esperada) {
          setState(() => _guardando = false);
          final seguir = await _preguntarIgual(esperada);
          if (!seguir || !mounted) return;
          setState(() => _guardando = true);
        }
      }
      Map<int, int>? billetes;
      if (!_escribir) {
        billetes = {
          for (final e in _cantidades.entries)
            if (e.value > 0) e.key: e.value,
        };
        if (billetes.isEmpty) billetes = null;
      }
      final nota = que == QuePlata.saco ? _nota.text.trim() : '';
      final id = await libro.registrarPlataCajon(
        que,
        total,
        cuentaId: _cuentaId,
        billetes: billetes,
        nota: nota.isEmpty ? null : nota,
      );
      if (!mounted) return;
      final titulo = _fraseLista(que, total, _cuentaNombre);
      setState(() {
        _paso = _Paso.menu;
        _que = null;
        _guardando = false;
      });
      await _cargar();
      if (!mounted) return;
      var ya = false;
      avisar(
        context,
        titulo,
        boton: 'Me equivoqué',
        claveBoton: const Key('me_equivoque_plata'),
        alTocarBoton: () async {
          if (ya || !mounted) return;
          ya = true;
          try {
            await ref.read(libroProvider).anularPlataCajon(id, 'Me equivoqué');
          } on ReglaRota catch (e) {
            if (mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
            return;
          } catch (_) {
            if (mounted) {
              avisar(context, 'No se pudo deshacer. Probá otra vez.', tipo: TipoAviso.error);
            }
            return;
          }
          if (!mounted) return;
          await _cargar();
          if (mounted) avisar(context, 'Se anuló.');
        },
      );
    } on ReglaRota catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      avisar(context, e.mensaje, tipo: TipoAviso.error);
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      avisar(context, avisoNoPudeLeer, tipo: TipoAviso.error);
    }
  }

  String _fraseLista(QuePlata que, int centavos, String? nombre) {
    final plata = textoBs(centavos);
    return switch (que) {
      QuePlata.puso => 'Anoté que pusiste $plata',
      QuePlata.saco => 'Anoté que sacaste $plata',
      QuePlata.presto => 'Le prestaste a ${nombre ?? 'esa persona'} $plata',
      QuePlata.devolvio => nombre == null
          ? 'Te devolvieron $plata'
          : '$nombre te devolvió $plata',
    };
  }

  String get _tituloMonto => switch (_que) {
    QuePlata.puso => 'Puse plata',
    QuePlata.saco => 'Saqué plata',
    QuePlata.presto => 'Presté plata',
    QuePlata.devolvio => 'Me devolvieron',
    null => 'Poner o sacar plata',
  };

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _paso == _Paso.menu && !_guardando,
      onPopInvokedWithResult: (salio, _) {
        if (salio || _guardando) return;
        setState(() {
          _paso = _Paso.menu;
          _que = null;
        });
      },
      child: Scaffold(
        backgroundColor: Estilo.fondo,
        body: Column(
          children: [
            EncabezadoPantalla(
              titulo: _paso == _Paso.menu ? 'Poner o sacar plata' : _tituloMonto,
              ayuda: Ayuda.plata,
            ),
            Expanded(
              child: _paso == _Paso.menu
                  ? SafeArea(top: false, child: _menu())
                  : _monto(),
            ),
            if (_paso == _Paso.monto) _barra(),
          ],
        ),
      ),
    );
  }

  Widget _menu() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    final hayDeuda = _prestamos.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _accion(
          key: const Key('puse_plata'),
          icono: Icons.add_circle_outline,
          titulo: 'Puse plata',
          linea: 'Traje cambio de otro lado',
          onPressed: () => _empezar(QuePlata.puso),
        ),
        _accion(
          key: const Key('saque_plata'),
          icono: Icons.remove_circle_outline,
          titulo: 'Saqué plata',
          linea: 'Para mí o para otra cosa',
          onPressed: () => _empezar(QuePlata.saco),
        ),
        _accion(
          key: const Key('preste_plata'),
          icono: Icons.handshake_outlined,
          titulo: 'Presté plata',
          linea: 'A alguien de la casa',
          onPressed: () => _empezar(QuePlata.presto),
        ),
        _accion(
          key: const Key('devolvieron_plata'),
          icono: Icons.undo,
          titulo: 'Me devolvieron',
          linea: hayDeuda ? 'Lo que había prestado' : 'Nadie te debe un préstamo',
          onPressed: hayDeuda ? () => _empezar(QuePlata.devolvio) : null,
        ),
        if (hayDeuda) ...[
          const SizedBox(height: 8),
          const Text(
            'Te deben de préstamos',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Estilo.azul,
            ),
          ),
          const SizedBox(height: 4),
          for (final p in _prestamos) _filaPrestamo(p),
        ],
      ],
    );
  }

  Widget _accion({
    required Key key,
    required IconData icono,
    required String titulo,
    required String linea,
    required VoidCallback? onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FilledButton(
        key: key,
        style: botonGrande(
          onPressed == null ? const Color(0xFFD5D8E2) : Colors.white,
          Estilo.azul,
          letra: 22,
        ).copyWith(
          side: const WidgetStatePropertyAll(BorderSide(color: Estilo.azul, width: 2)),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            ExcludeSemantics(child: Icon(icono, size: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, textAlign: TextAlign.start),
                  Text(
                    linea,
                    textAlign: TextAlign.start,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaPrestamo(SaldoCuenta p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('prestamo_${p.cuenta.id}'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => _irMonto(
            QuePlata.devolvio,
            id: p.cuenta.id,
            nombre: p.cuenta.nombre,
            deben: p.saldoCentavos,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: altoConLetra(context, 60)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      p.cuenta.nombre,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Estilo.textoOscuro,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Falta ${textoBs(p.saldoCentavos)}',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Estilo.textoOscuro,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _monto() {
    final nombre = _cuentaNombre;
    final deben = _deben;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      children: [
        if (nombre != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              nombre,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Estilo.azul,
              ),
            ),
          ),
        if (_que == QuePlata.devolvio && deben != null && deben > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilledButton(
              key: const Key('todo_devolucion'),
              style: botonGrande(Estilo.cobrar, Colors.white, letra: 22),
              onPressed: () => setState(() {
                _escribir = true;
                _escrito = deben;
                _tecla++;
              }),
              child: Text('Todo: ${textoBs(deben)}', textAlign: TextAlign.center),
            ),
          ),
        TextButton(
          key: Key(_escribir ? 'tocar_billetes' : 'escribir_monto'),
          style: TextButton.styleFrom(
            minimumSize: Size.fromHeight(altoConLetra(context, 60)),
            foregroundColor: Estilo.azul,
            textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          onPressed: () => setState(() {
            _escribir = !_escribir;
            if (_escribir) {
              _escrito = null;
            }
            _tecla++;
          }),
          child: Text(
            _escribir ? 'Tocar billetes y monedas' : 'Escribir el monto',
            textAlign: TextAlign.center,
          ),
        ),
        if (_escribir)
          TecladoEnPantalla(
            key: ValueKey('teclado_$_tecla'),
            inicial: _escrito,
            alCambiar: (c) => setState(() => _escrito = c),
          )
        else
          SelectorDeBilletes(
            cantidades: _cantidades,
            alCambiar: (d, n) => setState(() => _cantidades[d] = n),
          ),
        if (_que == QuePlata.saco) ...[
          const SizedBox(height: 8),
          TextField(
            key: const Key('nota_saco'),
            controller: _nota,
            style: const TextStyle(fontSize: 22),
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: '¿Para qué?',
              floatingLabelStyle: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ],
    );
  }

  Widget _barra() {
    final total = _total;
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'TOTAL',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Estilo.azul,
                ),
              ),
              Text(
                total == null ? 'Bs 0' : textoBs(total),
                key: const Key('total_plata'),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Estilo.textoOscuro,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('anotar_plata'),
                style: botonGrande(Estilo.azul, Colors.white),
                onPressed: _guardando ? null : _anotar,
                child: const Text('Anotar', textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Elige a una persona. En una devolución, solo quienes deben un préstamo.
class _PantallaPersona extends ConsumerStatefulWidget {
  const _PantallaPersona({required this.soloQuienesDeben});

  final bool soloQuienesDeben;

  @override
  ConsumerState<_PantallaPersona> createState() => _PantallaPersonaState();
}

class _PantallaPersonaState extends ConsumerState<_PantallaPersona> {
  var _cargando = true;
  List<SaldoCuenta> _deudas = const [];
  List<CuentaVista> _gente = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    try {
      final libro = ref.read(libroProvider);
      if (widget.soloQuienesDeben) {
        final deudas = await libro.prestamosPendientes();
        if (!mounted) return;
        setState(() {
          _deudas = deudas;
          _cargando = false;
        });
      } else {
        final gente = await libro.cuentasClientes();
        if (!mounted) return;
        setState(() {
          _gente = gente;
          _cargando = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargando = false);
      avisar(context, avisoNoPudeLeer, tipo: TipoAviso.error);
    }
  }

  Future<void> _nueva() async {
    final escrito = await pedirTexto(context, 'Nombre', 'Agregar persona');
    if (escrito == null || !mounted) return;
    final nombre = escrito.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (nombre.isEmpty) {
      avisar(context, 'Escribí el nombre.', tipo: TipoAviso.atencion);
      return;
    }
    try {
      final libro = ref.read(libroProvider);
      final parecidos = await libro.clientesParecidos(nombre);
      if (!mounted) return;
      if (parecidos.isNotEmpty) {
        final misma = await preguntarSiEsLaMisma(context, parecidos.first.nombre);
        if (!mounted || misma == null) return;
        if (misma) {
          Navigator.pop(context, _Elegida(parecidos.first.id, parecidos.first.nombre, null));
          return;
        }
      }
      final id = await libro.crearCuenta(nombre);
      if (!mounted) return;
      Navigator.pop(context, _Elegida(id, nombre, null));
    } on ReglaRota catch (e) {
      if (mounted) avisar(context, e.mensaje, tipo: TipoAviso.error);
    } catch (_) {
      if (mounted) avisar(context, 'No se anotó. Probá otra vez.', tipo: TipoAviso.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.soloQuienesDeben ? '¿Quién te devolvió?' : '¿A quién le prestaste?';
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          EncabezadoPantalla(titulo: titulo),
          if (!widget.soloQuienesDeben)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: FilledButton(
                key: const Key('agregar_persona'),
                style: botonGrande(Estilo.azul, Colors.white, letra: 22),
                onPressed: _nueva,
                child: const Text('Agregar persona', textAlign: TextAlign.center),
              ),
            ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : SafeArea(
                    top: false,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        if (widget.soloQuienesDeben && _deudas.isEmpty)
                          const Text(
                            'Nadie te debe un préstamo.',
                            style: TextStyle(fontSize: 20, color: Estilo.textoOscuro),
                          ),
                        if (!widget.soloQuienesDeben && _gente.isEmpty)
                          const Text(
                            'Todavía no hay personas. Agregá una.',
                            style: TextStyle(fontSize: 20, color: Estilo.textoOscuro),
                          ),
                        for (final p in _deudas)
                          _fila(
                            p.cuenta.id,
                            p.cuenta.nombre,
                            'Falta ${textoBs(p.saldoCentavos)}',
                            () => Navigator.pop(
                              context,
                              _Elegida(p.cuenta.id, p.cuenta.nombre, p.saldoCentavos),
                            ),
                          ),
                        for (final c in _gente)
                          _fila(
                            c.id,
                            c.nombre,
                            null,
                            () => Navigator.pop(context, _Elegida(c.id, c.nombre, null)),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _fila(String id, String nombre, String? detalle, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('elegir_$id'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: altoConLetra(context, 60)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Estilo.textoOscuro,
                    ),
                  ),
                  if (detalle != null)
                    Text(
                      detalle,
                      style: const TextStyle(fontSize: 18, color: Estilo.textoOscuro),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
