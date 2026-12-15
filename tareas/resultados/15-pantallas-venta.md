# 015 y 017 · Pantallas de venta, cobrar y caja

Hecho en `grok/pantallas-venta`. No corrí `flutter test` ni `flutter analyze`: el encargo dice que la consola no está y que Operaciones los corre.

## Qué quedó

- Inicio, Vender, Estantes, Monto suelto, Gasté, Cobrar, Vuelto y Caja de hoy, siguiendo `diseno/beta-2.html`.
- Vender abre en «De siempre». Si no hay favoritos ni ventas, muestra los 10 estantes. Buscar usa `libro.buscarProductos` (sin tildes). Cambiar de estante no vacía la venta.
- El precio es `CartelitoPrecio`. «Poner precio» abre `TecladoGrande`.
- El monto suelto se suma a la venta y sirve para Cobrar, Fiado y Para la casa. Fiado y Para la casa no pasan por Cobrar.
- Cobrar muestra solo los billetes de 10, 20, 50, 100 y 200 que alcanzan, más «Otro monto» y «Me dio justo». Menos que el total avisa «Faltan Bs …» y no anota. El billete anota una sola vez. «Me dio justo» vuelve a Vender sin vuelto.
- A la caja entra el total (`registrarVentaVarios`), no el billete. El vuelto sale de `vuelto` y `repartoVuelto`. Si no es exacto, solo el monto.
- «Me equivoqué» llama `anularGrupo` con motivo «Me equivoqué al cobrar» y deja los productos en Vender.
- Caja: si `cajaEsperada()` es null, dice «Contá la plata para empezar» y no muestra 0. Contar escribe un conteo nuevo y dice «Está justo», «Falta Bs X» o «Sobra Bs X», sin otro movimiento. La primera vez (no había con qué comparar) dice «Anotado. La caja empieza con Bs X.» para no tratar el desconocido como 0.
- Anular un movimiento con fecha anterior o igual al último conteo no cambia la caja esperada y abre «Contá la plata de nuevo» con «Contar la plata» y «Ahora no». Si es posterior, no avisa.

## Tests

- `test/ui/venta_test.dart` — 3 toques, quitar con −, buscar «limon» → Limón, monto suelto a fiado, estante que no vacía, poner precio, gasté Luz, 340 con `GridView.builder` y `FotoProducto`, letra 130 % en 360×800.
- `test/ui/cobrar_test.dart` — billetes que alcanzan, un solo anotado aunque haya dos toques, entran 13 y no 20, falta sin anotar, me dio justo, vuelto inexacto, me equivoqué, fiado y para la casa, 130 %.
- `test/ui/caja_test.dart` — sin conteo, desglose, justo/falta/sobra sin movimiento extra, anular antes y después del conteo, 130 %.

## Falta, y no lo toqué porque no es de esta rama

- **`PantallaRepaso` y `PantallaMercaderia` no existen** (las arma Grok D en `lib/ui/repaso.dart` y `lib/ui/mercaderia.dart`). En Inicio los botones están. Al tocar avisan el nombre. Cuando existan, en `lib/ui/inicio.dart` hay que cambiar esas dos llamadas por `ir(const PantallaRepaso())` e `ir(const PantallaMercaderia())`. Productos sí navega a `PantallaProductos()`.
- **Letra Atkinson Hyperlegible Next:** no está en el proyecto. `pubspec.yaml` es de Claude. Las pantallas usan la letra del tema.
- **`TecladoGrande`:** la tecla dice «⌫ Borrar» a 32 px. En 360 dp al 130 % no entra en un tercio de la fila, y la pieza no se puede editar. `TecladoEnPantalla` (`lib/ui/monto.dart`) la achica solo cuando el rótulo medido no cabe. Conviene que la pieza diga solo «⌫».

## Tests viejos que este diseño deja en rojo

No los edité: no están en la lista de archivos.

- `test/app_test.dart` busca el texto «Guardar respaldo». Ahora el botón dice «Guardar copia».
- `test/ui/pantallas_test.dart` espera el Vender anterior: Cobrar anota al toque, el precio es un `TextField` con «Listo», el botón es «Para mí» / `Key('para_mi')` y el aviso «Anotado para vos», y la caja muestra el neto del día en `Key('caja')` aunque nadie haya contado. El flujo nuevo es producto → Cobrar → billete, «Para la casa», teclado grande, y sin conteo la caja no es 0.
- `test/ui/restaurar_test.dart` sigue encontrando `ir_fiado`, `ir_productos` e `ir_restaurar` en Inicio. Restaurar quedó visible debajo de «Guardar copia» para que ese test no se rompa; el dibujo lo mete dentro de Guardar copia.
