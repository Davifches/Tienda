# 019 · Facturas de compra desde Impuestos (Grok, cuando haya lugar)
**Modelo:** grok-4.7 `high`. **Rama:** `grok/facturas`. Es para la beta 3: no frena la 2.

**Objetivo único:** saber qué datos de una factura boliviana puede traer la app sola, gratis y con permiso.

**Ya se sabe (15-dic, páginas abiertas):**
- El QR lleva `nit` del que vende, `cuf`, `numero` y `t`: https://siatinfo.impuestos.gob.bo/index.php/facturacion-en-linea/algoritmos-utilizados/codigo-respuesta-rapida-qr
- Las compras con NIT aparecen en el Registro de Compras del SIAT: https://impuestos.gob.bo/wp-content/uploads/2025/10/TRIPTICO-RCV-25-.pdf
- Se bajan por mes en Excel o CSV (tutorial de terceros): https://monkeysoft.net/2024/11/01/descargar-el-libro-de-ventas-del-portal-de-impuestos-duplicado/

**Responder, cada punto con link oficial o «no pude confirmar»:**
1. ¿La página que abre el QR muestra fecha, total y productos? ¿Pide sesión o captcha? ¿Sus condiciones permiten que una app la lea?
2. ¿Qué datos se sacan del CUF sin internet, según la documentación del SIN?
3. ¿Qué columnas trae la descarga del Registro de Compras? ¿Trae productos o solo totales?
4. ¿Alguien del Régimen Simplificado entra a ese registro y le pueden facturar con su NIT? ¿Está obligado a dar factura?
5. Lectores de QR y de texto en foto para Flutter, gratis y sin internet: versión, fecha, licencia y tamaño.

No entrar con ninguna cuenta, no saltar captchas, no probar con facturas ajenas.
**Salida:** `tareas/resultados/19-facturas-siat.md`. **Nada más.**
