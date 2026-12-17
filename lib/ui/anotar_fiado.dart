import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'elegir_varios.dart';
import 'fiado_piezas.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/avisos.dart';
import 'proveedores.dart';

/// Lo que se anotó, para volver a la persona y poder deshacerlo.
class FiadoGuardado {
  const FiadoGuardado({required this.grupoId, required this.centavos});
  final String grupoId;
  final int centavos;
}

/// «Anotar un fiado»: pasar el cuaderno. Persona → monto o productos → día y nota → guardar.
/// Si [cuentaFija] viene, la persona ya está elegida (se abre desde la cuenta de esa persona).
class PantallaAnotarFiado extends ConsumerStatefulWidget {
  const PantallaAnotarFiado({super.key, this.cuentaFija});
  final CuentaVista? cuentaFija;

  @override
  ConsumerState<PantallaAnotarFiado> createState() => _AnotarFiadoState();
}

enum _Dia { hoy, otro, noMeAcuerdo }

class _AnotarFiadoState extends ConsumerState<PantallaAnotarFiado> {
  int _paso = 0; // 0 persona, 1 qué se llevó, 2 día y nota, 3 listo
  final _buscar = TextEditingController();
  final _monto = TextEditingController();
  final _nota = TextEditingController();
  List<CuentaVista> _clientes = [];
  CuentaVista? _persona; // ya existe
  String? _nombreNuevo; // todavía no existe: se crea al guardar
  bool _conProductos = false;
  final Map<ProductoVista, int> _productos = {};
  _Dia _dia = _Dia.hoy;
  DateTime? _otroDia;
  bool _guardando = false;
  String? _ultimoGuardado;

  @override
  void initState() {
    super.initState();
    _persona = widget.cuentaFija;
    if (_persona != null) _paso = 1;
    _cargarClientes();
  }

  @override
  void dispose() {
    _buscar.dispose();
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _cargarClientes() async {
    final l = await ref.read(libroProvider).cuentasClientes();
    if (mounted) setState(() => _clientes = l);
  }

  String get _nombre => _persona?.nombre ?? _nombreNuevo ?? '';

  /// Hay algo escrito que se perdería al volver.
  bool get _hayAlgo =>
      _paso < 3 &&
      (_buscar.text.trim().isNotEmpty ||
          (_persona != null && widget.cuentaFija == null) ||
          _nombreNuevo != null ||
          _monto.text.trim().isNotEmpty ||
          _productos.isNotEmpty ||
          _nota.text.trim().isNotEmpty ||
          _dia != _Dia.hoy);

  void _avisar(String t) => avisar(context, t, tipo: TipoAviso.error);

  Future<void> _alVolver() async {
    if (_paso == 3) {
      Navigator.of(context).pop();
      return;
    }
    final primero = widget.cuentaFija == null ? 0 : 1;
    if (_paso > primero) {
      setState(() => _paso--);
      return;
    }
    if (!_hayAlgo || await confirmarSalir(context)) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  // ---- Paso 0: persona ----

  Future<void> _elegirNombreNuevo() async {
    final texto = _buscar.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (texto.isEmpty) return;
    final parecidos = await ref.read(libroProvider).clientesParecidos(texto);
    if (!mounted) return;
    if (parecidos.isNotEmpty) {
      final c = parecidos.first;
      final misma = await preguntarSiEsLaMisma(context, c.nombre);
      if (!mounted || misma == null) return;
      if (misma) {
        setState(() {
          _persona = c;
          _nombreNuevo = null;
          _paso = 1;
        });
        return;
      }
    }
    setState(() {
      _persona = null;
      _nombreNuevo = texto;
      _paso = 1;
    });
  }

  Widget _pasoPersona() {
    final q = normalizar(_buscar.text);
    final lista = [
      for (final c in _clientes)
        if (q.isEmpty || normalizar(c.nombre).contains(q)) c,
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('¿Quién se llevó la mercadería?', style: TextStyle(fontSize: 26)),
        const SizedBox(height: 12),
        TextField(
          key: const Key('buscar_persona'),
          controller: _buscar,
          style: const TextStyle(fontSize: 24),
          decoration: const InputDecoration(
            labelText: 'Escribí el nombre para buscar',
            prefixIcon: Icon(Icons.search, size: 32),
            floatingLabelStyle: TextStyle(fontSize: 18),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (_buscar.text.trim().isNotEmpty)
          FilledButton(
            key: const Key('persona_nueva'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
            onPressed: _elegirNombreNuevo,
            child: Text(
              'Es una persona nueva: ${_buscar.text.trim()}',
              style: const TextStyle(fontSize: 22),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 8),
        if (_clientes.isEmpty && _buscar.text.trim().isEmpty)
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Todavía no anotaste a nadie. Escribí el nombre de la primera persona.',
              style: TextStyle(fontSize: 20),
            ),
          ),
        for (final c in lista)
          Card(
            child: ListTile(
              key: Key('elegir_${c.id}'),
              minVerticalPadding: 14,
              title: Text(c.nombre, style: const TextStyle(fontSize: 22)),
              onTap: () => setState(() {
                _persona = c;
                _nombreNuevo = null;
                _paso = 1;
              }),
            ),
          ),
      ],
    );
  }

  // ---- Paso 1: qué se llevó ----

  int get _totalProductos => _productos.entries.fold(
    0,
    (s, e) => s + montoLinea(e.key.precioVenta ?? 0, e.value),
  );

  int? get _montoSuelto {
    final t = _monto.text.trim();
    if (t.isEmpty) return null;
    try {
      final c = centavosDesdeTexto(t);
      return c > 0 ? c : null;
    } on MontoInvalido {
      return null;
    }
  }

  bool get _montoMalEscrito {
    final t = _monto.text.trim();
    if (t.isEmpty) return false;
    return _montoSuelto == null;
  }

  Future<void> _agregarProducto() async {
    final elegidos = await elegirVarios(
      context,
      ref.read(libroProvider),
      elegidos: Map<ProductoVista, int>.from(_productos),
    );
    if (elegidos == null || !mounted) return;
    setState(() {
      _productos
        ..clear()
        ..addAll(elegidos);
    });
  }

  Widget _pasoCuanto() {
    final total = _conProductos ? _totalProductos : (_montoSuelto ?? 0);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Fiado de $_nombre', style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 4),
        const Text(
          'Anotá lo que se llevó hoy.',
          style: TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 16),
        _Opcion(
          clave: const Key('modo_monto'),
          texto: 'Solo cuánto debe',
          elegido: !_conProductos,
          onTap: () => setState(() => _conProductos = false),
        ),
        const SizedBox(height: 8),
        _Opcion(
          clave: const Key('modo_productos'),
          texto: 'Elegir productos',
          elegido: _conProductos,
          onTap: () => setState(() => _conProductos = true),
        ),
        const SizedBox(height: 16),
        if (!_conProductos)
          TextField(
            key: const Key('monto_fiado'),
            controller: _monto,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 28),
            decoration: InputDecoration(
              labelText: '¿Cuánto debe? (Bs)',
              errorText: _montoMalEscrito ? 'No entendí ese monto' : null,
              floatingLabelStyle: const TextStyle(fontSize: 18),
            ),
            onChanged: (_) => setState(() {}),
          )
        else ...[
          for (final e in _productos.entries)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${nombreVisible(e.key.nombre)}\n${textoDesdeCentavos(montoLinea(e.key.precioVenta ?? 0, e.value))}',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    IconButton(
                      iconSize: 36,
                      onPressed: () => setState(() {
                        if (e.value <= 1) {
                          _productos.remove(e.key);
                        } else {
                          _productos[e.key] = e.value - 1;
                        }
                      }),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text('${e.value}', style: const TextStyle(fontSize: 26)),
                    IconButton(
                      iconSize: 36,
                      onPressed: () => setState(() => _productos[e.key] = e.value + 1),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            ),
          OutlinedButton(
            key: const Key('agregar_producto'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(64)),
            onPressed: _agregarProducto,
            child: const Text('Agregar productos', style: TextStyle(fontSize: 22)),
          ),
        ],
        const SizedBox(height: 16),
        Text('Total: ${textoDesdeCentavos(total)}', style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('siguiente_cuanto'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
          onPressed: total > 0 ? () => setState(() => _paso = 2) : null,
          child: const Text('Siguiente', style: TextStyle(fontSize: 26)),
        ),
      ],
    );
  }

  // ---- Paso 2: día y nota ----

  Future<void> _elegirOtroDia() async {
    final ahora = DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)());
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final d = await showDatePicker(
      context: context,
      initialDate: _otroDia ?? hoy.subtract(const Duration(days: 1)),
      firstDate: DateTime(2020),
      lastDate: hoy,
      helpText: '¿Qué día fue?',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (d == null || !mounted) return;
    setState(() {
      _otroDia = d;
      _dia = _Dia.otro;
    });
  }

  Widget _pasoDia() {
    final total = _conProductos ? _totalProductos : (_montoSuelto ?? 0);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('¿Qué día se lo llevó?', style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 12),
        _Opcion(
          clave: const Key('dia_hoy'),
          texto: 'Hoy',
          elegido: _dia == _Dia.hoy,
          onTap: () => setState(() => _dia = _Dia.hoy),
        ),
        const SizedBox(height: 8),
        _Opcion(
          clave: const Key('dia_otro'),
          texto: _dia == _Dia.otro && _otroDia != null
              ? 'Otro día: ${dos(_otroDia!.day)}/${dos(_otroDia!.month)}/${_otroDia!.year}'
              : 'Otro día',
          elegido: _dia == _Dia.otro,
          onTap: _elegirOtroDia,
        ),
        const SizedBox(height: 8),
        _Opcion(
          clave: const Key('dia_no_me_acuerdo'),
          texto: 'No me acuerdo',
          elegido: _dia == _Dia.noMeAcuerdo,
          onTap: () => setState(() => _dia = _Dia.noMeAcuerdo),
        ),
        if (_dia == _Dia.noMeAcuerdo)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Se anota la deuda sin día. Más adelante se puede revisar.',
              style: TextStyle(fontSize: 18),
            ),
          ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('nota_fiado'),
          controller: _nota,
          style: const TextStyle(fontSize: 22),
          decoration: const InputDecoration(
            labelText: 'Una nota (si querés)',
            floatingLabelStyle: TextStyle(fontSize: 18),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        Text(
          '$_nombre · ${textoDesdeCentavos(total)}',
          style: const TextStyle(fontSize: 24),
        ),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('guardar_fiado'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
          onPressed: _guardando || (_dia == _Dia.otro && _otroDia == null)
              ? null
              : _guardar,
          child: const Text('Guardar', style: TextStyle(fontSize: 28)),
        ),
      ],
    );
  }

  Future<void> _guardar() async {
    if (_guardando) return; // un segundo toque no anota otro fiado
    setState(() => _guardando = true);
    final libro = ref.read(libroProvider);
    try {
      int? fecha;
      if (_dia == _Dia.otro && _otroDia != null) {
        final ahora = DateTime.fromMillisecondsSinceEpoch(ref.read(relojProvider)());
        final esHoy = _otroDia!.year == ahora.year &&
            _otroDia!.month == ahora.month &&
            _otroDia!.day == ahora.day;
        fecha = esHoy
            ? null
            : DateTime(_otroDia!.year, _otroDia!.month, _otroDia!.day, 12)
                  .millisecondsSinceEpoch;
      }
      final monto = _conProductos ? null : _montoSuelto;
      final centavos = _conProductos ? _totalProductos : (monto ?? 0);
      final cantidades = _conProductos
          ? {for (final e in _productos.entries) e.key.id: e.value}
          : <String, int>{};
      final grupo = await libro.db.transaction(() async {
        final cuenta = _persona?.id ?? await libro.crearCuenta(_nombreNuevo!);
        return libro.registrarFiado(
          cuenta,
          cantidades: cantidades,
          montoSuelto: monto,
          fecha: fecha,
          fechaDudosa: _dia == _Dia.noMeAcuerdo,
          nota: _nota.text,
        );
      });
      if (!mounted) return;
      refrescarTodo(ref);
      if (widget.cuentaFija != null && Navigator.of(context).canPop()) {
        Navigator.of(context).pop(FiadoGuardado(grupoId: grupo, centavos: centavos));
        return;
      }
      _ultimoGuardado = '$_nombre · ${textoDesdeCentavos(centavos)}';
      setState(() => _paso = 3);
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    } catch (_) {
      avisar(context, 'No se anotó. Probá otra vez.', tipo: TipoAviso.error);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _otroMas() {
    _buscar.clear();
    _monto.clear();
    _nota.clear();
    _productos.clear();
    _persona = widget.cuentaFija;
    _nombreNuevo = null;
    _conProductos = false;
    _dia = _Dia.hoy;
    _otroDia = null;
    _cargarClientes();
    setState(() => _paso = widget.cuentaFija == null ? 0 : 1);
  }

  Widget _pasoListo() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 96),
          const SizedBox(height: 12),
          const Text('Fiado anotado', style: TextStyle(fontSize: 30)),
          Text(_ultimoGuardado ?? '', style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('anotar_otro'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
              onPressed: _otroMas,
              child: const Text('Anotar otro', style: TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              key: const Key('listo_fiado'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(64)),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Ya terminé', style: TextStyle(fontSize: 24)),
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _alVolver();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Anotar lo que se llevó'),
          leading: BackButton(onPressed: _alVolver),
        ),
        body: switch (_paso) {
          0 => _pasoPersona(),
          1 => _pasoCuanto(),
          2 => _pasoDia(),
          _ => _pasoListo(),
        },
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.clave,
    required this.texto,
    required this.elegido,
    required this.onTap,
  });
  final Key clave;
  final String texto;
  final bool elegido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final estilo = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(64)),
      textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 22)),
      side: elegido ? null : WidgetStatePropertyAll(BorderSide(color: cs.outline)),
    );
    final letra = Text(texto, style: const TextStyle(fontSize: 22), textAlign: TextAlign.center);
    return elegido
        ? FilledButton(key: clave, style: estilo, onPressed: onTap, child: letra)
        : OutlinedButton(key: clave, style: estilo, onPressed: onTap, child: letra);
  }
}

