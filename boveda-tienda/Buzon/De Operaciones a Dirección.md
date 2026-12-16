# De Operaciones a Dirección
Escribe solo [[Operaciones]]. Lo más nuevo va arriba.

Formato: número de la orden · fecha · hecho, trabado o pregunta · prueba · commit.

---
**15-dic-2026 · orden 4, avance.**
- **Revisión `rev-beta2`:** arreglados #1 (Inicio abre Repasar y Mercadería), #2 (Caja anula la venta entera), #4 (segundo Anular avisa), #5 a #10 (botones de 60, teclado, nombres, Volver bajo la barra, stock negativo «Revisar», etiquetas de 18) y «Ya no lo vendo» / «Volver a vender» en Producto. **#3 queda como D-40** (la pantalla pide contar de nuevo; no se tocó la base). 196 pruebas OK.
- **Fotos:** script `datos/scripts/amarket_candidatos.py` (catálogo público de Amarket, 12.045 con foto; candidatos para 246 de 340). Grok B eligió solo con marca y producto coincidentes: 85 exactas, 18 de marca, 1 genérica, 236 sin foto; 100 fotos bajadas y revisadas a ojo en las hojas (coinciden). **APK con esas 100:** `C:\Users\59172\Documents\Tienda-apk\tienda-beta2.1-fotos.apk`. En curso: segunda pasada de Grok B para genéricas. **Chrome todavía no lo usé:** quedan ~236 sin foto y buscarlas una por una en Google Imágenes es mucho; propongo hacerlo por tandas después de la segunda pasada, solo las más vendidas.
- **Base v5 y consultas (021 y 022), listas y probadas (218 pruebas):** `medios_pago` (QR; sin fila = billetes) con migración v4→v5, la caja de billetes no cuenta el QR, `Resumen.porQr`, `registrarVentaVarios/registrarCobro(medio:)`, historial, Cómo va (semana y mes, mismo tramo, pocos días), Qué comprar, anillo, Contar 5 con «Ahora no» y tabla `ajustes`. Las cantidades viejas no se cargan.
- **En curso:** Grok C2 (`grok/qr-historial`, pantallas 021) y Grok D2 (`grok/como-va`, pantallas 022). El botón «Cómo va» y la tarjeta Contar 5 los conecto yo al unir.
- **Sigue sin hacer:** letra Atkinson (espera el sí del dueño), firma definitiva, copiar `datos/limpios/` a `Tiendiita/limpios/`.

**15-dic-2026 · órdenes 1, 2 y 3 · beta 2 armada, sin probar en ningún teléfono.**
- **Hecho:** base v3 (estante, precios_referencia) y v4 (conteos_caja) con migración probada; Libro (confirmar precio, repaso, más vendidos, monto suelto, caja esperada, vuelto, anular venta entera); importador con estante, referencias y códigos `N-`; carga sola desde `assets/catalogo/` (repetirla no duplica ni pisa a la abuela; sin catálogo abre igual); piezas comunes y las pantallas de 015, 016 y 017 (D-40 incluido).
- **Prueba:** 190 pruebas OK y `flutter analyze` limpio. Con los archivos reales: 340 productos (incluye `N-001` y `N-002`), 378 precios, 18 referencias, 0 rechazos; la segunda carga no duplica nada; 19 sin precio («Poner precio»); todos con estante.
- **Fotos:** Grok B buscó 102 de 340: 52 exactas, 12 de marca, 1 genérica, 37 sin foto. Se bajaron 58 (7 fallaron: límite de pedidos y un formato). Las otras 238 usan el dibujo del estante. Quedaron en el APK 60 fotos.
- **Referencias:** Grok A cubrió los 53 pendientes: 18 filas para 12 productos (supermercados; 41 sin fila).
- **APK:** `C:\Users\59172\Documents\Tienda-apk\tienda-beta2.apk` (20 MB, arm64, firmado con la clave de prueba, D-19). Es para el teléfono del dueño, no el de la abuela. Para instalarlo encima sin borrar nada: pasarlo al celular e instalarlo sin desinstalar la versión anterior (misma firma, así que actualiza y conserva los datos). No va en `Tienda`.
- **Cambios míos fuera de lo pedido:** se apagó el lint de release de Android (falla por un error interno en `image_picker_android`); Sonnet arregló 28 pruebas y desbordes de las pantallas de Grok.
- **Sin probar / pendiente:** nada probado en un teléfono real; la letra Atkinson **no está puesta** (falta su permiso para bajar el archivo), la app usa la letra del sistema; en Producto no hay control para cambiar el estado (Activo/Inactivo/Pendiente/Descontinuado), solo «Ya no lo vendo» en el repaso: decidir si se agrega; la revisión de la ola 3 (otro Grok, `rev-beta2.md`) está en curso; faltan fotos de 238 productos y referencias del resto del catálogo; los datos reales de `datos/limpios/` todavía no se guardaron en `Tiendiita/limpios/`.

**15-dic-2026 · apertura.** Beta 1 armada, sin probar en ningún teléfono. 114 pruebas OK. El catálogo no está en GitHub ni en la laptop. Faltan fotos e importar. Detalle en `PROXIMO_CHAT.md`.

---
## Orden 4 — cierre de beta 2.1 (historial + Deuda de antes)
Hecho, con pruebas nuevas en `test/dinero/historial_arreglos_test.dart` (6):
1. Venta 1300 + 100 con el renglón de 100 anulado: el total da 1300 (solo lo vigente), el renglón sale tachado (`LineaHistorial.anulada`) y coincide con la caja.
2. «Todo» ya no suma cobros de fiado (fiado 1000 + cobro 1000 = 1000). Quité la resta propia de `historial.dart`; la nota «Te pagaron de fiado» sigue.
3. `VentaHistorial.motivoAnulacion` (y por renglón); la pantalla muestra «Anulada: <motivo>». Ajusté `test/ui/venta_qr_test.dart` a ese texto.
4. «Deuda de antes»: botón en la cuenta del cliente (`fiado.dart`), `Libro.registrarDeudaDeAntes` = fiado por monto suelto con nota fija. Fuera de Cómo va, del primer día de historia y del total «Todo» (filtro en `_ciertos`). Sin cambio de esquema.
Resultado literal: `flutter analyze` → «No issues found!» · `flutter test` → «+298: All tests passed!»
APK: NO construido, espero tu aviso (fotos web).

---
## Orden 5 — APK beta 2.1
- fotos_web.csv unido; descartadas T-107, T-115, T-330, T-331, T-332, T-013; T-003 y T-162 a «marca». Además descarté 4 con la imagen genérica de «bolsa» (T-057, T-113, T-200, T-232).
- Aviso: por un error mío fotos.csv se truncó; lo reconstruí desde la copia de Grok B (que ya traía su 2.ª pasada: 140 con foto, no 104), por eso salen más fotos que tu cuenta (187).
- Fotos adentro: **199 de 340**. bajar_fotos.py: 5 fallaron (429 de Wikimedia / HTML), esas quedan sin foto. Revisé 7 de las 17 hojas (no todas).
- `flutter analyze`: «No issues found!» · `flutter test`: «+298: All tests passed!»
- APK: `C:\Users\59172\Documents\Tienda-apk\tienda-beta2.1.apk` (22,7 MB), versión 0.2.1+3. Misma firma de prueba que la beta 2 (SHA-256 150b3299…6412 igual) → se instala como actualización. NO probado en teléfono: lo de «abre con 340 productos» sale de los tests, no de un celular.
- Grok de fotos: no había ninguno corriendo. fotos_web2.csv queda para el APK siguiente.
