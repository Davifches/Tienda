import 'package:flutter/services.dart';

import 'base_datos.dart';
import 'importador.dart';

/// Archivos que el APK trae en `assets/catalogo/` (los arma la laptop desde la carpeta privada).
const _archivos = {
  'productos': 'assets/catalogo/productos.csv',
  'precios': 'assets/catalogo/precios_iniciales.csv',
  'referencias': 'assets/catalogo/referencias.csv',
};

/// Carga el catálogo que viene dentro de la app. Se llama cada vez que se abre:
/// - repetirla no duplica nada (los ids salen del contenido) ni pisa lo que cambió la abuela;
/// - una versión nueva del catálogo suma productos nuevos;
/// - si la app no trae catálogo (o falta un archivo), no pasa nada: abre igual con lo que hay.
/// Devuelve el informe, o null si no había catálogo.
Future<InformeImportacion?> cargarCatalogoInicial(
  BaseDatos db, {
  AssetBundle? bundle,
}) async {
  final b = bundle ?? rootBundle;
  Future<String?> leer(String ruta) async {
    try {
      return await b.loadString(ruta);
    } catch (_) {
      return null; // no está en la app
    }
  }

  final productos = await leer(_archivos['productos']!);
  if (productos == null) return null;
  return Importador(db).importar(
    productosCsv: productos,
    preciosCsv: await leer(_archivos['precios']!),
    referenciasCsv: await leer(_archivos['referencias']!),
  );
}
