# 022 · Cómo va la tienda, qué comprar y contar 5 (beta 2.1)
**Pantallas:** `Cómo va la tienda`, `Qué comprar` y `Contar` en `diseno/beta-2.html`.

- **Cómo va:** semana (lunes a hoy) y mes. Total vendido, diferencia con el **mismo tramo** de la semana o mes anterior, y los 5 más vendidos por cantidad. Debajo, «No se vendió» con la lista. Incluye fiado; no incluye «Para la casa» ni lo anulado. «Monto suelto» suma al total, no al ranking.
- **Si falta historia, se dice:** con menos de 7 días, «Todavía hay pocos días anotados», sin comparar.
- **Qué comprar:** ordena por lo que se acaba antes, y solo aconseja. Promedio diario = unidades vendidas en los últimos 14 días / días con historia (mínimo 7).
  - Contado: «Alcanza para N días» = lo que queda / promedio diario. Cuenta también lo consumido en casa.
  - Sin contar: «Vendiste N esta semana. Fijate si queda».
- **Anillo de cantidad** (como el de la batería): número al medio y arco = lo que queda / lo que había en el último conteo o llegada, el más nuevo. Rojo con 25 % o menos, y siempre con número, porque el color solo no alcanza. Sin conteo: punteado y «?». Nunca 0 inventado. Si da negativo: «Contá de nuevo».
- **Contar 5:** una vez por semana, Inicio ofrece contar los 5 más vendidos que no se contaron en 7 días. «Ahora no» lo esconde hasta la semana siguiente. Sin notificaciones y sin frenar una venta.
- **No se cargan las cantidades viejas del archivo:** ya no sirven. Todos empiezan «sin contar».

Todo sale de consultas sobre movimientos y conteos; nada se guarda calculado. Las consultas las hace Claude; las pantallas y la pieza `anillo_stock.dart`, Grok.
**Pruebas:** anulada no suma; sin conteo da `?`; borde del 25 %; 3 días de historia no compara; letra al 130 % en 360×800.
