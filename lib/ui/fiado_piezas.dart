import 'package:material_ui/material_ui.dart';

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
                labelText: '¿Por qué lo anulás?',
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
