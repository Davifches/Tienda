# Beta 2.5 (17-dic-2026)

App: `Documents\Tienda-apk\tienda-beta2.5.apk`, versión 0.2.5+7, misma firma que la 2.4 (CN=Tienda): se instala encima de la 2.4 sin perder nada. Pedido: [[Encargo beta 2.5]]. Lo que queda para preguntar: [[Ideas para preguntar]].

## Lo que pidió el dueño
- **Vuelto según lo que hay en la caja.** Cada billete de Cobrar dice «vuelto Bs 47» o «sin cambio justo». En Vuelto, «Dale de tu caja» muestra qué billetes y monedas dar. Si no alcanza, avisa y propone «Me dio Bs 3 más: le doy Bs 50».
- **Cajita al cobrar.** Arriba de Cobrar, un renglón con lo que hay en la caja; tocándolo se abre la caja dibujada. En Vuelto se ve caer lo que paga el cliente y salir el vuelto. Dura poco más de un segundo y no se repite.
- **Poner, sacar y prestar plata.** «Puse plata» (cambio traído de afuera), «Saqué plata», «Presté plata» a un familiar y «Me devolvieron». Por billete o con teclado. Lo prestado se ve en Caja de hoy y en la ficha de Fiado («Además le prestaste…»), pero no entra en «Me deben».
- **Abrir y cerrar varias veces al día.** «Salgo un rato» y «Ya volví» sin contar la plata. «Abrir otra vez» pregunta «¿Hay lo mismo?» si la caja no cambió desde el cierre.
- **Caja que avisa.** Cartel amarillo si hay poca plata (menos de Bs 50) o poco cambio (menos de Bs 20 en monedas y billetes de 10). Los dos números son provisionales (D-63).
- **Pedidos y mercadería.** «Anotar un pedido» (con o sin cantidad, para cuándo y de quién). Cuando llega, «Llegó» lo trae ya cargado: se corrige lo que vino, se dice cuánto se pagó y, si faltó algo, pregunta si lo sigue esperando.
- **Registro como facturas.** Ventas por día, semana y mes; cada cobro se abre como una factura con número, hora, productos, con cuánto pagó y el vuelto.
- **Excel.** Hoja «Ventas» primero (una fila por producto de cada venta), y hojas nuevas «Plata de la caja» y «Mercadería».
- **Ordenar.** En Productos, Vender y «Ver todo lo que vendiste»: más vendidos, abecedario, mayor cantidad, más tiempo sin vender. Se acuerda del último orden.
- **Ayuda «?».** Cada pantalla tiene un «?» con una explicación corta.
- **Sin WhatsApp.** Vencimientos quedan para después de un mes estudiando las ventas ([[Plan pedidos]]).

## Lo que no había pedido
- Tocar el número de una cantidad abre un teclado: no hace falta tocar «+» 24 veces.
- En un pedido se puede dejar «No sé cuántos».
- Anular una compra de mercadería anula también la llegada.
- El dibujo de la caja nunca inventa: si no contó por billetes, dice «Contá la caja por billetes y te digo con qué dar el vuelto».

## Cómo se revisó
Grok hizo las pantallas (encargos `mensajes/036` a `040`); Dirección hizo la base (versión 9: plata de la caja, pausas, pedidos y llegadas, todo solo-agregar) y el cálculo del vuelto, revisó cada entrega, corrigió y unió. El reparto de billetes se comparó con fuerza bruta en 400 casos.
601 pruebas en verde · análisis limpio. APK release arm64, 25,2 MB, firma CN=Tienda, versión 0.2.5 (7).
**NO VERIFICADO en un teléfono:** nada de la 2.4 ni de la 2.5 se probó todavía en un celular.

## Límites que hay que saber
- La caja por billetes es «más o menos»: parte del último conteo y suma lo que se cobró. Si un cliente paga con billetes distintos a los que supone la app, se desajusta hasta el próximo conteo.
- Un pedido abierto no se edita: se marca «Ya no viene» y se anota otro.
- En «Plata de la caja» y «Mercadería» del Excel, lo anulado dice «ANULADA» sin el motivo.
