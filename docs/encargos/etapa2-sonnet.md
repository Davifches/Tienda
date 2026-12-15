# Encargo: etapa 2 (catálogo y stock) — lo hace Sonnet, lo revisa Opus

Repo: `C:\Users\59172\Documents\Tienda`, rama `claude/laughing-heisenberg-iuzjrk`. Leé `AGENTS.md` entero antes de empezar: sus reglas mandan.
Flutter: `export PATH="$HOME/dev/flutter/bin:$PATH"` (Git Bash). Java: `export JAVA_HOME="$HOME/dev/jdk-17.0.21.1+2"`.

## Qué hacer (en este orden, commit después de cada punto, sin push)
1. **Tabla `conteos`** en `lib/datos/tablas.drift` (D-26 en `DECISIONES.md`): `id` UUID con el mismo CHECK que las otras tablas, `producto_id` NOT NULL → productos, `cantidad INTEGER NOT NULL CHECK (cantidad >= 0)`, `fecha INTEGER NOT NULL`, `usuario` (`abuela`/`importacion`), `nota`, `creado_en`. STRICT. Triggers: sin UPDATE, sin DELETE, sin reemplazo (igual que `precios`).
2. **Consulta `stockEstimado(:producto)`**: último conteo (por `fecha`, desempate `creado_en`) + compras con `cantidad` − salidas (`venta`,`fiado`,`consumo_propio`) de `movimientos_vigentes` con `fecha` > fecha del conteo. **Sin conteo → NULL.** Nunca 0 inventado.
3. **Esquema v2**: `schemaVersion` = 2 en `base_datos.dart`, migración v1→v2 (crear tabla y triggers), `dart run build_runner build`, `dart run drift_dev make-migrations` (genera `drift_schemas/` y tests de migración en `test/drift/`). Test de migración v1→v2 que pase. No edites `drift_schemas/` a mano.
4. **`Libro`** (`lib/datos/libro.dart`), métodos nuevos, todos agregar o editar campos permitidos (D-22):
   - `registrarConteo(productoId, cantidad)`; `stockEstimado(productoId)` → `int?`.
   - `cambiarEstado(productoId, EstadoProducto)`; `editarProducto(id, {nombre, fotoRuta, favorito})` (UPDATE solo de esas columnas en `productos`; productos sí se editan, no se borran).
   - `buscarProductos(texto)` → lista ordenada: favoritos primero, luego nombre; sin acentos/mayúsculas importando (normalizar en Dart si hace falta); excluye `descontinuado` salvo que se pida.
5. **Importador** `lib/datos/importador.dart`: lee los CSV del formato de `mensajes/009-claude-a-grok.md` (productos, precios_iniciales, compras) desde texto (no desde archivo, para poder testear). Escribe con usuario `importacion`. No repite un `codigo_origen` ya importado. Compras con `revisar_fecha=1` → `fecha NULL`. Para eso `_insertar` necesita aceptar `usuario` y `fecha` opcionales **solo** desde el importador (no exponer en métodos públicos de la abuela). Devuelve un resumen (cuántos entraron, cuántos repetidos, cuántos con error y por qué). Una fila mala no frena el resto; centavos con decimales = error de esa fila.
6. **Tests** nuevos en `test/dinero/` (archivos NUEVOS; los existentes ahí no se pueden editar, lo bloquea un hook) y `test/drift/`: conteos solo-agregar (UPDATE/DELETE/REPLACE fallan), stock NULL sin conteo, stock correcto con conteo+ventas+compras+anulación, importador con CSV de EJEMPLO inventado (nombres genéricos tipo «Arroz 1 kg», nada real), importar dos veces no duplica, fecha dudosa no entra en `cajaEntre`, buscar ignora acentos.
7. Al final: `flutter analyze` → «No issues found!» y `flutter test` todo verde. Pegá las últimas líneas de ambas salidas en tu informe.

## NO hagas
- No edites archivos existentes en `test/dinero/` ni `drift_schemas/` a mano. Si un test viejo falla, arreglá la implementación.
- Ningún `double`/`REAL` para dinero. Ningún UPDATE/DELETE sobre movimientos, precios o conteos.
- Nada de datos reales. No push. No toques `pubspec.yaml` salvo que sea imprescindible (decilo en el informe).

## Informe final (corto)
Qué hiciste por punto, commits, salida de analyze y test, y cualquier duda o decisión que tomaste.
