# 16 · Producto, Repasar precios y Llegó mercadería

Pantallas en `lib/ui/producto.dart`, `lib/ui/repaso.dart` y `lib/ui/mercaderia.dart`. La lista sigue en `lib/ui/productos.dart` y abre `PantallaProducto`. Inicio puede abrir `PantallaProductos`, `PantallaRepaso` y `PantallaMercaderia` sin argumentos.

No corrí `flutter test` ni `flutter analyze`: el encargo lo deja en Operaciones.

## Qué hace cada una

- **Producto.** Cámara o galería, nombre, estante, favorito. − 0,50 y + 0,50 solo mueven el número (mínimo Bs 0,50). «Guardar Bs X» escribe una fila. Si el número no cambió, el botón dice «Este precio está bien» y llama a `confirmarPrecio`.
- **Guía.** «Te costó» si hay precio de compra. «En supermercado / mercado / barrio» con el mes si la referencia trae fecha. Sin dato, no está la línea. El precio de venta no se copia de la guía.
- **Repaso.** «Sí, está bien» confirma el mismo monto a nombre de la abuela. «Ya no lo vendo» pasa a Inactivo y deja «Deshacer» (vuelve al estado anterior). «Después» no escribe y manda el producto al final de esta sesión. Salir y volver otro día lo vuelve a ofrecer, porque sigue sin confirmar.
- **Contar.** Pregunta cuántos hay y anota un conteo. No es una compra.
- **Llegaron más / Llegó mercadería.** Pregunta cuántos y «¿Cuánto pagaste?», con «No sé». Con monto: una compra, y el aviso dice que salió de la caja. «No sé» y ya contado: conteo nuevo = lo que había + lo que llegó. «No sé» y sin contar: pregunta el total; si no lo escriben, no anota nada. Desde Inicio se puede buscar el producto o anotar solo el total.

## Lo que falta en lo de Claude

- **Mes de «Te costó».** `precioActual` y `historialPrecios` devuelven solo centavos, no la fecha. La línea muestra el monto. No inventé el mes. Las referencias sí traen `fecha`, y ahí el mes se muestra.
- **`TecladoGrande`.** La tecla «⌫ Borrar» está a 32 px y no entra en 360 px (menos al 130 %). El monto de estas pantallas usa `TecladoMonto` en `mercaderia.dart`, con las mismas reglas y las teclas `tecla_1`, `tecla_borrar` y la coma, y la palabra «Borrar» a 18 px.
- **`test/ui/productos_test.dart`.** Sigue la ficha vieja: «Precio: Bs …», «Cambiar precio», «Cambiar estado», «Conté» y «Stock: sin contar». No estaba en la lista de archivos que podía tocar. «Buscar» debería seguir pasando. Los otros cuatro de esa ficha van a fallar hasta que Operaciones los actualice.
- **Letra Atkinson y `tema.dart`.** No los puedo tocar. El texto usa el tema que ya está, con mínimo 18 y botones de 60.
- **El dibujo «Llegó mercadería» de `diseno/beta-2.html` es la beta 3** (QR, nota, deuda). Esta pantalla sigue el encargo escrito: buscar un producto o anotar solo el total pagado.
