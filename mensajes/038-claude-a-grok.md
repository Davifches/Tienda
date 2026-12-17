# 038 · Pedidos y mercadería ordenada (Grok, construye)
La abuela pide mercadería y un día llega. Hoy solo puede pasar un producto por vez. Tiene que poder anotar lo que pidió y, cuando llega el camión de Coca-Cola, pasarlo en ese momento. La base está en `lib/datos/pedidos_libro.dart` (leelo entero): `registrarPedido`, `pedidos`, `cancelarPedido`, `registrarLlegada`, `llegadasEntre`, `anularLlegada`.

## 1. «Mercadería» (`PantallaMercaderia`, se abre desde Inicio)
De arriba abajo:
1. **«Estoy esperando»**: una tarjeta por pedido abierto: proveedor (o «Pedido del lunes 14»), para cuándo, los primeros productos con su foto y cuántos. Si la fecha ya pasó: «Tenía que llegar ayer». Botón grande «Llegó».
2. Botón azul **«Llegó mercadería»** (sin pedido antes).
3. Botón **«Anotar un pedido»**.
4. «Solo el total pagado», como hoy (misma `Key`).
5. **«Lo que llegó»**: las últimas llegadas, con fecha, hora, proveedor, cuántos productos y lo pagado; al tocar se ve entera como una factura, y se puede anular con motivo. Las anuladas quedan tachadas.
El buscador de un solo producto que hoy está ahí (con `Key('buscar')` y `mercaderia_<id>`) sigue funcionando más abajo o dentro de «Llegó un solo producto»: no pierdas esa función ni sus pruebas.

## 2. Anotar un pedido (`lib/ui/pedido.dart`, nueva)
Elegir varios productos: reusá `lib/ui/elegir_varios.dart` (tiene buscador, fotos y cantidades). La cantidad se puede dejar sin saber («?»): va NULL. Proveedor opcional, con los nombres ya usados antes para tocar (salen de `pedidos(soloAbiertos: false)` y `llegadasEntre`). Para cuándo: «Mañana», «En unos días», «Elegir el día», «No sé» (NULL). Se aclara: «Un pedido no sale de la caja ni cambia cuánto hay. Eso pasa cuando llega.». Para editar un pedido abierto: «Ya no viene» lo cierra (`cancelarPedido`) con confirmación.

## 3. Llegó (`lib/ui/llego.dart`, nueva)
Como una factura: los productos del pedido ya puestos con sus cantidades, para corregir con − y +, sacar, o agregar otros. Los que tenían «?» piden cuántos. Después «¿Cuánto pagaste?»: «Pagué de la caja» (monto) o «Todavía no pagué» (NULL: no sale nada de la caja). Un resumen antes de guardar: productos, total, qué sale de la caja. Guarda con `registrarLlegada` una sola vez (doble toque no duplica).
Si llegó menos de lo pedido, después de guardar pregunta «Faltaron 2 Coca-Cola. ¿Las seguís esperando?» → «Sí» crea un pedido nuevo con lo que faltó; «No» termina.
Después de guardar, para los productos que nunca se contaron: «De estos no sé cuántos tenés: …» con botón para contarlos (pantalla de contar que ya existe) o «Después». Nunca se inventa un 0.
Volver atrás con algo puesto pregunta antes de perderlo (`confirmarSalir`).

**Tus archivos:** `mercaderia.dart`, `pedido.dart`, `llego.dart`, `elegir_varios.dart` (sin romper Deuda vieja ni Anotar un fiado), y `test/ui/beta25_pedidos_test.dart` (pedido con «?» no mueve caja ni stock; llegó distinto de lo pedido; faltante que se sigue esperando; sin pagar no baja la caja; anular devuelve todo; doble toque). **No toques** `inicio.dart`, `caja_hoy.dart`, `cobrar.dart`, `vender.dart`, `productos.dart`, `historial.dart`.

## Reglas de siempre
- Leé `AGENTS.md`, `lib/ui/piezas/estilo.dart` y `lib/ui/piezas/avisos.dart`. La app trata de «vos», con palabras simples. Botones de 60 o más de alto. Nada se dice solo con color.
- Letra al 200 % en 360×800: nada se corta ni desborda. Todo lo de abajo lleva `SafeArea`.
- Plata en centavos enteros; nunca `double`. No cambies `lib/dinero/`, `lib/datos/` (salvo lo que diga «Tus archivos») ni `test/dinero/`. Si falta algo ahí, decilo en la respuesta.
- Conservá las `Key` que existen: hay pruebas que las usan. Nunca quites una comprobación de plata para que una prueba pase.
- Consola: solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida. Para leer y buscar, tus herramientas; nada de git.
- Base y archivos de verdad van dentro de `tester.runAsync`. El aviso vive en el overlay: `tester.pump(const Duration(seconds: 11))` o `quitarAviso` antes de terminar.
- Terminá con `flutter analyze` limpio y tus pruebas en verde. Respuesta final: máximo 12 líneas, con lo que no pudiste hacer.
