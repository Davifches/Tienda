import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'fiado_piezas.dart';
import 'proveedores.dart';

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

  void _avisar(String t) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(t, style: const TextStyle(fontSize: 20))));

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
      final misma = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Ya está ${c.nombre}', style: const TextStyle(fontSize: 24)),
          content: const Text('¿Es la misma persona?', style: TextStyle(fontSize: 22)),
          actions: [
            TextButton(
              key: const Key('es_otra'),
              style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('No, es otra persona', style: TextStyle(fontSize: 20)),
            ),
            FilledButton(
              key: const Key('es_la_misma'),
              style: FilledButton.styleFrom(minimumSize: const Size(60, 60)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sí, es la misma', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      );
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
          SizedBox(
            height: 72,
            child: FilledButton.icon(
              key: const Key('persona_nueva'),
              onPressed: _elegirNombreNuevo,
              icon: const Icon(Icons.person_add, size: 32),
              label: Text(
                'Es una persona nueva: ${_buscar.text.trim()}',
                style: const TextStyle(fontSize: 22),
              ),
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
    final libro = ref.read(libroProvider);
    final p = await showDialog<ProductoVista>(
      context: context,
      builder: (ctx) => _ElegirProducto(libro: libro),
    );
    if (p == null || !mounted) return;
    final ya = _productos.keys.where((k) => k.id == p.id).firstOrNull ?? p;
    setState(() => _productos[ya] = (_productos[ya] ?? 0) + 1);
  }

  Widget _pasoCuanto() {
    final total = _conProductos ? _totalProductos : (_montoSuelto ?? 0);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Fiado de $_nombre', style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 4),
        const Text(
          'Si es del cuaderno viejo, alcanza con anotar cuánto debe.',
          style: TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _Opcion(
                clave: const Key('modo_monto'),
                texto: 'Solo cuánto debe',
                elegido: !_conProductos,
                onTap: () => setState(() => _conProductos = false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Opcion(
                clave: const Key('modo_productos'),
                texto: 'Elegir productos',
                elegido: _conProductos,
                onTap: () => setState(() => _conProductos = true),
              ),
            ),
          ],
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
                        '${e.key.nombre}\n${textoDesdeCentavos(montoLinea(e.key.precioVenta ?? 0, e.value))}',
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
          SizedBox(
            height: 64,
            child: OutlinedButton.icon(
              key: const Key('agregar_producto'),
              onPressed: _agregarProducto,
              icon: const Icon(Icons.add, size: 32),
              label: const Text('Agregar un producto', style: TextStyle(fontSize: 22)),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text('Total: ${textoDesdeCentavos(total)}', style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 16),
        SizedBox(
          height: 72,
          child: FilledButton(
            key: const Key('siguiente_cuanto'),
            onPressed: total > 0 ? () => setState(() => _paso = 2) : null,
            child: const Text('Siguiente', style: TextStyle(fontSize: 26)),
          ),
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
        SizedBox(
          height: 80,
          child: FilledButton.icon(
            key: const Key('guardar_fiado'),
            onPressed: _guardando || (_dia == _Dia.otro && _otroDia == null)
                ? null
                : _guardar,
            icon: const Icon(Icons.check, size: 36),
            label: const Text('Guardar', style: TextStyle(fontSize: 28)),
          ),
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
      final cantidades = _conProductos
          ? {for (final e in _productos.entries) e.key.id: e.value}
          : <String, int>{};
      await libro.db.transaction(() async {
        final cuenta = _persona?.id ?? await libro.crearCuenta(_nombreNuevo!);
        await libro.registrarFiado(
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
      _ultimoGuardado = '$_nombre · ${textoDesdeCentavos(_conProductos ? _totalProductos : (monto ?? 0))}';
      setState(() => _paso = 3);
    } on ReglaRota catch (e) {
      _avisar(e.mensaje);
    } catch (_) {
      _avisar('No se anotó. Probá otra vez.');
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
            height: 80,
            child: FilledButton(
              key: const Key('anotar_otro'),
              onPressed: _otroMas,
              child: const Text('Anotar otro', style: TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: OutlinedButton(
              key: const Key('listo_fiado'),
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
          title: const Text('Anotar un fiado'),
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
    return SizedBox(
      height: 72,
      child: elegido
          ? FilledButton(
              key: clave,
              onPressed: onTap,
              child: Text(texto, style: const TextStyle(fontSize: 22), textAlign: TextAlign.center),
            )
          : OutlinedButton(
              key: clave,
              style: OutlinedButton.styleFrom(side: BorderSide(color: cs.outline)),
              onPressed: onTap,
              child: Text(texto, style: const TextStyle(fontSize: 22), textAlign: TextAlign.center),
            ),
    );
  }
}

/// Lista para buscar y elegir un producto con precio.
class _ElegirProducto extends StatefulWidget {
  const _ElegirProducto({required this.libro});
  final Libro libro;

  @override
  State<_ElegirProducto> createState() => _ElegirProductoState();
}

class _ElegirProductoState extends State<_ElegirProducto> {
  final _ctrl = TextEditingController();
  List<ProductoVista> _lista = [];

  @override
  void initState() {
    super.initState();
    _buscar('');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _buscar(String t) async {
    final r = await widget.libro.buscarProductos(
      t,
      estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
    );
    if (mounted) {
      setState(() => _lista = [
        for (final p in r)
          if (p.precioVenta != null && p.codigoOrigen != codigoVarios) p,
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              key: const Key('buscar_producto'),
              controller: _ctrl,
              autofocus: true,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                labelText: 'Buscar producto',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _buscar,
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final p in _lista)
                    ListTile(
                      key: Key('producto_${p.id}'),
                      title: Text(p.nombre, style: const TextStyle(fontSize: 20)),
                      trailing: Text(
                        textoDesdeCentavos(p.precioVenta!),
                        style: const TextStyle(fontSize: 20),
                      ),
                      onTap: () => Navigator.pop(context, p),
                    ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }
}
