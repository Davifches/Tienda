// Sacar o elegir una foto, verla en grande y recién ahí guardarla.
// Las fotos quedan en <documentos de la app>/fotos/<id del producto>.jpg
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/libro.dart';
import 'camara.dart';
import 'mercaderia.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'proveedores.dart';

enum _Que { usar, camara, galeria }

/// true = quedó una foto nueva. Cancelar en cualquier paso no cambia nada.
/// [elegir] reemplaza a la cámara en las pruebas y devuelve ya la ruta final.
/// [recuperada] es la foto que sobrevivió a un cierre de la app: se muestra sin abrir la cámara.
Future<bool> cambiarFoto(
  BuildContext context,
  WidgetRef ref,
  String productoId, {
  required bool camara,
  Future<String?> Function(bool camara)? elegir,
  String? recuperada,
}) async {
  final navegador = Navigator.of(context);
  final avisos = ScaffoldMessenger.of(context);
  final fotos = ref.read(fotosProvider);
  final aparato = ref.read(camaraProvider);
  void aviso(String texto) => avisos.showSnackBar(
    SnackBar(content: Text(texto, style: const TextStyle(fontSize: 20))),
  );

  var conCamara = camara;
  var ruta = recuperada;
  while (true) {
    if (ruta == null) {
      try {
        if (elegir != null) {
          ruta = await elegir(conCamara);
        } else {
          await fotos.esperarCamara(productoId);
          ruta = await aparato.tomar(camara: conCamara);
          await fotos.camaraCerrada();
        }
      } catch (_) {
        await fotos.camaraCerrada();
        aviso('No pude abrir la foto.');
        return false;
      }
    }
    if (ruta == null || !navegador.mounted) return false;
    final vista = ruta;
    final que = await navegador.push<_Que>(
      MaterialPageRoute<_Que>(builder: (_) => _VerFoto(vista)),
    );
    if (que == _Que.usar) break;
    if (que == null) return false;
    conCamara = que == _Que.camara;
    ruta = null;
  }

  try {
    var destino = ruta;
    if (elegir == null) {
      final carpeta = await ref.read(carpetaRespaldosProvider.future);
      destino = _guardarArchivo(carpeta, productoId, ruta);
    }
    await fotos.fotoNueva(productoId, destino);
  } on ReglaRota catch (e) {
    aviso(e.mensaje);
    return false;
  } catch (_) {
    aviso('No pude guardar la foto.');
    return false;
  }
  olvidarFotosLeidas();
  return true;
}

/// Primero a un archivo aparte: si falla, la foto anterior sigue entera.
/// Sin esperas (son ~100 KB): así no queda a medias y las pruebas lo pueden correr.
String _guardarArchivo(Directory documentos, String id, String origen) {
  final sep = Platform.pathSeparator;
  final carpeta = Directory('${documentos.path}${sep}fotos')
    ..createSync(recursive: true);
  final destino = '${carpeta.path}$sep$id.jpg';
  final nueva = File(origen).copySync('$destino.nueva');
  nueva.renameSync(destino);
  return destino;
}

/// El archivo se llama igual que antes: hay que soltar la imagen que ya estaba leída.
void olvidarFotosLeidas() {
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  FotoProducto.version++;
}

/// Recupera la foto si Android cerró la app con la cámara abierta.
/// Envuelve algo que esté siempre en Inicio, para que pregunte apenas vuelve.
class RecuperarFoto extends ConsumerStatefulWidget {
  const RecuperarFoto({
    super.key,
    required this.alGuardar,
    required this.child,
  });
  final VoidCallback alGuardar;
  final Widget child;

  @override
  ConsumerState<RecuperarFoto> createState() => _RecuperarFotoState();
}

class _RecuperarFotoState extends ConsumerState<RecuperarFoto> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revisar());
  }

  Future<void> _revisar() async {
    if (!mounted) return;
    try {
      final fotos = ref.read(fotosProvider);
      final id = await fotos.camaraPendiente();
      if (id == null || !mounted) return;
      final ruta = await ref.read(camaraProvider).recuperar();
      await fotos.camaraCerrada();
      if (ruta == null || !mounted) return;
      final guardo = await cambiarFoto(
        context,
        ref,
        id,
        camara: true,
        recuperada: ruta,
      );
      if (guardo && mounted) {
        refrescarTodo(ref);
        widget.alGuardar();
      }
    } catch (_) {
      // Recuperar es un extra: si falla, Inicio sirve igual.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _VerFoto extends ConsumerWidget {
  const _VerFoto(this.ruta);
  final String ruta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alto = MediaQuery.sizeOf(context).height * 0.45;
    Widget boton(String clave, String texto, Color fondo, Color tinta, _Que q) =>
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: FilledButton(
            key: Key(clave),
            style: botonGrande(fondo, tinta),
            onPressed: () => Navigator.of(context).pop(q),
            child: Text(texto, textAlign: TextAlign.center),
          ),
        );
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('¿Se ve bien?'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: alto,
                    child: Image.file(
                      File(ruta),
                      fit: BoxFit.contain,
                      cacheWidth: 1024,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image,
                        size: 96,
                        color: Estilo.azul,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  boton(
                    'usar_foto',
                    'Usar esta foto',
                    Estilo.cobrar,
                    Colors.white,
                    _Que.usar,
                  ),
                  boton(
                    'sacar_otra',
                    'Sacar otra',
                    Estilo.azul,
                    Colors.white,
                    _Que.camara,
                  ),
                  boton(
                    'elegir_otra',
                    'Elegir del celular',
                    Colors.white,
                    Estilo.azul,
                    _Que.galeria,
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
