import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// La cámara y la galería del teléfono. En las pruebas se reemplaza.
class Camara {
  const Camara();

  /// Ruta de la foto elegida (achicada), o null si canceló.
  Future<String?> tomar({required bool camara}) async {
    final x = await ImagePicker().pickImage(
      source: camara ? ImageSource.camera : ImageSource.gallery,
      // Achicada: 340 fotos así ocupan unas decenas de MB.
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 60,
    );
    return x?.path;
  }

  /// Android puede cerrar la app con la cámara abierta: la foto se pide al volver.
  Future<String?> recuperar() async {
    try {
      final r = await ImagePicker().retrieveLostData();
      return r.isEmpty ? null : r.file?.path;
    } catch (_) {
      return null; // solo existe en Android
    }
  }
}

final camaraProvider = Provider<Camara>((ref) => const Camara());

/// Códigos de los productos que traen foto dentro de la app.
final catalogoFotosProvider = FutureProvider<Set<String>>((ref) async {
  const carpeta = 'assets/catalogo/fotos/';
  try {
    final manifiesto = await AssetManifest.loadFromAssetBundle(rootBundle);
    return {
      for (final a in manifiesto.listAssets())
        if (a.startsWith(carpeta) && a.endsWith('.webp'))
          a.substring(carpeta.length, a.length - '.webp'.length),
    };
  } catch (_) {
    return const {};
  }
});
