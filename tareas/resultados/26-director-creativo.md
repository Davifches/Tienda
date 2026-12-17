# 26 · Director creativo

Miré las pantallas como si atendiera sola. «Vender» se entiende al toque. Lo que duele es la noche, cuando la caja no cuadra, y las palabras de oficina.

No repito lo ya pedido en la 2.4 (factura, avisos, fiado, abrir y cerrar, cantidades, fotos, planilla). Las ideas del director creativo van más concretas. La app sigue en «vos», como hoy.

## 1. Diez mejoras

1. **Saqué plata del cajón.** Si se lleva billetes a la casa o al banco, la caja dice que falta y ella no sabe por qué. No le digas «Guardé»: se mezcla con «Guardar copia». En Caja, un botón «Saqué plata», teclado grande, «Para mi casa» o «Para el banco», y antes de anotar: «Salen Bs 200 del cajón. No es un gasto de la tienda.»
`gasto.dart`, `caja_hoy.dart`. Chico. Riesgo bajo: pide confirmación y usa el gasto que ya existe, con nota fija. Sin tabla nueva. No toca precios ni estante. 2.4: sí, con la caja.

2. **Hoy, en la puerta.** El número de «Caja de hoy» no es lo vendido. Debajo de la fecha: «Hoy vendiste Bs 80. Al cajón entraron Bs 50.» Si no hubo ventas: «Hoy todavía no vendiste.» Si no se puede leer, la línea no sale. No anota nada.
`inicio.dart`. Chico. Riesgo ninguno: solo lee. 2.4: sí.

3. **Tarjeta de la noche.** Al cerrar, después de «¡Cuadra!» o «Faltan Bs 5», una tarjeta: «Hoy vendiste Bs 80. Te deben Bs 35.» La tercera línea solo si ya contó: «Se está acabando: Coca-Cola.» Si no contó, esa línea no está. Nunca dice que queda 0.
`caja_hoy.dart`. Mediano. Riesgo ninguno si solo lee. 2.4: sí, al final de cerrar, sin tabla nueva.

4. **«No sé» al recibir mercadería.** Parece cancelar, y anota que llegaron sin anotar la plata. El botón dice «No sé cuánto pagué». Debajo: «Se anotan 12. Del cajón no sale nada.» «Hay menos de cero» pasa a «Se vendió más de lo contado. ¿Cuántos hay ahora en el estante?» Ella escribe el número. La app no lo inventa.
`mercaderia.dart`, `producto.dart`. Chico. Riesgo bajo: no cambia la cuenta, sí lo que lee antes de tocar. 2.4: sí.

5. **Pan y caramelos.** «Otra cosa» no dice que ahí va el pan. El tercer botón de Vender dice «Pan o caramelos». La pantalla sigue con «¿Cuánto es?». El precio lo escribe ella.
`vender.dart`, `monto.dart`. Chico. Riesgo ninguno: es el mismo monto suelto. 2.4: sí, en la pasada de Vender.

6. **Avisar un fiado viejo.** La lista dice cuánto deben, no desde cuándo. Si pasa de 7 días, se ve «Hace días». Botón «Avisarle»: abre WhatsApp con «Hola, de la tienda le queda Bs 35. Cuando pueda.» Ella manda. La app no manda sola ni marca pagado.
`fiado.dart`. Chico. Riesgo ninguno. 2.4: sí, un botón en la persona del fiado nuevo.

7. **Menos botones en el apuro.** Repasar, la planilla y volver a una copia no tienen que estar al lado de Vender. Quedan detrás de «Cuando tenga un rato». Arriba: Vender, Fiado, Caja, Llegó mercadería, Gasté, Productos y Cómo va.
`inicio.dart`. Chico. Riesgo ninguno. 2.4: sí, cuando se toque Inicio.

8. **Volver a una copia, en cristiano.** Hoy dice «anotaciones», «Drive» y «reemplaza TODO». El cartel: «Vas a ver la tienda como estaba ese día. Lo de ahora no se borra: queda guardado.» Siguen «No, cancelar» y «Sí, restaurar». La acción no cambia.
`restaurar.dart`, `inicio.dart`. Chico. Riesgo bajo: misma acción, menos chance de confirmar sin entender. 2.4: sí.

9. **Cuatro frases, para cuando se olvida.** Un «?» junto a «Mi tienda»: «1. A la mañana, contá la plata. 2. Vendé. 3. Si no paga, Fiado. 4. A la noche, contá otra vez.» Sin venta de prueba y sin anotar. Se abre siempre. El micrófono no entra ahora: la búsqueda ya entiende sin tildes, y hablar puede pedir internet.
`inicio.dart`. Chico. Riesgo ninguno. 2.4: sí. Buscar hablando: no.

10. **Cuándo se vence.** En el producto ella puede anotar «vence el 20 de enero». A la mañana: «Se vence pronto: leche.» Sigue en Vender. No cambia precio ni cantidad. Hace falta una columna nueva.
`producto.dart` y la base. Grande. Riesgo bajo si solo avisa. 2.4: no.

## 2. Las tres que haría ya

Chicas, seguras, sin tocar la base.

1. El renglón «Hoy vendiste» (mejora 2). Solo lee.
2. «Pan o caramelos» (mejora 5). Mismos botones, otras palabras.
3. Los textos de «No sé» y de «menos de cero» (mejora 4), y tapar el error crudo de `mercaderia.dart:106`. No cambia lo que se guarda.

## 3. Palabras que no entendería

Trato de «vos», como el resto. Frases cortas.

1. `inicio.dart:104` — Sin contar → Todavía no la contaste
2. `inicio.dart:330` — Restaurar una copia → Volver a una copia vieja
3. `copia.dart:234` — Excel del mes → Planilla del mes
4. `restaurar.dart:25` — 12 anotaciones → 12 apuntes de la tienda
5. `restaurar.dart:50` — No pude abrir ese archivo. Probá guardarlo en Descargas. → No pude abrir eso. Dejalo en el celular y probá otra vez.
6. `restaurar.dart:188` — o está en Drive o en Descargas → o ya está en el celular
7. `restaurar.dart:117` — Esto reemplaza TODO lo anotado → Vas a ver la tienda de ese día. Lo de ahora queda guardado.
8. `productos.dart:186` — Marcar favorito → Ponerlo arriba
9. `producto.dart:273` — Poner la foto del catálogo → Poner la foto que ya venía
10. `producto.dart:484` — Favorito → Está arriba
11. `producto.dart:580` — Revisar → Contá de nuevo
12. `producto.dart:594` — Salió más de lo contado (−3). Contá de nuevo. → Vendiste más de lo que habías contado. Contá de nuevo.
13. `mercaderia.dart:106` — Error: … → No pude leer esto. Cerrá la pantalla y abrila de nuevo.
14. `mercaderia.dart:621` — No sé → No sé cuánto pagué
15. `mercaderia.dart:640` — Hay menos de cero → Se vendió más de lo contado
16. `historial.dart:690` — Anular esta venta → Me equivoqué: deshacer esta venta
17. `fiado.dart:32` — A favor Bs 10 → Pagó de más Bs 10
18. `fiado.dart:350` — Movimientos → Lo anotado
19. `fiado_piezas.dart:75` — ¿Por qué lo anulás? → ¿Por qué lo deshacés?
20. `caja_hoy.dart:349` — Ver historial → Ver lo que anoté
