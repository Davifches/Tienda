import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'piezas/nombre_visible.dart';
import 'piezas/estilo.dart';

/// Piezas chicas que comparten las pantallas de fiado.

String dos(int n) => n.toString().padLeft(2, '0');

/// «15/12/2026».
String fechaCorta(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${dos(d.day)}/${dos(d.month)}/${d.year}';
}

/// Pregunta antes de perder lo que se escribió. true = salir igual.
Future<bool> confirmarSalir(BuildContext context) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('¿Salir sin guardar?', style: TextStyle(fontSize: 24)),
      content: const Text(
        'Lo que escribiste se va a perder.',
        style: TextStyle(fontSize: 20),
      ),
      actions: [
        TextButton(
          key: const Key('seguir_aca'),
          style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('No, seguir acá', style: TextStyle(fontSize: 20)),
        ),
        FilledButton(
          key: const Key('salir_igual'),
          style: FilledButton.styleFrom(minimumSize: const Size(60, 60)),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Salir', style: TextStyle(fontSize: 20)),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Pide el motivo para anular (obligatorio). Devuelve null si se arrepiente.
Future<String?> pedirMotivoAnular(
  BuildContext context, {
  required String titulo,
  String? aviso,
}) {
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(titulo, style: const TextStyle(fontSize: 24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (aviso != null) ...[
              Text(aviso, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 12),
            ],
            const Text(
              'No se borra: queda anotado como anulado, con tu motivo.',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('motivo'),
              controller: ctrl,
              autofocus: true,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                labelText: '¿Por qué lo deshacés?',
                floatingLabelStyle: TextStyle(fontSize: 18),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('No anular', style: TextStyle(fontSize: 20)),
          ),
          FilledButton(
            key: const Key('confirmar_anular'),
            style: FilledButton.styleFrom(minimumSize: const Size(60, 60)),
            onPressed: ctrl.text.trim().isEmpty
                ? null
                : () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Anular', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    ),
  );
}

/// Lo que se le dice a la abuela cuando algo falla y no es una regla de negocio: nada técnico.
const avisoNoPudeLeer = 'No pude leer esto. Cerrá la pantalla y abrila de nuevo.';

/// Qué hacer con un pago ya anotado cuando se anula el fiado que pagaba.
typedef SalidaAnularPagado = ({String motivo, bool devolver});

/// Anular un fiado que ya tiene pagos: pregunta antes, en palabras simples.
/// «Le devolví la plata» anula también el pago; «Queda a su favor» lo deja y se descuenta de lo que debe.
/// Si el pago cubría también otros fiados, solo se ofrece «Queda a su favor». NULL = se arrepintió.
Future<SalidaAnularPagado?> pedirAnularFiadoPagado(
  BuildContext context, {
  required String nombre,
  required int pagadoCentavos,
  required bool cubreOtros,
  String? aviso,
}) {
  final ctrl = TextEditingController();
  return showDialog<SalidaAnularPagado>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final hayMotivo = ctrl.text.trim().isNotEmpty;
        return AlertDialog(
          title: Text(
            '$nombre ya pagó ${textoDesdeCentavos(pagadoCentavos)} de esto',
            key: const Key('ya_pago'),
            style: const TextStyle(fontSize: 24),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (aviso != null) ...[
                  Text(aviso, style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 12),
                ],
                Text(
                  cubreOtros
                      ? 'Ese pago también servía para otros fiados, así que no se puede anular entero. '
                            'Si anulás este fiado, el pago queda a favor de $nombre: se descuenta de lo que debe.'
                      : 'Si le devolviste la plata, tocá «Le devolví la plata». '
                            'Si no, tocá «Queda a su favor»: el pago se queda y se descuenta de lo que debe.',
                  key: const Key('explica_pagado'),
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('motivo'),
                  controller: ctrl,
                  autofocus: true,
                  style: const TextStyle(fontSize: 22),
                  decoration: const InputDecoration(
                    labelText: '¿Por qué lo deshacés?',
                    floatingLabelStyle: TextStyle(fontSize: 18),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 4),
                const Text(
                  'No se borra: queda anotado como anulado, con tu motivo.',
                  style: TextStyle(fontSize: 18),
                ),
              ],
            ),
          ),
          actionsOverflowDirection: VerticalDirection.down,
          actionsOverflowButtonSpacing: 8,
          actions: [
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(60, 60)),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('No anular', style: TextStyle(fontSize: 20)),
            ),
            if (!cubreOtros)
              FilledButton(
                key: const Key('devolvi_plata'),
                style: FilledButton.styleFrom(minimumSize: const Size(60, 60)),
                onPressed: hayMotivo
                    ? () => Navigator.pop(ctx, (motivo: ctrl.text.trim(), devolver: true))
                    : null,
                child: const Text('Le devolví la plata', style: TextStyle(fontSize: 20)),
              ),
            OutlinedButton(
              key: const Key('queda_a_favor'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(60, 60)),
              onPressed: hayMotivo
                  ? () => Navigator.pop(ctx, (motivo: ctrl.text.trim(), devolver: false))
                  : null,
              child: const Text('Queda a su favor', style: TextStyle(fontSize: 20)),
            ),
          ],
        );
      },
    ),
  );
}

const _coloresPersona = <Color>[
  Color(0xFF1F2A7A),
  Color(0xFF0B6B3C),
  Color(0xFF4A148C),
  Color(0xFF004D40),
  Color(0xFF0D47A1),
  Color(0xFF3E2723),
  Color(0xFF263238),
  Color(0xFF1B5E20),
];

/// Mismo nombre, mismo color. Blanco sobre estos fondos pasa el contraste.
Color colorDeNombre(String nombre) {
  var h = 0;
  for (final c in nombre.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return _coloresPersona[h % _coloresPersona.length];
}

String inicialDe(String nombre) {
  final t = nombre.trim();
  if (t.isEmpty) return '?';
  return t[0].toUpperCase();
}

/// Círculo con la inicial, como un contacto.
class InicialPersona extends StatelessWidget {
  const InicialPersona({super.key, required this.nombre});
  final String nombre;

  @override
  Widget build(BuildContext context) {
    final lado = altoConLetra(context, 52);
    return ExcludeSemantics(
      child: SizedBox(
        width: lado,
        height: lado,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorDeNombre(nombre),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: FittedBox(
              child: Text(
                inicialDe(nombre),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «Ya está Ana. ¿Es la misma persona?». true = la misma, false = otra, null = cerró.
Future<bool?> preguntarSiEsLaMisma(BuildContext context, String nombre) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Ya está $nombre', style: const TextStyle(fontSize: 24)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('¿Es la misma persona?', style: TextStyle(fontSize: 22)),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('es_la_misma'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(
                'Sí, es la misma',
                style: TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('es_otra'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(60)),
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(
                'No, es otra persona',
                style: TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Buscar un producto con precio. Null si cancela.
Future<ProductoVista?> elegirProducto(BuildContext context, Libro libro) {
  return showDialog<ProductoVista>(
    context: context,
    builder: (ctx) => _ElegirProducto(libro: libro),
  );
}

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
                      title: Text(nombreVisible(p.nombre), style: const TextStyle(fontSize: 20)),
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
