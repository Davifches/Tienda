# 035 · «Caja de hoy» que se entienda sola, y abierto / cerrado (Grok, construye)
El dueño miró la pantalla y no la entendió: no ve la fecha ni a qué hora se contó, hay tres botones y no sabe cuál toca, y no se ve si la tienda está abierta o cerrada.
Leé: `AGENTS.md`, `lib/ui/caja_hoy.dart`, `contar_caja.dart`, `lib/ui/piezas/paso_caja.dart`, `inicio.dart`, `lib/ui/piezas/estilo.dart`, y en `lib/datos/libro.dart`: `EstadoCaja`, `ConteoCajaVista`, `cajaDelDia`, `conteosCajaEntre`, `cajaEsperada`, `vueltoEntre`.

## Caja de hoy, de arriba abajo
1. **Fecha entera:** «Jueves 17 de diciembre».
2. **Estado, una franja grande de color con palabras (no solo color):** «ABIERTO desde las 08:10» (verde) / «CERRADO a las 20:15» (gris oscuro) / «TODAVÍA NO ABRISTE» (amarillo de atención).
3. **Tarjeta «Al abrir · 08:10»:** «Había Bs 100,00» y debajo los billetes si los contó: «1 de 50 · 2 de 20 · 2 de 5». Si todavía no vendió nada: «Antes de la primera venta».
4. **Tarjeta «Desde que abriste»:** las líneas de ahora (vendiste en billetes, te pagaron fiado, compraste, gastaste, conteos del medio, faltaban o sobraban). Bajo «Vendiste en billetes», chico y solo si hubo vuelto: «Te dieron Bs 100,00 y diste Bs 69,00 de vuelto» (vuelto = `vueltoEntre(desde, hasta)` del mismo tramo; te dieron = vendido en billetes + vuelto). Es una aclaración: NO es otra línea que sume o reste.
5. **«Ahora debería haber Bs 131,00»,** lo más grande de la pantalla. Se vuelve a calcular al entrar, al volver de otra pantalla y al volver a la app.
6. **Un solo botón grande, el que toca:** «Abrir» / «Cerrar» / si ya cerró, «Abrir otra vez» (`MomentoCaja.abrir`). Cerrar se puede a cualquier hora. Debajo, dos renglones chicos, uno al lado del otro o como texto: «Contar sin cerrar» y «Ver lo que anoté».
7. **Cerrado = se congela.** No se sigue calculando: «Contaste Bs 130,00», con sus billetes, y «Faltaba Bs 1,00» / «Sobraba…» / «Está justo». Si se anotó plata del cajón después de cerrar, un aviso: «Después de cerrar anotaste Bs 5,00. Si seguís atendiendo, tocá Abrir otra vez.».
8. Los casos raros siguen andando: nunca contó (no se inventa 0: «Todavía no contaste. No sé cuánto hay.»), no abrió hoy pero contó ayer, cerró sin abrir, abrió dos veces. La columna siempre tiene que sumar lo mismo que «debería haber»: esa regla no se rompe.

## Inicio
Bajo la fecha, una franja que se puede tocar (60 o más de alto) y lleva a Caja de hoy: «Abierto desde las 08:10», «Cerrado a las 20:15» o «Todavía no abriste». La tarjeta `TarjetaPasoCaja` sigue igual. Nada tapa ni frena «Vender», tampoco cuando está cerrado.

Conservá las `Key` que ya existen siempre que la cosa siga estando (hay pruebas que las usan). Si sacás algo, actualizá la prueba del texto, nunca la de la plata.

**Tus archivos:** `caja_hoy.dart`, `piezas/paso_caja.dart`, `inicio.dart`, una pieza nueva para la franja si conviene (`piezas/estado_tienda.dart`), y sus pruebas en `test/ui/` más `beta24_caja_clara_test.dart` (nueva: los tres estados, columna que suma con vuelto, congelado al cerrar, abrir otra vez). **No toques** `lib/datos/`, `test/dinero/`, `cobrar.dart`, `contar_caja.dart`, `historial.dart`, ni nada de fiado.

## Consola
Solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida (para leer y buscar, tus herramientas; nada de git).
Base y archivos de verdad van dentro de `tester.runAsync`. El aviso vive en el overlay: `tester.pump(const Duration(seconds: 11))` o `quitarAviso` antes de terminar.
Letra al 200 % en 360×800: nada se corta ni desborda. La app trata de «vos».
Terminá con `flutter analyze` limpio y tus pruebas en verde. Nunca quites una comprobación de plata para que pase. Respuesta final: máximo 12 líneas.
