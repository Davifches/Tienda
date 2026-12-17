# Plan de la beta 2
Lo decidió [[Dirección]] el 15-dic-2026. Dibujo de las pantallas: `diseno/beta-2.html` (se abre con el navegador; productos y precios inventados).

**Meta:** instalar la app y que ya estén los 340 productos de la tienda, cada uno con foto o dibujo y precio, y que la abuela los corrija tocando botones.

## Qué trae
1. **Catálogo adentro.** Los 340 productos `T-xxx` (lo que la abuela dijo que vende). Los de facturas (`P-xxxx`) solo aportan costos; los que no tienen pareja quedan en una lista aparte, no en la app.
2. **Foto de cada producto.** Orden: la que saca la abuela → la que consiguió Grok → el dibujo de su estante. Nunca un hueco vacío.
3. **Precio con cartelito.** Amarillo lleno = lo confirmó la abuela. Blanco con borde punteado = falta confirmar. La app nunca cambia un precio sola.
4. **Repasar precios.** De a un producto: «Sí, está bien», «Cambiar precio», «Ya no lo vendo», «Después». Muestra cuántos van.
5. **Aumentar.** Subir o bajar el precio con + y −, agregar un producto, sumar cantidad en la venta y «Llegaron más».
6. **Encontrar rápido entre 340.** «De siempre» (favoritos y más vendidos), 10 estantes y buscador.
7. **Monto suelto.** Vender o fiar sin elegir producto (caramelos, pan, deuda vieja del cuaderno).
8. **Gasté** y **Llegó mercadería**, que hoy no tienen botón.

9. **Cobrar con vuelto.** Toca el billete que le dieron y la app dice cuánto devolver. A la caja entra solo el precio.
10. **Caja exacta.** Cuenta la plata una vez y desde ahí la app dice cuánto debería haber.

## Un día en la tienda
Cliente: «una Coca» → toca la foto → «Cobrar» → toca «Bs 20» → la app dice «Dale Bs 7» → «Siguiente venta». Sin lector ni caja registradora. Si hay apuro, «Monto suelto».

## Pantallas
| Pantalla | Regla de diseño |
|---|---|
| Inicio | «Vender» ocupa el doble. Seis botones más, «Guardar copia» y nada escondido, salvo restaurar (va en «Guardar copia») |
| Vender | Dos columnas. Tocar la foto suma 1; con 1 o más aparecen − y +. Total y «Cobrar» siempre a la vista |
| Estantes | 10 botones con dibujo; abre Vender filtrado |
| Monto suelto | Teclado propio grande. El mismo teclado sirve para todo precio o pago |
| Producto | Foto, precio con − 0,50 / + 0,50, «Este precio está bien», guía (te costó, en otras tiendas), contar, «Llegaron más» |
| Repasar precios | Un producto por pantalla. Primero los de confianza baja y los más vendidos |
| Cobrar | Solo los billetes que alcanzan, «Otro monto» y «Me dio justo» |
| Vuelto | Pantalla entera amarilla con el monto, y «Me equivoqué» |
| Caja de hoy | Lo que debería haber, de dónde sale y «Contar la plata» |
| Fiado | Queda como está, con el estilo nuevo |

**Estilo:** letra Atkinson Hyperlegible Next, hecha para leer con poca vista (va dentro de la app, licencia a comprobar). Azul de lapicero `#1F2A7A`, fondo `#E9EDF7`, cartelito `#FFD21F`, cobrar `#0B6B3C`, deuda `#B3241C`. Texto mínimo 18, botones de 60 de alto o más, contraste 4,5:1 o más, y todo se entiende sin el color. Sin menús escondidos, sin deslizar al costado, sin tocar dos veces ni mantener apretado.

**Los 10 estantes** (categoría del archivo → estante): Bebidas (gaseosas, aguas, jugos: 59) · Salsas y condimentos (54) · Abarrotes (44) · Golosinas (43) · Limpieza (41) · Higiene (25) · Otros (descartables, papelería, mascotas: 23) · Helados (19) · Licores y cigarros (18) · Lácteos y carnes (14).

## Cómo llega el catálogo al teléfono
Va **dentro del APK**, que se arma en la laptop con la carpeta privada. Al abrir por primera vez, la app lo carga sola. Una versión nueva suma productos, pero no pisa lo que cambió la abuela. El APK con datos reales no se sube a `Tienda`.

## Quién hace qué
| Ola | Trabajo | Quién | Encargo |
|---|---|---|---|
| 1 | Copia sin nombre ni teléfono, base v3, estilo y piezas comunes | Operaciones (Sonnet) | buzón, orden 1 |
| 1 | Catálogo limpio | Grok A | `mensajes/012` |
| 1 | Fotos de los 340 | Grok B | `mensajes/013` |
| 2 | Precios de referencia | Grok A | `mensajes/014` |
| 2 | Inicio, Vender, Estantes, Monto, Gasté, Cobrar, Vuelto, Caja | Grok C | `mensajes/015` + `017` |
| Cuando haya lugar | Desarmar apps parecidas · facturas de Impuestos | Grok | `mensajes/018` · `019` |
| 2 | Producto, Repasar precios, Llegó mercadería | Grok D | `mensajes/016` |
| 3 | Revisar lo que hicieron los otros | Grok nuevo, que no haya construido | buzón, orden 1 |
| 3 | Unir, probar y armar el APK | Operaciones | buzón, orden 1 |

## Lo que no entra todavía
- **Beta 3, facturas de compra** (dibujo: «Llegó mercadería»): cámara al QR, o foto de la nota de entrega, más total y proveedor; pagada o a deuda. Qué se llena solo depende de `mensajes/019`. La clave de Impuestos nunca va en la app.
- **Beta 3:** cierre del día guardado, pago con QR, deudas con proveedores, ganancias (solo 57 de 340 productos tienen costo por unidad).
- **Antes de dársela a la abuela:** firma definitiva y que «Guardar copia» incluya las fotos (hoy guarda solo las cuentas).
- **Después:** vista del familiar y envío semanal, código de barras, SIN/SIAT.
