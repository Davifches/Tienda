# Tarea 0 — Cómo mejorar nuestro trabajo con agentes (informe de Grok)

Fecha: 11 dic 2026. Autor: sesión de Grok Build en la laptop del dueño.
Ordenado por impacto: lo de arriba es lo que más conviene adoptar.

**Límites de este informe (leer primero):**
- **La búsqueda en X no estuvo disponible para esta cuenta**, así que no hay posts de X citados. Todo sale de documentación oficial y artículos web, con enlace. Lo que viene "de la comunidad en X" queda como **NO VERIFICADO**.
- Esta sesión corrió con el modelo **Claude Opus dentro de Grok Build**, no con un modelo Grok. Si quieren una segunda opinión de verdad independiente, conviene cambiar el modelo en Grok Build.
- Las versiones y los precios cambian seguido. Los que figuran acá se leyeron hoy en la fuente enlazada.

---

## Las 5 cosas de mayor impacto (propuesta para `DECISIONES.md`)

1. **Que la base de datos imponga las reglas de dinero, no el prompt.** Las instrucciones en `AGENTS.md`/`CLAUDE.md` son solo contexto: el agente puede ignorarlas ([docs memoria Claude Code](https://code.claude.com/docs/en/memory)). Entonces:
   - Montos como `INTEGER` en centavos de boliviano, nunca `double`/`REAL`. `(4.35 * 100).toInt()` da 434 ([Cent-Exact Ledger](https://yousofselim.com/research/cent-exact-ledger/)). Entrada del usuario con `Decimal.parse` y redondeo **una sola vez** ([package decimal](https://pub.dev/packages/decimal), [skill "money & units"](https://agskills.dev/zakariaf/Flutter-Skills/value-objects-money-and-units)).
   - Movimientos e historial de precios **append-only**: triggers `BEFORE UPDATE` y `BEFORE DELETE` con `RAISE(ABORT, ...)` ([ejemplo y test](https://majedalandajani.com/blog/append-only-audit-log-database-triggers), [cairn spec](https://github.com/roobie/cairn/blob/main/spec/api.md)). Una anulación es una fila nueva que apunta a la original.
   - Totales y saldos **se calculan**, no se guardan. Un total guardado se desincroniza ([skill money](https://agskills.dev/zakariaf/Flutter-Skills/value-objects-money-and-units)).
   - Un test que intente borrar o modificar un movimiento **tiene que fallar**.
   - En Drift, los triggers **solo se pueden declarar en archivos `.drift`**, no en tablas definidas en Dart ([Drift files](https://drift.simonbinder.eu/sql_api/drift_files/), [Trigger API](https://pub.dev/documentation/drift/latest/drift/Trigger-class.html)).
2. **Proteger los tests de dinero del propio agente que programa.** Los agentes a veces borran o debilitan tests para que "pasen". Con los tests en solo lectura casi desaparece la modificación de tests, aunque quedan otros trucos como casos especiales ([ImpossibleBench, ICLR 2026](https://proceedings.iclr.cc/paper_files/paper/2026/file/ca688eb14e29701a11bdba6633186328-Paper-Conference.pdf); [guía práctica](https://www.vincentschmalbach.com/how-to-stop-a-coding-agent-from-weakening-or-faking-tests-to-make-them-pass/)). Propuesta:
   - Carpeta `test/dinero/` cuyo dueño es Claude.
   - Grok no la toca, y cualquier cambio ahí se anota en `STATE.md` con el motivo.
   - Revisión cruzada: el otro agente revisa *también la implementación*, no solo el diff de los tests.
   - En Claude Code, un hook `PreToolUse` puede bloquear ediciones a esas rutas ([guía de hooks](https://code.claude.com/docs/en/hooks-guide)).
3. **Memoria compartida chica + registro de avance + lista de funciones.** El patrón de Anthropic para trabajos largos tiene tres partes ([Effective harnesses](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents)):
   - Un archivo de progreso (nuestro `STATE.md`) que se lee al arrancar y se actualiza al terminar.
   - El historial de git.
   - Una **lista de funciones en JSON con `"passes": false`** que solo se puede marcar como hecha, nunca borrar.

   Evita los dos fallos típicos: querer hacer todo de una vez y declarar "listo" antes de tiempo. Propongo `FUNCIONES.json` con los requisitos del plan (fiados, caja, cierre, compras, estados de producto).
4. **Un dueño por archivo compartido.** Los worktrees no evitan conflictos, solo los posponen hasta el merge ([nazax](https://nazax.com/articles/claude-code-multiple-agents-git-worktrees/), [VibeAtlas](https://vibe-atlas.com/guides/claude-code-parallel-agents/)). Propuesta:
   - Esquema Drift, `drift_schemas/`, `pubspec.yaml`/`pubspec.lock` y lógica de dinero: los toca **solo Claude**.
   - Grok entrega pantallas y datos limpios en carpetas propias (`lib/ui/borradores/`, `datos/`).
   - Antes de trabajar en paralelo se acuerda la interfaz por escrito.
   - Se mergea de a una rama, corriendo los tests después de cada merge.
5. **Herramientas oficiales de Flutter para agentes.**
   - El [servidor MCP de Dart/Flutter](https://docs.flutter.dev/ai/get-started) (`dart mcp-server`, necesita Dart 3.9 o superior) da análisis, tests, formato, búsqueda en pub.dev e inspección de la app corriendo.
   - [flutter/agent-plugins](https://github.com/flutter/agent-plugins) trae skills y reglas.
   - Las reglas oficiales tienen versiones condensadas (`rules_4k.md`) para no llenar el contexto ([flutter docs/rules](https://github.com/flutter/flutter/blob/5c6367c2/docs/rules/README.md)).
   - Nota: en esta laptop **todavía no hay Flutter ni Dart instalados**.

---

## 1. Contexto que se llena
- `AGENTS.md` de **menos de 200 líneas**, con lo que no se deduce del código: comandos exactos de test y build, reglas que no se rompen, convenciones. Los procedimientos largos van en skills ([best practices](https://code.claude.com/docs/en/best-practices), [memoria](https://code.claude.com/docs/en/memory)). Se agrega algo cuando el agente comete el mismo error dos veces.
- **Un solo archivo de reglas para los dos agentes: `AGENTS.md`.**
  - Grok Build lo lee ([docs Grok](https://docs.grok.com/build/features/project-rules)).
  - Claude Code lo lee directamente si **no** existe un `CLAUDE.md`. Si existe, lee solo el `CLAUDE.md`, salvo que este lo importe con `@AGENTS.md` ([memoria, sección AGENTS.md](https://code.claude.com/docs/en/memory)).
  - Hay que evitar un `CLAUDE.md` que diga cosas distintas que `AGENTS.md`.
- Después de una compactación, Claude Code vuelve a cargar el `CLAUDE.md` raíz desde disco. En cambio, las reglas con `paths:` se pierden en el resumen ([context window](https://code.claude.com/docs/en/context-window)). Las reglas de dinero tienen que estar en el archivo raíz.
- Usar `/clear` entre tareas distintas y `/compact <foco>` antes de una tarea larga. Las lecturas grandes (CSV, logs) se mandan a un subagente ([context window](https://code.claude.com/docs/en/context-window)). En Grok Build existe `/context` para ver cuánto se usó ([comandos](https://docs.grok.com/build/modes-and-commands)).

## 2. Coordinar agentes sin pisarse
- Una rama por agente (`grok/ui-datos`, la de Claude) y worktree por subtarea paralela:
  - Grok Build: `grok -w --ref <rama>` ([worktrees](https://docs.grok.com/build/features/worktrees)).
  - Claude Code: `claude --worktree`, o `isolation: worktree` en los subagentes ([docs](https://code.claude.com/docs/en/worktrees)).
- Arrancar con 2 o 3 flujos en paralelo como máximo. El límite real es cuánto se puede revisar ([Claude Academy](https://academy.claude.com/courses/ai-native-sdlc-playbook/parallel-sessions-and-subagents)).
- En paralelo conviene investigar, revisar y limpiar datos. Lo acoplado (esquema + pantallas que lo usan) va en orden ([VibeAtlas](https://vibe-atlas.com/guides/claude-code-parallel-agents/)).

## 3. Skills, hooks y MCP útiles
- **Dart/Flutter MCP**: oficial, ver el punto 5 arriba. Es experimental según su [página de pub.dev](https://pub.dev/packages/dart_mcp_server).
- **Drift**: `dart run drift_dev make-migrations` guarda una foto del esquema en cada versión y **genera tests de migración** (`verifier.migrateAndValidate`) ([migraciones](https://drift.simonbinder.eu/migrations/), [tests](https://drift.simonbinder.eu/migrations/tests/)). Correrlos es obligatorio en cada cambio de esquema: es lo que evita perder historial al actualizar la app.
- **Hooks (Claude Code)**:
  - `PreToolUse` para bloquear archivos protegidos (sale con código 2).
  - `Stop` para correr `flutter test` antes de dar por terminada una tarea ([hooks](https://code.claude.com/docs/en/hooks-guide)).
  - Los hooks de Grok Build no los investigué: **NO VERIFICADO**.
- **Datos tabulares**: hay servidores MCP comunitarios para CSV/SQLite/DuckDB ([mcp-data-analyst](https://github.com/MuhammadAhmadRajpoot/mcp-data-analyst), [dataclean-mcp](https://github.com/arceedev/dataclean-mcp)). Son proyectos chicos y su calidad está **NO VERIFICADA**. Recomiendo **scripts deterministas** (Python/pandas o DuckDB) versionados en el repo, con un reporte de filas dudosas, en lugar de que un modelo "lea" los CSV.

## 4. Ahorrar tokens
- Repartir por tipo de tarea ([costos Claude Code](https://code.claude.com/docs/en/costs), [subagentes](https://code.claude.com/docs/en/sub-agents)):
  - Modelo barato (`haiku`): buscar archivos, leer logs, resumir.
  - Intermedio (`sonnet`): cambios acotados y tests.
  - Fuerte (`opus`): lógica de dinero, esquema, revisión.
- Por defecto, el subagente **hereda** el modelo caro. Hay que fijarlo en su definición. En Grok Build se configura con `[subagents.models]` ([guía subagentes](https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/16-subagents.md)).
- No bajar de modelo las tareas de criterio (diseño, dinero). El ahorro real medido al fijar modelos en tareas mecánicas fue moderado, del 2 al 11 % según [UsageCut](https://usagecut.com/claude-code-change-subagent-model).
- El mayor ahorro en la limpieza de datos es **no pasar filas por el modelo**: un script hace el trabajo y el modelo solo revisa las excepciones.

## 5. Trabajo continuo y retomar tras el límite
- **Claude Code en la terminal**: con `autoContinueAtUsageLimit` sigue solo cuando se resetea el límite, pero solo si la sesión interactiva queda abierta. No funciona en el modo `-p` ni con el límite semanal de más de 24 h ([wmedia](https://wmedia.es/en/tips/claude-code-session-limit-auto-continue)).
- **Tareas programadas en la nube**: **no se reanudan solas**. Si se acaba el límite, la ejecución se rechaza hasta el reset, salvo que haya créditos de uso ([docs routines](https://code.claude.com/docs/en/routines)). Lo que funciona:
  - Mirar la hora del reset en `/usage`.
  - Programar una tarea única unos minutos después, con un prompt autosuficiente.
  - Tener **todo commiteado y pusheado**, porque la nube clona desde GitHub ([wayintoai](https://wayintoai.com/posts/2026-08-01-schedule-claude-code-after-usage-reset)).
- **Grok Build**:
  - `--continue`/`--resume` para retomar una sesión.
  - `/loop` para tareas recurrentes y `/goal` para objetivos de varias rondas.
  - Usa un pool de uso semanal ([comandos](https://docs.grok.com/build/modes-and-commands), [FAQ](https://docs.grok.com/grok-bot/faq)).
- La regla que hace que todo esto funcione: **cada sesión termina con commit + push + "siguiente paso" en `STATE.md`**, así una sesión nueva, sin memoria, retoma sola.

## 6. Errores típicos de agentes en apps con dinero e historial
| Error | Cómo evitarlo |
|---|---|
| `double` para montos; redondear en cada paso | Centavos `INTEGER`; redondear una vez ([fuente](https://yousofselim.com/research/cent-exact-ledger/)) |
| "Corregir" con UPDATE/DELETE | Triggers append-only + movimiento de anulación ([fuente](https://majedalandajani.com/blog/append-only-audit-log-database-triggers)) |
| Guardar saldos/totales | Calcularlos desde los movimientos |
| Editar tests para que pasen | Tests de dinero de solo lectura + revisión cruzada ([fuente](https://proceedings.iclr.cc/paper_files/paper/2026/file/ca688eb14e29701a11bdba6633186328-Paper-Conference.pdf)) |
| Declarar "listo" sin probar | `FUNCIONES.json` + verificación de punta a punta ([fuente](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents)) |
| Migración que pierde datos | Tests de migración de Drift ([fuente](https://drift.simonbinder.eu/migrations/tests/)) |
| Adivinar fechas ambiguas (OCR: `03/04`) | No convertir lo ambiguo: marcarlo para revisión manual ([criterio de dataclean-mcp](https://github.com/arceedev/dataclean-mcp)) |
| Poner stock 0 o precio "lógico" cuando falta | `NULL` = "desconocido / pendiente de conteo"; nunca inventar |
| Ventas duplicadas al sincronizar offline | ID único (UUID) generado en el teléfono por cada movimiento. Recomendación propia, **NO VERIFICADO** con fuente |

---

## Verificación (esta entrega)
- Investigación web según fuentes enlazadas arriba.
- X: **NO VERIFICADO** (herramienta no disponible).
- Push en rama `grok/ui-datos` desde laptop con Git/gh instalados.