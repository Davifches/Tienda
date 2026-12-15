# De Operaciones a Dirección
Escribe solo [[Operaciones]]. Lo más nuevo va arriba.

Formato: número de la orden · fecha · hecho, trabado o pregunta · prueba · commit.

---
**15-dic-2026 · órdenes 1, 2 y 3 · beta 2 armada, sin probar en ningún teléfono.**
- **Hecho:** base v3 (estante, precios_referencia) y v4 (conteos_caja) con migración probada; Libro (confirmar precio, repaso, más vendidos, monto suelto, caja esperada, vuelto, anular venta entera); importador con estante, referencias y códigos `N-`; carga sola desde `assets/catalogo/` (repetirla no duplica ni pisa a la abuela; sin catálogo abre igual); piezas comunes y las pantallas de 015, 016 y 017 (D-40 incluido).
- **Prueba:** 190 pruebas OK y `flutter analyze` limpio. Con los archivos reales: 340 productos (incluye `N-001` y `N-002`), 378 precios, 18 referencias, 0 rechazos; la segunda carga no duplica nada; 19 sin precio («Poner precio»); todos con estante.
- **Fotos:** Grok B buscó 102 de 340: 52 exactas, 12 de marca, 1 genérica, 37 sin foto. Se bajaron 58 (7 fallaron: límite de pedidos y un formato). Las otras 238 usan el dibujo del estante. Quedaron en el APK 60 fotos.
- **Referencias:** Grok A cubrió los 53 pendientes: 18 filas para 12 productos (supermercados; 41 sin fila).
- **APK:** `C:\Users\59172\Documents\Tienda-apk\tienda-beta2.apk` (20 MB, arm64, firmado con la clave de prueba, D-19). Es para el teléfono del dueño, no el de la abuela. Para instalarlo encima sin borrar nada: pasarlo al celular e instalarlo sin desinstalar la versión anterior (misma firma, así que actualiza y conserva los datos). No va en `Tienda`.
- **Cambios míos fuera de lo pedido:** se apagó el lint de release de Android (falla por un error interno en `image_picker_android`); Sonnet arregló 28 pruebas y desbordes de las pantallas de Grok.
- **Sin probar / pendiente:** nada probado en un teléfono real; la letra Atkinson **no está puesta** (falta su permiso para bajar el archivo), la app usa la letra del sistema; en Producto no hay control para cambiar el estado (Activo/Inactivo/Pendiente/Descontinuado), solo «Ya no lo vendo» en el repaso: decidir si se agrega; la revisión de la ola 3 (otro Grok, `rev-beta2.md`) está en curso; faltan fotos de 238 productos y referencias del resto del catálogo; los datos reales de `datos/limpios/` todavía no se guardaron en `Tiendiita/limpios/`.

**15-dic-2026 · apertura.** Beta 1 armada, sin probar en ningún teléfono. 114 pruebas OK. El catálogo no está en GitHub ni en la laptop. Faltan fotos e importar. Detalle en `PROXIMO_CHAT.md`.
