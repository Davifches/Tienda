# Beta 2.3 (16-dic-2026)

App: `Documents\Tienda-apk\tienda-beta2.3.apk`, versión 0.2.3+5. Firmada con la clave de prueba.
**Para probar, todavía no para la abuela** (ver «Antes de dársela»).

## Lo que pidió el dueño
- La venta no se borra al volver atrás ni al cerrar la app.
- «La cuenta»: se ve como una factura y se pueden sacar cosas.
- «Más vendidos» y «Otra cosa». El buscador busca por nombre en toda la tienda.
- Nombres largos enteros.
- Anotar un fiado (también viejo) y «Me pagó» eligiendo qué pagó.
- Repasar fotos y «La foto está mal» en cada producto.
- Copia con fotos, recuperar una copia de afuera, copia diaria sola y un Excel por mes.

## Lo que no había pedido
- La misma venta no se puede anotar dos veces, ni el mismo pago con un doble toque.
- Caja: la lista y el número de arriba cuentan lo mismo.
- Anular un fiado ya pagado pregunta qué pasó con la plata.
- La cuenta de la casa ya no suma plata que no entró.
- Precio escrito con teclado. Los precios de menos de 50 centavos no cambian solos.
- Contar: la app no pone la cantidad sola.
- Avisa si el cliente nuevo se parece a uno que ya está.
- Pregunta antes de salir con un monto escrito.
- Qué comprar: «Se acabó» aunque no haya ventas recientes.
- Letra grande del teléfono sin botones cortados. Mensajes sin palabras técnicas.

## Cómo se revisó
Grok revisó todo (`tareas/resultados/rev-beta23.md`, 19 hallazgos). Sonnet arregló la plata, Grok las pantallas y Dirección revisó y unió. Todo junto: 404 pruebas automáticas OK y análisis limpio. Firma igual a la 2.2: se instala encima.
**NO VERIFICADO en un teléfono:** cámara, galería, WhatsApp, Drive y Excel en el celular.

## Antes de dársela a la abuela
1. El dueño la prueba un día entero.
2. Firma definitiva (D-19). Con la clave de prueba, cambiar de firma después obliga a desinstalar y restaurar una copia.

## Después
[[Plan pedidos]] (qué y cuánto comprar) y facturas con QR/NIT.
