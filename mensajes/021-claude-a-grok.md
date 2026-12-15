# 021 · Cobrar con QR e historial (beta 2.1)
**Pantallas:** `Cobrar` y `Cobrar con QR` en `diseno/beta-2.html`.

- **Ajuste, una vez:** la abuela carga la foto del QR de cobro de su banco. Queda en el celular, no en el repo. Puede cambiarla.
- **Cobrar → «Me paga con QR»:** muestra ese QR grande y el total. El cliente escanea y escribe el monto. La app **no** genera el QR ni habla con el banco.
- **«Sí, me llegó»** anota la venta como QR confirmado. **«Todavía no, anotar igual»** la deja «por confirmar». Sin foto cargada, se puede anotar igual.
- **El QR no entra en la caja de billetes.** Caja de hoy lo muestra aparte: «Por QR: Bs X» y «Sin confirmar: Bs Y».
- **Historial:** todas las ventas con hora, total y cómo pagaron (billetes, QR, fiado). Filtro «QR sin confirmar», con botón «Ya me llegó».
- **Nada se modifica:** una venta mal anotada se anula con motivo y queda a la vista, tachada. Eso deja ver si alguien cambió algo.
- El cobro de un fiado también puede ser por QR.

**Base (Claude):** cómo pagó cada venta o cobro, y su confirmación, en filas nuevas, solo-agregar, con migración. Lo ya anotado cuenta como billetes. Caja, anular y copia de seguridad siguen cuadrando; la foto del QR entra en la copia.
**Pruebas:** QR de 13 → caja igual y QR +13; por confirmar → confirmado una sola vez; anular un QR → deja de sumar; lo viejo no cambia.
