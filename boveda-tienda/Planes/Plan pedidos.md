# Plan: que la app sea una buena gerente de compras

Pedido del dueño (16-dic): que diga qué se vende más, **cuánto comprar** de cada cosa, y comprobar qué tan bien acierta. Va en la versión **siguiente a la 2.3**. La 2.3 es para que la abuela empiece a anotar.

## Cómo es hoy (leído en `lib/datos/estadisticas.dart`)
- Todo sale de los movimientos guardados en el teléfono (ventas, fiados, para la casa, compras) y de los conteos. Nada se guarda calculado. Lo anulado no cuenta.
- «Cómo va»: semana o mes contra el mismo tramo anterior, los 5 más vendidos, lo que no se vendió.
- «Qué conviene comprar»: promedio de los últimos 14 días y «alcanza para N días». **No dice cuánto comprar.**
- Falla conocida del método: si un producto estuvo agotado, cuenta esos días como «no se vende» y sugeriría de menos.

## Prueba hecha (ventas inventadas, `datos/scripts/simular_pedidos.py`)
26 semanas, 400 repeticiones, un pedido y un conteo por semana. No son datos de la tienda.

| Vende por semana | Pedir solo el promedio (14 días) | Con colchón (28 días) | Con colchón, pero 1 de cada 5 ventas sin anotar |
|---|---|---|---|
| 7 | falta en 74 % de las semanas | 6 % | 17 % |
| 20 | 78 % | 7 % | 32 % |
| 60 | 81 % | 7 % | 75 % |

- Pedir el promedio justo no sirve: hace falta un colchón (acá, 1,6 × raíz de lo esperado).
- Lo que más arruina el consejo no es la fórmula: es no anotar ventas.
- El colchón deja sobrante: 22 % en lo que sale mucho, 68 % en lo que vende 7 por semana. En perecederos tiene que ser menor.

## Qué construir
1. **Cuánto comprar:** venta esperada de los días hasta el próximo pedido + colchón − lo que hay. Redondeado a la caja o paquete cuando se sepa.
2. **Días agotados** no cuentan como días sin venta.
3. **Decir cuánto sabe:** menos de 14 días, «todavía estoy aprendiendo» y sin número; de 14 a 27, «más o menos»; 28 o más, número firme.
4. **Sin conteo no hay número:** pide contar (regla 4). Nunca inventa.
5. **Boletín de notas:** cada semana compara lo que hubiera sugerido con lo que se vendió: «de 20 productos, acerté 16». Se calcula hacia atrás con los movimientos, sin guardar nada nuevo.
6. Solo aconseja: la abuela decide.

## Cómo se prueba
- Pruebas con números hechos a mano: promedio, agotado, anulado, producto nuevo, sin conteo, negativo.
- Simulación con ventas que suben, bajan, por temporada y con olvidos.
- Con ventas reales, después de 4 semanas: el boletín. Meta propuesta: que falte producto en menos de 1 de cada 10 semanas, y siempre mejor que repetir lo vendido la semana pasada.

## Agregado el 17-dic (dueño)
- Desde la [[Beta 2.5]] ya se anotan los pedidos y lo que llega, con fecha. Es la base para este plan.
- **Vencimientos:** cuando pedidos e inventario estén controlados, después de un mes de ventas. La app sabe qué pidió y cuándo llegó, y calcula cuándo vence según lo que dura cada producto. Regla 8: la duración investigada es un «más o menos»; la fecha del envase manda.
- Orden: un mes anotando → cuánto pedir → vencimientos.
