# Tarea Grok 03 — Limpiar y unir los datos de la tienda (se puede hacer en paralelo con la investigación; no depende de ella)

Rama: `grok/ui-datos`. Antes de empezar: `git fetch origin claude/opus-director-tienda` y `git merge origin/claude/opus-director-tienda`. **Formato exacto de las salidas: `mensajes/009-claude-a-grok.md` (manda sobre lo de abajo).** Leer `AGENTS.md` completo.
Modelo sugerido: Grok 4.7, esfuerzo `high` (es trabajo de criterio). Los scripts mecánicos pueden hacerse con Composer 2.5.

## Objetivo
Dejar listos, para que Claude los cargue en la app, los productos y precios iniciales de la tienda, **sin inventar nada**.

## Entradas (están en la laptop del dueño, no en el repo)
Archivos que el dueño ya tiene: `catalogo_maestro.csv` (~279 productos `P-0001…`, casi todos "Pendiente de verificar"), `Auditoria_Precios_Tienda.xlsx` (340 productos `T-001…`), `historial_compras.csv` (536 líneas, con ruido de OCR), `indice_paginas.csv` (244 páginas, con fechas basura) y `Catalogo_Historico_Tienda.xlsx` (nadie lo abrió todavía).
Si no encontrás alguno, anotalo en `STATE.md` y seguí con los demás. **El repo es PÚBLICO desde el 14 dic: NO subas los originales ni nada con nombres, teléfonos o precios de proveedores.** Dejalos fuera del repo (`datos/originales/` queda en `.gitignore`) y subí solo `datos/limpios/` ya revisado. **Antes de commitear, revisá que no haya teléfonos, nombres de clientes ni otros datos personales; si los hay, no los subas y avisalo.**

## Qué hacer
1. Mirar cada archivo y escribir en `datos/README.md` qué columnas tiene y qué problemas se ven (fechas raras, duplicados, unidades, precios en blanco).
2. Escribir **scripts deterministas** en `datos/scripts/` (Python) que generen todo lo de abajo. Tiene que poder volver a correrse con un solo comando.
3. Unir los catálogos `T-xxx` y `P-xxxx`: solo se fusionan los que coinciden con claridad (mismo nombre normalizado y misma presentación). **Ante la duda, no fusionar**: dejar los dos y marcar "Pendiente de verificar". Conservar siempre `id_t` e `id_p` originales.
4. Fechas: si son ambiguas (por ejemplo `03/04`), dejar vacío y marcar para revisión manual. No adivinar.
5. Precios: guardar en **centavos de boliviano (entero)**, con una columna `confianza` (alta/media/baja) y `fuente`. Son provisionales; la abuela los confirma en la app.
6. Stock: **no se inventa**. No incluir columna de stock con ceros; si se incluye, vacía (= desconocido).

## Salidas (en `datos/limpios/`)
- `productos.csv`: un producto por fila, con estado inicial "Pendiente de verificar" salvo evidencia clara.
- `precios_iniciales.csv`: producto, precio en centavos, confianza, fuente.
- `compras.csv`: líneas de compra utilizables.
- `revision_manual.csv`: todo lo dudoso, con el motivo.
- `tareas/resultados/01-datos.md`: resumen de una página: cuántas filas entraron, cuántas se fusionaron, cuántas quedaron en revisión, y qué reglas se aplicaron.

## Listo cuando
- Los scripts corren de cero y regeneran `datos/limpios/`.
- Ninguna fila tiene precio con decimales flotantes ni stock inventado.
- `revision_manual.csv` existe y el resumen explica cuántas filas hay en cada motivo.
- Commit + push a `grok/ui-datos` y tu sección de `STATE.md` actualizada con el siguiente paso.

## Fuera de alcance
No tocar esquema, `pubspec.yaml`, `test/dinero/` ni lógica de dinero. No hacer pantallas todavía.
