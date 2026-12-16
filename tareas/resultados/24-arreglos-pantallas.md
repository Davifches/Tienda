# 024 · Arreglos de pantalla

No corrí pruebas ni la app: este chat no tiene consola. Claude las corre. No vi la letra al 200 % en un teléfono.

## Por hallazgo

| # | Estado | Qué quedó |
| --- | --- | --- |
| 6 | Hecho | La ficha muestra el precio de la base, también Bs 0,20. «Escribir el precio» abre el teclado de monto (`usar_precio`). «Guardar Bs …» solo si el número cambió. Si no cambió, sigue «Este precio está bien» (misma tecla `guardar_precio`) para poder confirmarlo. El + y el − siguen de a 0,50 y no bajan de Bs 0,50; el teclado sí acepta 0,20. |
| 7 | Hecho | El aviso dice que se reemplaza todo lo anotado después de esa copia: ventas, fiados, caja y precios. El manejo de fallas no se tocó. |
| 10 | Hecho | Volver desde «¿Cuánto pagaste?» deja la cantidad. Si el stock es negativo, «No sé» pregunta cuántos hay en total y no suma. |
| 12 | Hecho | Contar arranca en «?». «Sí, hay N» solo llena el número y dice que es el cálculo de la app. Guardar con «?» no anota un conteo. |
| 13 | Hecho | Cliente nuevo en Vender → Fiado usa `clientesParecidos` y pregunta «Ya está Ana Pérez. ¿Es la misma persona?». Con más de 8 clientes hay buscador. |
| 14 | Hecho | Gasté, el pago de una llegada y el pago suelto preguntan «¿Salir sin guardar?» si hay un monto. Lo tocado mientras se lee el archivo se suma a la venta guardada. Si no se puede escribir, un aviso, una vez, y la venta sigue. |
| 15 | Hecho | Productos, Repasar precios y Cobrar no muestran el error crudo. En Cobrar, cualquier falla suelta los botones y dice «No se anotó. Probá otra vez.». |
| 16 | Hecho en código | Alturas mínimas, texto que parte línea, teclas de monto de al menos 72, encabezado que baja el botón de al lado si la letra pasa de 1,3, y la lista de Vender en dos columnas que crecen con el nombre. No lo vi dibujado. |
| 17 | Hecho | «No se vendió» solo muestra productos que ya salieron en una venta o un fiado. Estados en pantalla: «Lo vendo», «Ahora no», «Falta mirar», «Ya no lo traigo». Lista vacía sin buscar: «Todavía no hay productos». Los valores de la base no cambian. |

## Archivos

`lib/ui/producto.dart`, `productos.dart`, `mercaderia.dart`, `gasto.dart`, `contar.dart`, `numeros.dart`, `vender.dart`, `venta_guardada.dart`, `cuenta_venta.dart`, `cobrar.dart`, `restaurar.dart`, `repaso.dart`, `monto.dart`, `inicio.dart`, `piezas/teclado_grande.dart`, `piezas/estilo.dart`.

Pruebas nuevas: `test/ui/arreglos_beta23_test.dart` (una por arreglo).

Pruebas viejas, porque el comportamiento cambió:

- `restaurar_test.dart`: la frase del aviso.
- `repaso_precios_test.dart`: ««Arroz» ya no lo vendés.» en vez de «quedó inactivo».
- `numeros_test.dart`: Vela nunca vendida ya no entra en «No se vendió»; los 340 que nunca se vendieron tampoco; Contar arranca en «?» y hay que aceptar el cálculo; la vela de la letra al 130 % se vendió el 1/12 para seguir apareciendo abajo, y se contó el 15/12 para no sumar otro producto a Contar 5.
- `venta_test.dart`: la lista de Vender ya no es una grilla de alto fijo. Es una lista de dos columnas, para que el nombre no se corte. Sigue armando solo lo que se ve.

## No pude comprobar / límites

- Ninguna prueba ni el analizador. Puede haber un fallo de compilación que no vi.
- La letra al 200 % en 360×800 no la miré. El arreglo 16 solo evita cajas de alto fijo y texto cortado con puntos.
- «No se vendió» se filtra en la pantalla con `movimientosEntre`. Esa consulta no trae fechas marcadas para revisar ni lo que solo salió «para la casa». No toqué `lib/datos`. Si hace falta incluir esos casos, el filtro tiene que vivir en la base.
- El aviso de «no pude guardar» lo escuchan Inicio, Vender y La cuenta. Si las tres están armadas, se muestra una sola vez. Cobrar no escucha sola.
