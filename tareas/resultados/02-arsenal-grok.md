# Tarea 02 — Arsenal de agentes (informe Grok)

**Fecha:** 11 dic 2026 · **Rama:** `grok/ui-datos` · **Modelo:** Grok 4.7 (`high`)

## Límites de este informe

| Tema | Estado |
|------|--------|
| Búsqueda en **X** desde Grok Build | **No disponible** en esta cuenta (`XSearch` falló). Cualquier tip de la comunidad en X queda **NO VERIFICADO** hasta que Gael pegue resultados de grok.com. |
| Posts / hilos de X citados | **Ninguno** (pendiente dueño). |
| Hooks Grok en **Terminal UI** vs **Agents Window** | Difieren en nombres de eventos y formato JSON ([docs hooks](https://docs.grok.com/build/agents-window/hooks)); esta laptop usa Agents Window — **parcialmente verificado** leyendo docs, no probado en prod. |
| Plugins/MCP de terceros en GitHub | Estrellas/commits tomados de GitHub/API el 11-dic-2026; **riesgo de supply chain no auditado** salvo lo marcado. |

---

## Instalar ya (7 acciones para Gael)

| # | Qué | Quién lo hace | Pasos exactos |
|---|-----|---------------|----------------|
| 1 | Plugins oficiales Claude (git + revisión) | **Claude** (terminal en la nube) | `/plugin install commit-commands@claude-plugins-official` · `/plugin install code-review@claude-plugins-official` · `/plugin install feature-dev@claude-plugins-official` ([install](https://code.claude.com/docs/en/plugins/install)) |
| 2 | Marketplace de skills Anthropic (crear/mejorar skills) | **Claude** | `/plugin marketplace add anthropics/skills` luego `/plugin install example-skills@anthropic-agent-skills` ([anthropics/skills](https://github.com/anthropics/skills)) |
| 3 | Subagentes baratos en Claude | **Claude** | Crear `.claude/agents/explorador.md` con `model: haiku` y herramientas `Read,Grep,Glob` ([sub-agents](https://code.claude.com/docs/en/sub-agents)). Opcional: `CLAUDE_CODE_SUBAGENT_MODEL=haiku` solo si no choca con `model:` en cada agente ([Ben Simon](https://bensimon.dev/posts/subagent-models) — env puede ganar; probar con `claude --debug`). |
| 4 | Subagentes baratos en Grok | **Gael** (una vez) + **Grok** usa | En `%USERPROFILE%\.grok\config.toml`: `[subagents.models]` `explore = "composer-2.5-fast"` o `grok-4.6` ([config](https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/05-configuration.md)). Default sesión investigación: Grok 4.7 `high`; UI mecánica: Composer 2.5 ([AGENTS.md](../../AGENTS.md)). |
| 5 | Arsenal de hooks (generar, no copiar ciego) | **Claude** | Plugin comunitario auditado: `npx skills add glittercowboy/taches-cc-resources --skill create-hooks` o marketplace del repo ([taches-cc-resources](https://github.com/glittercowboy/taches-cc-resources)). Usar para **borrador** de `.claude/hooks.json`; revisar antes de merge. |
| 6 | Proteger `test/dinero/` (cuando exista código) | **Claude** | Hook `PreToolUse` matcher `Edit|Write` + script que aborte si la ruta contiene `test/dinero/` ([hooks](https://code.claude.com/docs/en/hooks)). Espejo en Grok: `.cursor/hooks.json` evento `preToolUse` / `beforeShellExecution` ([Grok hooks](https://docs.grok.com/build/agents-window/hooks)). |
| 7 | Continuidad sin Obsidian (por ahora) | **Ambos** (ya en repo) | Mantener ritual: leer `STATE.md` + `PLAN.md` + `FUNCIONES.json` al arrancar; terminar con commit+push. **No** duplicar en Obsidian hasta Fase 2 si el dueño no lo pide ([Anthropic harness](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents)). |

---

## 1) Claude Code — skills, plugins, MCP, hooks (top impacto)

| Nombre | Qué hace | Enlace | Señal (dic-2026) | Para | Costo | Riesgo | Estado |
|--------|----------|--------|------------------|------|-------|--------|--------|
| **Hooks `PreToolUse`/`Stop`** | Enforcement determinista (bloquear rutas, correr tests al parar) | [hooks-guide](https://code.claude.com/docs/en/hooks-guide) | Doc oficial | Claude | Tokens ~0 en hook `command` | Bajo si script es tuyo | Verificado |
| **Skills vs MCP vs Hooks** | Cuándo usar cada capa | [features-overview](https://code.claude.com/docs/en/features-overview) | Doc oficial | Claude | Skills consumen contexto al invocar | Bajo | Verificado |
| **Subagentes custom** | Aislamiento de contexto + `model: haiku\|sonnet\|opus` | [sub-agents](https://code.claude.com/docs/en/sub-agents) | Doc oficial | Claude | Ahorro si haiku en explore | Medio: orden de precedencia modelo | Verificado |
| **commit-commands** | `/commit`, `/commit-push-pr` | [plugin](https://github.com/anthropics/claude-plugins-official) | ~49k★ repo marketplace | Claude | Incluido en suscripción | Medio: puede stagear mal si no revisás | Verificado |
| **code-review** | 4 subagentes paralelos, score ≥80 | [README](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/code-review/README.md) | Anthropic verified | Claude | Alto en tokens por PR | Bajo | Verificado |
| **feature-dev** | Flujo 7 fases con 3 agentes | [marketplace](https://claude.com/marketplace/plugins/feature-dev) | ~256k installs (web) | Claude | Alto en features grandes | Bajo | Verificado |
| **anthropics/skills** | Skills de documentos + ejemplos + spec Agent Skills | [GitHub](https://github.com/anthropics/skills) | ~207k★ | Claude | Repo público Apache-2.0 | Bajo en `document-skills` | Verificado |
| **skill-creator** (plugin) | Evals y optimización de skills | [plugin](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/skill-creator) | En marketplace oficial | Claude | Extra opus en evals | Bajo | Verificado |
| **taches-cc-resources** | Skills: create-hooks, create-mcp-servers, create-subagents | [GitHub](https://github.com/glittercowboy/taches-cc-resources) | Comunidad, 9 skills | Claude | Gratis | **Alto** si instalás sin leer scripts | NO VERIFICADO (código no auditado línea a línea) |
| **Cloud scheduled tasks** | `/schedule` tareas en nube | [routines](https://code.claude.com/docs/en/routines) | Research preview | Claude | Cuenta igual que sesión interactiva | Medio: no reanuda tras límite usage | Verificado |

**MCP útiles cuando exista Flutter:** `dart mcp-server` ([Flutter AI](https://docs.flutter.dev/ai/get-started)), `flutter/agent-plugins` ([GitHub](https://github.com/flutter/agent-plugins)) — ya en `DECISIONES.md` D-11.

---

## 2) Grok Build — skills, MCP, hooks, subagentes

| Nombre | Qué hace | Enlace | Para | Costo | Riesgo | Estado |
|--------|----------|--------|------|-------|--------|--------|
| **Project rules (`AGENTS.md`)** | Reglas de proyecto compartidas | [project rules](https://docs.grok.com/build/features/project-rules) | Grok+Claude | Incluido | Bajo | Verificado |
| **Subagentes** (`.cursor/agents/` o `.grok/agents/`) | Explore/Browser built-in + custom | [subagents](https://docs.grok.com/build/agents-window/subagents) | Grok | Explore usa modelo más rápido | Bajo | Verificado |
| **`[subagents.models]`** | Enrutar explore → modelo barato | [05-configuration](https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/05-configuration.md) | Grok | Ahorro pool semanal X Sub | Bajo | Verificado |
| **`isolation: worktree`** | Subagente en git worktree | [16-subagents](https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/16-subagents.md) | Grok | Incluido | Bajo en rama propia `grok/*` | Verificado |
| **`.cursor/hooks.json`** | `preToolUse`, `beforeMCPExecution`, `stop` | [hooks](https://docs.grok.com/build/agents-window/hooks) | Grok | ~0 en hooks command | Bajo | Parcial |
| **Skills estándar Agent Skills** | `SKILL.md`, carga progresiva | [skills](https://docs.grok.com/build/agents-window/skills) | Grok | Solo al invocar | Bajo | Verificado |
| **Plugins + MCP empaquetados** | `mcp.json` en plugin | [plugins ref](https://docs.grok.com/build/agents-window/reference/plugins) | Grok | Depende servidor | **Alto** si MCP ejecuta binarios ajenos | Parcial |
| **`/goal` + `/deep-research`** | Trabajo multi-ronda con verificación | [modes](https://docs.grok.com/build/modes-and-commands) | Grok | Alto en 4.7 `high` | Bajo | Verificado (docs) |
| **`/loop`** | Recordatorios cada ≥60s, max 50, 7 días | [slash commands](https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/04-slash-commands.md) | Grok | Muchos loops = costly | Medio | Verificado |
| **`/context`, `/usage`** | Medir ventana y pool semanal | [usage](https://docs.grok.com/x-subscription/usage-limits) | Gael+Grok | — | Bajo | Verificado |

**Skills locales en esta máquina:** el harness de Cursor ya carga skills en `~/.cursor/skills-cursor/` (p. ej. `recent-changes`, `source-control`) — útiles para git/PR sin repetir reglas en chat. **NO VERIFICADO** cuáles están activos en cada sesión sin `/plugins`.

---

## 3) Combinar modelos (menos tokens, misma calidad)

| Patrón | Claude Code | Grok Build | Fuente | Estado |
|--------|-------------|------------|--------|--------|
| Fuerte planifica / barato explora | Padre `opus`, subagente `model: haiku`; investigación en subagente | Padre Grok 4.7 `high`, `[subagents.models] explore = composer-2.5-fast` | [CC costs](https://code.claude.com/docs/en/costs), [Grok subagents](https://docs.grok.com/build/agents-window/subagents) | Verificado |
| Fuerte revisa / barato escribe UI | `code-reviewer` sonnet/opus vs implementación sonnet | Composer 2.5 en `lib/ui/borradores/` | `AGENTS.md` | Política equipo |
| No pasar datos por el modelo | Scripts Python en `datos/scripts/` | Igual | D-09 | Verificado |
| **Terceros dentro de Grok** | N/A | **Evitar** (API prepago, sin segunda opinión) | D-12, [usage](https://grok.com/help/models-and-usage/usage-limits) | Verificado |
| Router / Auto | `opusplan` u orden de modelos en subagentes | Classic Auto en Router — **NO VERIFICADO** ahorro vs manual | Grok help (router) | NO VERIFICADO |

---

## 4) Memoria entre sesiones (repo vs Obsidian)

| Enfoque | Pros | Contras | Para equipo Tienda | Estado |
|---------|------|---------|-------------------|--------|
| **`STATE.md` + git + `FUNCIONES.json`** | Ya adoptado; dos IAs sin cuenta compartida | Requiere disciplina de commit | **Recomendado ahora** | Verificado |
| **`DECISIONES.md` append-only** | Auditoría de reglas | Solo texto, no ejecuta | Claude escribe, Grok propone en STATE | Verificado |
| **`MENSAJE_PARA_GROK.md`** | Handoff copy-paste para dueño | Se sobrescribe | **Usar siempre** | Verificado |
| **Obsidian vault** (agent-brain, developer-os) | Grafos, lecciones cross-proyecto | Segundo sistema; riesgo de duplicar repo | **Fase 2 opcional** para Gael, no en repo | [developer-os](https://msolecki.github.io/developer-os/docs/workflow.html) — NO VERIFICADO en uso |
| **Memoria MCP “memory” server** | Recordar hechos en sesión | No reemplaza git; tercero | **No instalar aún** | NO VERIFICADO |

Regla práctica ([Anthropic harness](https://www.anthropic.com/research/effective-harnesses-for-long-running-agents)): memoria = **artefactos pequeños y actuales**, no diarios largos. `STATE.md` por agente evita conflictos ([session-orchestrator](https://github.com/Kanevry/session-orchestrator/blob/main/skills/_shared/state-ownership.md) — patrón similar).

---

## 5) Comunicación Claude ↔ Grok (cuentas distintas)

| Canal | Realista para Gael solo | Costo | Notas | Estado |
|-------|-------------------------|-------|-------|--------|
| **Git + ramas + `STATE.md`** | **Sí** | Bajo | Ya funciona | Verificado |
| **`tareas/grok-NN.md` / `resultados/`** | **Sí** | Bajo | Briefs estructurados | Verificado |
| **PR + `code-review` en GitHub** | **Sí** | Tokens Claude | `gh`/Origin cuando integren | Verificado |
| **A2A (Google)** | **No** (overkill) | Alto ops | Agent Cards, HTTP; para muchos agentes SaaS ([A2A](https://a2a-protocol.org/latest/topics/a2a-and-mcp/)) | Verificado spec; **no recomendado** |
| **MCP como “mensajería”** | **No** | — | MCP es herramientas, no cola entre cuentas | Verificado |
| **Slack/Linear subscribe** (Cursor) | **Tal vez** | Extra | `cursor-subscriptions` en IDE de Gael — notifica a *un* chat local, no a Claude cloud | NO VERIFICADO para este flujo |

**Conclusión:** seguir con **repo como bus de eventos**; A2A solo si automatizan >2 agentes externos.

---

## 6) Límites de uso y reanudación

| Herramienta | Qué funciona (con fuente) | Qué es mitología |
|-------------|---------------------------|------------------|
| **Claude Code terminal** | `autoContinueAtUsageLimit` (default on, v≥2.1.234): espera reset **solo sesión interactiva abierta** ([guía](https://reveneau.com/guides/claude-code-usage-limits/waiting-for-a-reset-and-continuing-automatically)) | No en `-p`, API key, gateway sin login |
| **Claude cloud `/schedule`** | Corre en nube; si usage limit → **rechazado hasta reset**, no pausa/reanuda como terminal ([routines](https://code.claude.com/docs/en/routines)) | Reddit pregunta sin respuesta oficial en hilos — **NO VERIFICADO** auto-continue en nube |
| **Grok Build** | Pool semanal first-party; terceros = crédito prepago ([usage](https://docs.grok.com/x-subscription/usage-limits)) | “Router gratis ilimitado” — NO VERIFICADO |
| **Grok `/goal`** | Pausa si estanca; `/goal resume` | No reemplaza push a git al cerrar laptop |
| **Estrategia equipo** | Commit+push+STATE antes de límite; programar **después** del reset ([D-13](DECISIONES.md)) | Asumir memoria del chat |

---

## 7) Trabajo en equipo (reparto, revisión cruzada)

| Práctica | Detalle | Estado |
|----------|---------|--------|
| Dueño por archivo | Tabla `AGENTS.md` | Verificado |
| Revisor **distinto de familia de modelo** | Grok 4.7 revisa código de Claude; Claude revisa datos/UI Grok | Política D-12 |
| Revisar **implementación**, no solo tests | Evita reward hacking | Verificado (Tarea 0) |
| Máx. 2–3 flujos paralelos | Más allá, Gael no puede revisar | [VibeAtlas](https://vibe-atlas.com/guides/claude-code-parallel-agents/) — NO VERIFICADO número |
| `code-review` plugin | Segunda pasada automatizada en PR | Verificado |
| **`PROXIMO_CHAT.md` / sección STATE** | Entrada rápida próxima sesión | Repo tiene `PROXIMO_CHAT.md` |

---

## Otros hallazgos (por impacto)

1. **Artículo Anthropic “Steering Claude Code”** — árbol CLAUDE.md / skills / hooks / subagents ([claude.com/resources](https://claude.com/resources/articles/steering-claude-code-skills-hooks-rules-subagents-and-more)).
2. **`skill-creator` + evals** — medir si un skill de limpieza de datos realmente reduce errores antes de confiar.
3. **`PreCompact` hook** — snapshot de `STATE.md` antes de compactar ([oh-my-harness](https://github.com/hoya324/oh-my-harness/blob/main/docs/architecture.md)) — **NO VERIFICADO** en Claude Code actual.
4. **Grok `beforeMCPExecution`** — bloquear MCP desconocidos en proyecto financiero.
5. **Suscripciones Cursor** (`subscribe_origin_pr`) — Gael puede enterarse de pushes de Claude sin mirar GitHub todo el día — **NO VERIFICADO** setup Tienda.

---

## Qué NO conviene (ahorro de tiempo)

| Evitar | Por qué |
|--------|---------|
| MCP comunitarios CSV/SQLite sin auditar | D-09; superficie de ataque |
| A2A / colas / agent mesh para 2 IAs | Complejidad >> beneficio |
| Obsidian obligatorio ya | Duplica `STATE`/`DECISIONES`; sumar solo si Gael lo usa diario |
| Modelos terceros en Grok “para probar” | Crédito prepago + sesgo no independiente |
| `code-review` en cada commit | Quemar tokens; usar en PR a `claude/*` |
| Confiar en `CLAUDE.md`/`AGENTS.md` para dinero | Sin hooks/triggers SQLite sigue siendo solo contexto ([memoria CC](https://code.claude.com/docs/en/memory)) |
| Auto `/loop` cada minuto en investigación | 7 días × N loops = ruido y costo |

---

## Sugerencias para Claude (mi lado ya cubre investigación espejo)

1. Escribir `tareas/resultados/02-arsenal-claude.md` con **misma plantilla** (tablas + “instalar ya”) y marcar diferencias.
2. Proponer en arsenal final un **`.claude/hooks.json` mínimo** versionado (cuando exista `test/dinero/`) + skill de proyecto `tienda-dinero` que solo **enlace** reglas, sin duplicar `AGENTS.md`.
3. Instalar **commit-commands** + **feature-dev** en la nube; dejar **code-review** para cuando Grok abra PR desde `grok/ui-datos`.
4. Documentar en `PROXIMO_CHAT.md` hora de reset de usage y si `autoContinueAtUsageLimit` está on.
5. Evaluar plugin **skill-creator** para un skill “limpieza CSV determinista” antes de Fase 2.
6. No ampliar `AGENTS.md` >200 líneas; mover procedimientos a skills ([best practices](https://code.claude.com/docs/en/best-practices)).

---

## Pedido al dueño (X)

Si podés buscar en **grok.com** y pegar en un issue o `tareas/resultados/`:

- `Claude Code hooks PreToolUse 2025 2026 tips`
- `Grok Build subagents worktree best practices`
- `coding agent team git STATE.md workflow`

Así verificamos tips de comunidad que aquí quedaron **NO VERIFICADOS**.