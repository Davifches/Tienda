# Beta 2.4 (17-dic-2026)

App: `Documents\Tienda-apk\tienda-beta2.4.apk`, versión 0.2.4+6. Pedido: [[Encargo beta 2.4]].

## Lo que pidió el dueño
- Cobrar y fiar pasan siempre por la factura.
- Avisos arriba, en verde, amarillo o rojo, con «Me equivoqué» donde ya estaba.
- Fiado como los contactos: buscador, agregar persona solo con el nombre, «Pasar del cuaderno» y «Me pagó» con «Todo» o «Una parte».
- Abrir la caja a la mañana y cerrarla a la noche, contando por billete y moneda.
- «Repasar cantidades» de a un producto, con «Después» hasta mañana.
- «Ver todo lo que vendiste» y Qué comprar con foto.
- Productos con su foto.
- Excel con «Vendido por día» y «Caja».
- **Pedido al ver las fotos (17-dic, tarde):** el vuelto queda anotado y ayuda cuando no hay cambio («Me dio Bs 3 más: le doy Bs 50»). Deuda vieja y Anotar un fiado aceptan varios productos juntos, como una factura. Caja de hoy con fecha, hora de apertura, billetes y abierto o cerrado.

## Lo que no había pedido
- Resumen del día al cerrar la caja. «Hoy vendiste» en Inicio.
- Inicio ordenado: lo de vez en cuando va abajo.
- Caja de hoy: si faltó o sobró plata se ve cuánto, y los renglones siempre suman.
- No se puede anotar un conteo de caja en 0 sin querer.
- Toda la app en azul y blanco. Palabras más simples. Nombres sin «por confirmar».

## Cómo se revisó
Grok hizo las pantallas y dos revisiones (`tareas/resultados/32-revision-beta24.md` y `33-revision-pantallas.md`). Sonnet hizo la base de datos y el Excel. Dirección revisó, corrigió y unió. La base real del dueño pasó de la versión 6 a la 8 sin perder filas ni cambiar saldos.
533 pruebas en verde y análisis limpio. APK con la firma definitiva (CN=Tienda): no se instala encima de la 2.3.
**NO VERIFICADO en un teléfono:** nada de esta versión se probó todavía en un celular.

## Productos con el nombre en duda (para el dueño)
La app ya no muestra la duda, pero el nombre real sigue sin confirmar. Códigos: T-022, T-031, T-062, T-124, T-170, T-193, T-195, T-244, T-245. Se corrigen en Productos.

## Ideas para después
De Grok, en `tareas/resultados/26-director-creativo.md`: «Saqué plata del cajón», avisar un fiado viejo por WhatsApp, guía corta con «?», vencimientos.
