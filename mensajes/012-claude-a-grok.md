# 012 · Catálogo limpio (Grok A, ola 1)
**Modelo:** grok-4.7 `medium` (`high` solo para dudas de fusión). **Rama:** `grok/catalogo`. Reemplaza a 009 para la beta 2. Leé `AGENTS.md`.

**Objetivo único:** un script que convierta los datos reales en los CSV que la app carga.

**Entrada:** `datos/limpios/entrada/` (git la ignora): `auditoria.csv` (340 filas `T-xxx`) y `facturas.csv` (279 `P-xxxx`). Las prepara Operaciones sin nombre ni teléfono. Si faltan, parar y avisar.

**Salida, en `datos/limpios/` (UTF-8, coma, encabezado):**
- `productos.csv`: `codigo_origen,nombre,unidad,estado,estante`
  - Una fila por cada `T-xxx`, siempre 340. No fusionar ninguna.
  - `nombre` claro y corto: producto + marca si distingue + tamaño. Hay 6 nombres repetidos: distinguirlos con marca o tamaño; si no alcanza, a revisión.
  - `estado`: Activo, Activo (agotado) y Nuevo → `activo`; Inactivo → `inactivo`; Descontinuado → `descontinuado`; el resto → `pendiente_verificar`.
  - `estante`: uno de los 10 de `boveda-tienda/Plan de la beta 2.md`, con esa misma conversión.
- `precios_iniciales.csv`: `codigo_origen,tipo,centavos,confianza,fuente`
  - `venta` = «Precio propuesto provisional». Vacío → sin fila (hoy son 19), nunca 0.
  - `compra` = solo «Costo unitario estimado» (hoy son 57). El costo por caja o paquete no se convierte ni se usa.
- `facturas_sin_pareja.csv` y `revision_manual.csv` (`archivo,fila,motivo`).

**Reglas:** agotado no es stock 0: no hay columna de stock. No se importan compras viejas (D-34). Centavos enteros; más de 2 decimales → revisión. Nada inventado.

**Podés tocar:** `datos/scripts/limpiar.py`, `datos/scripts/chequear.py`, `datos/README.md`, `tareas/resultados/12-catalogo.md`. **Nada más.**
No tenés consola: Operaciones corre los scripts y te pasa la salida.

**Listo cuando:** `limpiar.py` regenera todo desde cero y `chequear.py` falla si hay ≠ 340 productos, códigos repetidos, nombres repetidos, estantes fuera de lista, centavos no enteros o ≤ 0, o un precio sin producto. El informe lleva solo conteos: sin productos ni precios reales.
