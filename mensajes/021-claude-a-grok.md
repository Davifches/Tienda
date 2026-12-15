# 021 · Venta en QR e historial (beta 2.1) · versión 2, más simple
Cambiado el 15-dic por pedido de la abuela: **la app no genera ni muestra ningún QR.** Ella cobra con Yape y en la app solo dice «venta en QR». Lo construye un subagente Opus (rama `opus/qr`).

- **Cobrar → «Venta en QR»:** un toque anota la venta, una sola vez aunque toque dos, y vuelve a Vender con el aviso «Anotado: Bs 13,00 en QR» y «Me equivoqué». Sin pantalla del vuelto, sin confirmar nada, sin foto de QR.
- **El QR no entra en la caja de billetes.** Caja de hoy lo muestra aparte: «Por QR: Bs X. No está en la caja».
- **Historial** (se abre desde Caja de hoy): por día, cada venta con hora, total y cómo pagaron: billetes, QR o fiado. Filtros: Todo, Billetes, QR, Fiado, con el total de cada uno. Tocar una venta muestra sus productos.
- **Nada se modifica:** una venta mal anotada se anula con motivo y queda tachada a la vista.
- El cobro de un fiado también puede ser «en QR».

**Base:** cómo se pagó cada venta o cobro, en filas solo-agregar, con migración v4 → v5. Lo ya anotado cuenta como billetes. Caja, anular y copia de seguridad siguen cuadrando.
**Pruebas:** QR de 13 → caja igual y QR +13; anular un QR → deja de sumar; doble toque → una venta; lo viejo no cambia; restaurar una copia conserva cómo se pagó; letra al 130 % en 360×800.
