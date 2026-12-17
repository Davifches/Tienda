# 040 · Ayuda corta con «?» en cada pantalla (Grok, construye)
La abuela no siempre se acuerda para qué es cada pantalla. Un «?» arriba a la derecha abre una hoja corta, con letra grande, que lo explica.

## Pieza nueva `lib/ui/piezas/ayuda.dart`
- `BotonAyuda(Ayuda.x)`: círculo de 60×60 con «?», `tooltip: 'Ayuda'`, `Key('ayuda')`.
- Abre una hoja con: título, **hasta 4 pasos cortos numerados** (una frase de menos de 12 palabras cada uno), y si sirve un «Ejemplo:» con números. Botón grande «Entendí». Se puede deslizar si la letra es grande.
- Todos los textos juntos en ese archivo, en un `enum Ayuda`, para corregirlos en un solo lugar.
- Los textos dicen lo que la pantalla hace **de verdad**: leé cada pantalla antes de escribirlos y usá los mismos nombres que sus botones. Nada de palabras técnicas.

## Dónde
Inicio, Vender, La cuenta, Cobrar, Caja de hoy, Contar la caja, Poner o sacar plata, Fiado, la ficha de una persona, Deuda vieja, Mercadería, Anotar un pedido, Llegó, Productos, la ficha de un producto, Repasar cantidades, Historial, Cómo va, Guardar copia y Restaurar. No en la pantalla de vuelto: ahí no se distrae.
Los encabezados compartidos (`EncabezadoPantalla`, `BarraVolver` y parecidos) reciben la ayuda como parámetro opcional, así no se repite código. El título no se tiene que cortar ni con letra al 200 %.

**Tus archivos:** `piezas/ayuda.dart`, los encabezados, y en cada pantalla solo lo necesario para poner el botón. Prueba nueva `test/ui/beta25_ayuda_test.dart`: cada ayuda abre y cierra en 360×800 con letra al 200 %, sin desbordar, y ninguna tiene más de 4 pasos.

## Reglas de siempre
- Leé `AGENTS.md` y `lib/ui/piezas/estilo.dart`. La app trata de «vos». Conservá las `Key` que existen.
- No toques `lib/datos/`, `lib/dinero/` ni `test/dinero/`. No cambies lo que hace ninguna pantalla.
- Consola: solo `flutter test <archivo>`, `flutter test` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida. Nada de git.
- Terminá con `flutter analyze` limpio y todas las pruebas en verde. Respuesta final: máximo 12 líneas.
