# 032 · Revisión 2.4 (plata)

17-dic-2026. Leí el código, no solo las pruebas. No edité la app. `flutter analyze test/ui/revision24_test.dart`: limpio. `flutter test test/ui/revision24_test.dart` falla 3 veces: el test pide el número bien.

## 1. GRAVE plata — La columna de Caja no suma «Debería haber»

`lib/ui/caja_hoy.dart:157` arma «Empezaste con» desde la apertura (`:143`). «Debería haber» (`:409`) es `cajaEsperada` (`lib/datos/libro.dart:814`), el último conteo. Un conteo posterior que no cuadra no entra en la suma.

Pasos: abrir con Bs 100, vender Bs 50 en billetes, cerrar contando Bs 140 y guardar así. Abrir Caja de hoy.

Sale: Bs 100 + Bs 50 = Bs 150, y abajo «Debería haber Bs 140». El test da columna 15000 y debería 14000.
Debería: las dos cifras iguales (140), con el faltante a la vista o arrancando del último conteo.

Arreglo: la primera fila con monto es el último conteo; debajo, solo lo de después.
Comprobado con el test «cerrar corto». Lo mismo, leyendo, si cerró sin abrir y después vendió: lo contado queda en una frase y la columna solo tiene la venta.

## 2. GRAVE plata — Anular una venta en efectivo de antes del conteo

`lib/datos/libro.dart:727` vuelve a calcular el «debería» del conteo (la venta ya no está vigente). `:814` no anota la devolución: la anulación no mueve el cajón.

Pasos: abrir Bs 100, vender Bs 50 en billetes, cerrar Bs 150 (cuadra). Anular esa venta y devolver los Bs 50. Contar ahora Bs 100.

Sale: el cierre pasa a «Sobran Bs 50». «Debería haber» sigue en Bs 150. El conteo de Bs 100 dice «Faltan Bs 50» (esperado 15000, diferencia −5000). El test da `[5000, 15000, -5000, 15000]`.
Debería: el cierre viejo sigue en «Cuadra», «Debería haber» baja a Bs 100 y el conteo nuevo cuadra. `[0, 10000, 0, 10000]`.

Arreglo: guardar el «debería» al contar, y al anular efectivo anterior a ese conteo anotar la salida de plata con la fecha de ahora.
Comprobado con el test «anular una venta…». Un cobro o una compra en efectivo de antes del conteo caen en la misma cuenta; ese caso lo vi leyendo, no lo corrí.

## 3. GRAVE plata — El cuaderno suma en el Fiado de hoy

`lib/datos/estadisticas.dart:323` suma la forma aunque sea deuda vieja. El botón es `lib/ui/historial.dart:391`. El Excel no lo suma (`lib/datos/excel_mes.dart:30`). La fila se ve como «Otra cosa · Fiado» (`historial.dart:64`), sin decir que es del cuaderno.

Pasos: pasar del cuaderno Bs 30, sin otra venta. Historial de hoy, botón Fiado.

Sale: Fiado Bs 30. Vendido, Cómo va y «Ver todo lo vendido» quedan en 0. El Excel, columna Fiado, también 0.
Debería: Fiado de hoy Bs 0. La deuda se ve en la persona.

Arreglo: en `totalesPorForma`, no sumar `deudaDeAntes` a ningún filtro.
Comprobado con el test «el cuaderno no suma…» (fiado 3000).

## Sin error en el resto

1. Doble toque, volver y cerrar en el medio: la traba está antes del primer await y una venta repetida choca con `existeGrupo`. No vi doble anotación ni pérdida a medias. Leyendo.
2. Caja, lo demás: abrir dos veces usa la última apertura. Cerrar sin vender, vender después de un cierre que cuadró, el QR y la medianoche con la caja abierta dejan «Debería haber» = último conteo + efectivo de después. El QR no entra al cajón. Leyendo.
3. El cuaderno no entra en Inicio, Caja, Cómo va, Todo lo vendido, Qué comprar ni en el total Vendido. No baja el stock. Pagarla sí entra a la caja: el cobro no lleva la nota del cuaderno. Leyendo; el test deja Vendido, Cómo va y `vendidoEntre` en 0.
4. «Me pagó» una parte: el texto entra en centavos, sin redondeo; pagar de más se rechaza; dos fiados se llenan del más viejo al más nuevo; «Me equivoqué» anula el cobro y las dos deudas vuelven. Leyendo.
5. El total del mes de Cómo va, `vendidoEntre` y el Excel (vendido, sin el cuaderno) es la misma cuenta. Chico, leyendo: la semana del Excel está cortada al mes (`excel_mes.dart:390`); «esta semana» en Cómo va mete los días del mes anterior. No es el mismo tramo.
6. Stock desconocido sigue null: anillo «?», ficha «Sin contar». No vi un 0 inventado. Leyendo. No repasé `contar`, `comprar`, `numeros` ni `inicio`; el dato que les llega no es 0. No hay `todo_vendido.dart`.
7. La app no cambia un precio ni corrige la caja sola. Precio nuevo y conteo salen de un toque. Leyendo.
