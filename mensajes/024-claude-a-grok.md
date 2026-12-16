# 024 · Arreglar las pantallas (Grok, construye)
**Modelo:** grok-4.7 `high`. **Carpeta:** `Documents/Tienda-grok-revision`. **Rama:** `grok/arreglos-beta23`.

Tu revisión (`tareas/resultados/rev-beta23.md`) era muy buena. Arreglá los hallazgos de pantalla. Otro chat arregla a la vez la plata (1, 2, 3, 4, 5, 8, 9, 11).
El código cambió desde tu revisión: ya están unidas la copia con fotos, el Excel y «Repasar fotos». **Volvé a leer cada archivo antes de tocarlo** y, si algo ya está resuelto, decilo y no lo toques.

## Qué arreglar
- **6** Precio en la ficha del producto: mostrar el precio real de la base, aunque sea Bs 0,20. Además de + y −, poder escribirlo con el teclado de monto (`PantallaEscribirMonto`). El botón Guardar solo aparece si ella cambió el número.
- **7** Restaurar: que el aviso diga que se reemplaza TODO lo anotado después de esa copia (ventas, fiados, caja, precios), no solo «las cuentas». El manejo de fallas ya se rehízo: solo revisá las palabras.
- **10** Llegó mercadería: al volver desde «¿Cuánto pagaste?» se conserva la cantidad. Si el stock es negativo, pedir cuántos hay en total en vez de sumar.
- **12** Contar: no guardar un conteo que ella no hizo. Arranca sin número; puede decir «Sí, hay 8» en un botón aparte que muestre que es el cálculo de la app.
- **13** Vender → Fiado → cliente nuevo: usar `libro.clientesParecidos(nombre)` y preguntar «Ya está Ana Pérez. ¿Es la misma persona?», igual que en `anotar_fiado.dart`. Buscador si hay más de 8 clientes.
- **14** Gasté y los montos de mercadería: «¿Salir sin guardar?» si hay algo escrito. En `venta_guardada.dart`: lo que toque mientras se lee el archivo se SUMA a la venta guardada, no la pisa. Si no se puede guardar en el teléfono, avisar una vez, sin frenar la venta.
- **15** Nada de texto técnico en Productos, Repasar precios y Cobrar. En Cobrar, ante cualquier error, soltar los botones y decir «No se anotó. Probá otra vez.».
- **16** Con letra al 200 % en 360×800 nada se corta en: Inicio, Vender, La cuenta, Cobrar y el teclado de monto. Alturas mínimas en vez de fijas.
- **17** «No se vendió»: que no sea una lista de cientos; solo productos que alguna vez se vendieron. Estados en Productos: «Lo vendo», «Ahora no», «Falta mirar», «Ya no lo traigo» (solo el texto: los valores de la base no cambian). Lista vacía sin buscar: «Todavía no hay productos».

## Archivos tuyos
`lib/ui/`: `producto.dart`, `productos.dart`, `mercaderia.dart`, `gasto.dart`, `contar.dart`, `numeros.dart`, `vender.dart`, `venta_guardada.dart`, `cuenta_venta.dart`, `cobrar.dart`, `restaurar.dart`, `repaso.dart`, `monto.dart`, `inicio.dart`, `piezas/teclado_grande.dart`, `piezas/estilo.dart`; y sus pruebas en `test/ui/` (menos `fiado_test.dart`). Pruebas nuevas en `test/ui/arreglos_beta23_test.dart`: una por arreglo, al menos.
**No toques:** `lib/datos/`, `fiado.dart`, `me_pago.dart`, `anotar_fiado.dart`, `caja_hoy.dart`, `historial.dart`, `comprar.dart`, `copia.dart`, `test/dinero/`, `pubspec.yaml`. Si un arreglo necesita algo de ahí, escribilo en el informe.

No tenés consola: no podés correr pruebas. Escribí código simple, con los mismos estilos y `Key` que ya existen, sin cambiar las `Key` que usan las pruebas. Las pruebas las corre Claude. Si una prueba existente tiene que cambiar, cambiala y explicá por qué.
**Entrega:** los archivos, y `tareas/resultados/24-arreglos-pantallas.md` (corto): por hallazgo, hecho / ya estaba / no hecho, archivos tocados y lo que no pudiste comprobar.
