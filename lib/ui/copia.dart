import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../datos/excel_mes.dart';
import '../datos/respaldo.dart';
import 'piezas/ayuda.dart';
import 'piezas/avisos.dart';
import 'piezas/estilo.dart';
import 'proveedores.dart';

// La parte de abajo de Inicio (copia y Excel) y lo que se hace solo al abrir la app.

/// Abre «compartir» de Android. Devuelve true solo si de verdad eligió a dónde mandarlo.
final compartirProvider = Provider<Future<bool> Function(File, String)>(
  (ref) => (archivo, texto) async {
    final r = await SharePlus.instance.share(
      ShareParams(files: [XFile(archivo.path)], text: texto),
    );
    return r.status == ShareResultStatus.success;
  },
);

/// El selector de archivos de Android (WhatsApp, Drive, Descargas). NULL = no eligió nada.
/// Sin filtro de tipo: WhatsApp no siempre dice de qué tipo es; se comprueba al abrirlo.
final elegirArchivoProvider = Provider<Future<File?> Function()>(
  (ref) => () async {
    final x = await openFile();
    return x == null ? null : File(x.path);
  },
);

/// Cuándo se mandó la última copia (ms). NULL = nunca.
final ultimaCopiaProvider = FutureProvider<int?>(
  (ref) => ultimaCopiaMandada(ref.watch(baseDatosProvider)),
  retry: (_, _) => null,
);

/// Lo que se hace solo al abrir: la copia del día y el Excel del mes que terminó.
/// Nada espera por esto y, si falla, la app sigue igual.
Future<void> tareasAlAbrir(WidgetRef ref) async {
  try {
    final db = ref.read(baseDatosProvider);
    final est = ref.read(estadisticasProvider);
    final ahora = ref.read(relojProvider)();
    final carpeta = await ref.read(carpetaRespaldosProvider.future);
    try {
      await copiaAutomatica(
        db,
        carpeta,
        ahora: DateTime.fromMillisecondsSinceEpoch(ahora),
      );
    } catch (_) {
      // Sin espacio: se prueba de nuevo la próxima vez.
    }
    await excelDelMesTerminado(est, carpeta, ahora);
  } catch (_) {
    // Se prueba de nuevo la próxima vez.
  }
}

void _avisar(BuildContext context, String texto) {
  avisar(context, texto, tipo: TipoAviso.error);
}

final estiloContorno = OutlinedButton.styleFrom(
  foregroundColor: Estilo.azul,
  backgroundColor: Colors.white,
  minimumSize: const Size.fromHeight(Estilo.botonAlto),
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  side: const BorderSide(color: Estilo.azul, width: 2),
  textStyle: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);

/// «Guardar copia»: arma la copia con fotos y abre «compartir».
class BotonGuardarCopia extends ConsumerStatefulWidget {
  const BotonGuardarCopia({super.key});

  @override
  ConsumerState<BotonGuardarCopia> createState() => _BotonGuardarCopiaState();
}

class _BotonGuardarCopiaState extends ConsumerState<BotonGuardarCopia> {
  var _ocupado = false;

  Future<void> _guardar() async {
    final db = ref.read(baseDatosProvider);
    final ahora = ref.read(relojProvider);
    final compartir = ref.read(compartirProvider);
    setState(() => _ocupado = true);
    try {
      final carpeta = await ref.read(carpetaRespaldosProvider.future);
      final copia = await exportarCopia(
        db,
        carpeta,
        ahora: DateTime.fromMillisecondsSinceEpoch(ahora()),
      );
      if (await compartir(copia, 'Copia de la tienda')) {
        await marcarCopiaMandada(db, ahora());
        if (mounted) ref.invalidate(ultimaCopiaProvider);
      }
    } on CopiaFallo catch (e) {
      if (mounted) _avisar(context, e.mensaje);
    } catch (_) {
      if (mounted) _avisar(context, 'No se pudo mandar la copia. Probá de nuevo.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Align(
        alignment: Alignment.centerRight,
        child: BotonAyuda(Ayuda.guardarCopia),
      ),
      OutlinedButton(
        key: const Key('ir_guardar'),
        style: estiloContorno.copyWith(
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ),
        onPressed: _ocupado ? null : _guardar,
        child: Text(
          _ocupado ? 'Haciendo la copia…' : 'Guardar copia',
          textAlign: TextAlign.center,
        ),
      ),
    ],
  );
}

/// Hace cuántos días se mandó una copia afuera. Pasados 7, en rojo.
class AvisoUltimaCopia extends ConsumerWidget {
  const AvisoUltimaCopia({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ultima = ref.watch(ultimaCopiaProvider);
    if (!ultima.hasValue) return const SizedBox.shrink();
    final ms = ultima.value;
    final dias = ms == null ? null : diasDesde(ms, ref.watch(relojProvider)());
    final atrasada = dias == null || dias > 7;
    final texto = switch (dias) {
      null => 'Todavía no mandaste ninguna copia',
      0 => 'Última copia mandada: hoy',
      1 => 'Última copia mandada: ayer',
      _ => 'Última copia mandada: hace $dias días',
    };
    return Row(
      key: atrasada ? const Key('copia_atrasada') : null,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (atrasada) ...[
          const Icon(Icons.warning_amber, color: Estilo.deuda, size: 28),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: atrasada ? FontWeight.w800 : FontWeight.w400,
              color: atrasada ? Estilo.deuda : Estilo.textoOscuro,
            ),
          ),
        ),
      ],
    );
  }
}

const _meses = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio', //
  'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];

/// «Excel del mes»: elige el mes, lo arma y abre «compartir».
class BotonExcelDelMes extends ConsumerStatefulWidget {
  const BotonExcelDelMes({super.key});

  @override
  ConsumerState<BotonExcelDelMes> createState() => _BotonExcelDelMesState();
}

class _BotonExcelDelMesState extends ConsumerState<BotonExcelDelMes> {
  var _ocupado = false;

  Future<void> _excel() async {
    final est = ref.read(estadisticasProvider);
    final ahora = ref.read(relojProvider)();
    final compartir = ref.read(compartirProvider);
    try {
      final meses = await mesesConAnotaciones(est, ahora);
      if (!mounted) return;
      final hoy = DateTime.fromMillisecondsSinceEpoch(ahora);
      final mes = await showDialog<DateTime>(
        context: context,
        builder: (ctx) => SimpleDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          title: const Text('¿De qué mes?', style: TextStyle(height: 1.15)),
          children: [
            for (final m in meses)
              SimpleDialogOption(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                onPressed: () => Navigator.pop(ctx, m),
                child: Text(
                  '${_meses[m.month - 1]} ${m.year}'
                  '${m == DateTime(hoy.year, hoy.month) ? ' (este mes)' : ''}',
                  style: const TextStyle(fontSize: 22),
                ),
              ),
          ],
        ),
      );
      if (mes == null || !mounted) return;
      setState(() => _ocupado = true);
      final carpeta = await ref.read(carpetaRespaldosProvider.future);
      final archivo = await guardarExcelMes(est, carpeta, mes.year, mes.month);
      await compartir(archivo, 'Excel de ${_meses[mes.month - 1]} ${mes.year}');
    } catch (_) {
      if (mounted) _avisar(context, 'No se pudo hacer el Excel. Probá de nuevo.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => OutlinedButton(
    key: const Key('ir_excel'),
    style: estiloContorno,
    onPressed: _ocupado ? null : _excel,
    child: Text(
      _ocupado ? 'Armando el Excel…' : 'Excel del mes',
      textAlign: TextAlign.center,
    ),
  );
}
