# Datos limpios del catálogo

Los scripts leen la copia que prepara Operaciones (sin nombre ni teléfono) y escriben los CSV que carga la app. Git ignora `datos/limpios/`. Acá solo se versionan los scripts.

## Cómo correrlo

Desde la raíz del repo:

```
python datos/scripts/limpiar.py
python datos/scripts/chequear.py
```

Si faltan `datos/limpios/entrada/auditoria.csv` o `facturas.csv`, `limpiar.py` se detiene y no escribe nada. Cada corrida reescribe desde cero estos cuatro archivos en `datos/limpios/`:

| Archivo | Columnas |
|---|---|
| `productos.csv` | `codigo_origen,nombre,unidad,estado,estante` |
| `precios_iniciales.csv` | `codigo_origen,tipo,centavos,confianza,fuente` |
| `facturas_sin_pareja.csv` | `archivo,fila,motivo` |
| `revision_manual.csv` | `archivo,fila,motivo` |

UTF-8, separador coma, con encabezado. `chequear.py` sale 0 solo si hay 340 productos, ningún código ni nombre repetido, estantes de la lista de abajo, y cada precio es un entero mayor que 0 de un producto que existe. Los dos scripts imprimen conteos, sin nombres ni montos.

## De dónde sale cada cosa

Una fila de `auditoria.csv` es un producto. No se fusionan entre sí. El id original se conserva, también los `N-` de los dos productos nuevos: el importador de la app hoy solo acepta `P-` y `T-`, y eso queda en `revision_manual.csv`.

El nombre es el producto, más el tamaño, más la marca solo cuando sin ella el nombre se repite. Si marca y tamaño no alcanzan, el nombre lleva el código y la fila va a revisión.

`estado`: Activo, Activo (agotado) y Nuevo → `activo`; Inactivo → `inactivo`; Descontinuado → `descontinuado`; cualquier otro → `pendiente_verificar`. Agotado no es stock: no hay columna de stock.

`unidad` sale de la presentación: libra, paquete (caja, bolsa, sachet, pack), kg, y el resto `unidad`.

El precio de `venta` es «Precio propuesto provisional». El de `compra` es solo «Costo unitario estimado». El costo por caja o paquete no se convierte. Celda vacía → no hay fila, y nunca se escribe 0. Más de 2 decimales, un texto que no es número, o un monto ≤ 0 → revisión, sin fila de precio. Los centavos salen con `Decimal`, una sola vez. La confianza (`alta` / `media` / `baja`) es la del precio de venta. El costo no trae confianza propia, así que esa celda queda vacía. `fuente` es `auditoria.csv`.

Las compras viejas no se importan (D-34). No se genera `compras.csv`.

## Estantes

La categoría del archivo pasa al estante del plan de la beta 2:

| Categoría en el archivo | Estante |
|---|---|
| Gaseosas y bebidas, Aguas e hidratantes, Jugos y refrescos | Bebidas |
| Condimentos y especias, Salsas y conservas | Salsas y condimentos |
| Abarrotes | Abarrotes |
| Golosinas y snacks | Golosinas |
| Limpieza y hogar | Limpieza |
| Higiene personal | Higiene |
| Descartables, Papelería y varios, Mascotas | Otros |
| Helados y paletas | Helados |
| Vinos y licores, Cervezas, Cigarrillos | Licores y cigarros |
| Lácteos y derivados, Embutidos y carnes | Lácteos y carnes |

Una categoría que no esté en esta tabla deja el estante vacío, va a revisión y `chequear.py` falla.

## Facturas sin pareja

Los `P-xxxx` no entran al catálogo. Aportan la pista de qué factura ya tiene un producto `T`/`N`. Hay pareja solo cuando el nombre más corto entra en el más largo, lo que sobra es la marca de ese lado, y el tamaño coincide si los dos lo traen. Cero parejas → `sin pareja`. Varias → `varias parejas posibles` en los dos CSV de revisión. Ante la duda no se elige una.
