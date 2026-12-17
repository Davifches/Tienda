# 033 · Segunda pasada, pantallas 2.4

17-dic-2026. Leí las pantallas pedidas y las cuentas que usan (`cajaEntre`, `diferencia`, `comoVa`, `vendidoEn`). No edité código. No corrí la consola.

## 1. medio — «?» pasa a 0 y se puede guardar

`lib/ui/contar.dart:111`. Al restar, `(_cantidad ?? 0)` trata lo desconocido como 0.

Pasos: Repasar cantidades → Contar → «−» → «No queda ninguno».
Sale: el número es 0 y queda anotado. Debería seguir en «?». El «+» hace lo mismo: de «?» pasa a 1.
Arreglo: con `_cantidad` null, «−» no hace nada. Lo vi leyendo.

Lo demás no inventa 0: caja sin contar, stock null en Qué comprar, teclado de cantidades vacío («—»), totales cargando («…»). Un 0 real (no vendió, no queda) sí se muestra.

## 2. chico — el monto vacío se ve como Bs 0

`lib/ui/mercaderia.dart:782`. Sin escribir dice «Bs 0». No se guarda. El de cantidades usa «—». Arreglo: vacío = «—».
En Contar la caja el total arranca en Bs 0 (`contar_caja.dart:553`); no se anota hasta escribir 0 a propósito. Lo vi leyendo.

## El resto

«Todo lo que vendiste» y «Cómo va», mismo período: la misma suma (ventas y fiados vigentes, con fiado, sin casa ni cuaderno; el suelto va en «Varios»).
«Faltaban/Sobraban» se recalcula con la misma regla que «Debería haber». Con varios conteos, y al anular venta, compra o gasto, los montos con signo dan ese número.
Dos toques al anotar conteo o mercadería: el segundo cae en `_ocupado` antes del await. No anota dos veces.
Nada tapa «Vender»: sigue habilitado; abrir o cerrar la caja va debajo.
No hay «tú». Técnico: «TOTAL» en `contar_caja.dart:545`. Arreglo: «Total».
