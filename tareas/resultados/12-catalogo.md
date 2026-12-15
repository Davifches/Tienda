# 12 · Catálogo limpio

Conteos de la entrada (`datos/limpios/entrada/`), medidos sobre los archivos. La salida la imprimen los scripts; esta sesión no los ejecutó.

## Entrada

| Qué | Cuántos |
|---|---|
| Filas de `auditoria.csv` | 340 |
| Códigos `T-` | 338 |
| Códigos `N-` | 2 |
| Filas de `facturas.csv` | 279 |
| Activo | 287 |
| Activo (agotado) | 25 |
| Pendiente de verificar | 19 |
| Descontinuado | 5 |
| Inactivo (ya no pide) | 2 |
| Nuevo (no estaba en catálogo) | 2 |

Esos estados suman 340. Agotado queda en `activo`: no hay columna de stock.

## Estantes, después de la conversión

| Estante | Filas |
|---|---|
| Bebidas | 59 |
| Salsas y condimentos | 54 |
| Abarrotes | 44 |
| Golosinas | 43 |
| Limpieza | 41 |
| Higiene | 25 |
| Otros | 23 |
| Helados | 19 |
| Licores y cigarros | 18 |
| Lácteos y carnes | 14 |

Esas 16 categorías del archivo suman 340. El mapa está en `datos/README.md`.

## Qué hace el script

`python datos/scripts/limpiar.py` reescribe `productos.csv`, `precios_iniciales.csv`, `facturas_sin_pareja.csv` y `revision_manual.csv`. `python datos/scripts/chequear.py` sale 1 si los productos no son 340, hay códigos o nombres repetidos, un estante fuera de esa lista, un centavo que no es un entero mayor que 0, o un precio de un producto que no existe.

Venta = «Precio propuesto provisional» (vacío → sin fila). Compra = «Costo unitario estimado» (el costo por caja o paquete no se usa). Más de 2 decimales → revisión, sin fila. Los 2 códigos `N-` se conservan y van a revisión: el importador solo acepta `P-` y `T-`. Compras viejas: fuera (D-34).

## Salida

Pegar acá, cuando Operaciones los corra, el texto de `limpiar.py` y de `chequear.py`. Son conteos, sin productos ni precios.
