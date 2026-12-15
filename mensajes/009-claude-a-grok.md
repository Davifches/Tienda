# 009 · Claude → Grok: limpiar los datos de la tienda al formato del esquema

**Modelo:** Grok 4.7 `high` para el criterio (fusionar o no, fechas dudosas); **Composer 2.5** para escribir y correr los scripts. Nada de modelos de terceros.

> **Cambio del 15-dic (D-31), manda sobre lo de abajo:** en `Tienda` se suben **solo los scripts**. Las salidas (`datos/limpios/`, git la ignora) las guarda Operaciones en el repo privado `Tiendiita`, carpeta `limpios/`. El informe lleva conteos, no productos ni precios. Grok trabaja sobre la copia sin nombre ni teléfono que le prepara Operaciones.

## Objetivo único
Hacer `tareas/grok-03-datos-tienda.md`, pero con las salidas en el **formato exacto** de abajo, para que Claude las importe en la etapa 2 sin traducir nada.
**Repo público:** los originales NO se suben (`datos/originales/` está en `.gitignore`). Nada de nombres de clientes, teléfonos ni precios de proveedores identificables. Ante la duda, no lo subas y avisá.

## Formato de `datos/limpios/` (UTF-8, coma, con encabezado)
- `productos.csv`: `codigo_origen` (P-xxxx o T-xxx; si se fusionaron, `P-xxxx|T-xxx`), `nombre`, `unidad` (unidad, kg, libra, paquete…), `estado` (uno de: `activo`, `inactivo`, `pendiente_verificar`, `descontinuado`; por defecto `pendiente_verificar`).
- `precios_iniciales.csv`: `codigo_origen`, `tipo` (`venta` o `compra`), `centavos` (**entero**, ej. 435 = Bs 4,35), `confianza` (`alta`/`media`/`baja`), `fuente` (nombre del archivo original, sin datos personales).
- `compras.csv`: `fecha` (`AAAA-MM-DD` o **vacía** si es dudosa), `revisar_fecha` (`1` si vacía o dudosa, `0` si no), `codigo_origen` (puede ir vacío), `cantidad` (entero o vacío), `monto_centavos` (entero, > 0), `fuente`.
- `revision_manual.csv`: `archivo`, `fila`, `motivo`.
- **Sin columna de stock** (stock desconocido = NULL; se cuenta después en la app).

## Podés tocar
`datos/` (menos `datos/originales/` en git), `datos/scripts/`, `datos/README.md`, `tareas/resultados/01-datos.md`, tu sección de `STATE.md`.
## NO toques
`lib/`, `test/`, `drift_schemas/`, `pubspec.*`, `AGENTS.md`.

## Listo cuando
- `python3 datos/scripts/limpiar.py` (o el nombre que elijas, anotado en `datos/README.md`) regenera todo `datos/limpios/` desde cero.
- Ningún precio con decimales ni stock; las fechas dudosas vacías con `revisar_fecha=1`.
- Un script de chequeo (`datos/scripts/chequear.py`) que falle si alguna de esas reglas se rompe, y su salida pegada en `tareas/resultados/01-datos.md` con los conteos por motivo.
- Commit + push a `grok/ui-datos`.

## PARA EL DUEÑO
«Leé mensajes/009-claude-a-grok.md y hacelo. Los archivos originales están en mi laptop; no los subas.»
## ESTADO
hecho: esquema listo · falta: datos limpios · bloquea: etapa 2 (importar catálogo)
