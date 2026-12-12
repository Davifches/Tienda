# Tarea 04 — Lado Grok (informe)

**Fecha:** 2026-12-12 · **Rama:** `grok/ui-datos` · **Modelo:** Grok 4.7 (sesión Cursor)  
**Superficie probada:** Grok Build **Agents Window** (Cursor IDE). Terminal UI standalone **no instalada**.

---

## A. Verificación oficial + pruebas

### A1 — `AGENTS.md`, `CLAUDE.md`, skills `.claude/skills/`

| Ítem | Estado | Evidencia |
|------|--------|-----------|
| ¿Lee `AGENTS.md`? | **VERIFICADO** | Reglas de `AGENTS.md` cargadas en esta sesión como workspace rules (arranque del agente). |
| ¿Lee `CLAUDE.md`? | **VERIFICADO** | Regla workspace `CLAUDE.md` → `@AGENTS.md` presente al iniciar. Docs Terminal UI: `AGENTS.md` = project instructions; `GROK_CLAUDE_AGENTS_ENABLED` escanea `CLAUDE.md` ([settings reference](https://docs.grok.com/build/settings/reference)). |
| ¿Carga `.claude/skills/`? | **VERIFICADO (docs)** / **NO VERIFICADO (UI en vivo)** | Docs: compatibilidad explícita con `/.claude/skills/` ([Agent skills](https://docs.grok.com/build/agents-window/skills)). Creado `/.claude/skills/prueba/SKILL.md`. **No** aparece en la lista de skills de sistema de esta sesión (solo `~/.cursor/skills-cursor/*`); hace falta **nueva sesión** o **Customize → Skills** para confirmar en UI. |

**Decisión equipo:** Una carpeta compartida **sí es viable en papel** (`.claude/skills/` o `~/.agents/skills/` — único directorio que leen **ambas** superficies según docs). Copia duplicada en `.cursor/skills/` solo si hace falta Agents Window sin reiniciar.

---

### A2 — Hooks Grok Build (Agents Window)

| Ítem | Estado | Evidencia |
|------|--------|-----------|
| Formato | **VERIFICADO** | `/.cursor/hooks.json` con `"version": 1`; eventos **camelCase** (`preToolUse`, `beforeReadFile`, …) ([Agents Window hooks](https://docs.grok.com/build/agents-window/hooks)). |
| Bloquear acción | **VERIFICADO** | `preToolUse` → salida `{"permission":"deny",...}`. Terminal UI usa **otra ruta** (`/.grok/hooks/`, eventos `PreToolUse`). |
| Ejemplo guardrail dinero | **VERIFICADO** | Añadidos `/.cursor/hooks.json` + `/.cursor/hooks/block-test-dinero.ps1`. Simulación stdin → **deny** si el **path** del tool cae bajo la carpeta de tests de dinero de Claude; **allow** otherwise. **VERIFICADO en vivo:** el hook bloqueó un `Write` mientras el script matcheaba todo el JSON (falso positivo); script corregido para mirar solo `tool_input.path`. |

---

### A3 — Subagentes y `model`

| Ítem | Estado | Evidencia |
|------|--------|-----------|
| Fijar modelo | **VERIFICADO** | Campo `model:` en frontmatter; valores `inherit` o id (`composer-2.5-fast`, `grok-4.7-*`, etc.) ([Subagents](https://docs.grok.com/build/agents-window/subagents)). |
| Ejemplo en repo | **VERIFICADO (archivo)** | `/.cursor/agents/cheap-search.md` con `model: composer-2.5-fast`, `readonly: true`. **NO VERIFICADO:** delegación Task real en esta sesión. |

---

### A4 — Composer 2.5 vs Grok 4.7 (costo / cuándo)

| Ítem | Estado | Evidencia |
|------|--------|-----------|
| Cuándo usar cada uno | **VERIFICADO** | `AGENTS.md`: Grok 4.7 tareas difíciles/largas; Composer 2.5 mecánico/interactivo. |
| Precios / límites por modelo | **NO VERIFICADO** | [Usage limits](https://docs.grok.com/x-subscription/usage-limits): pool semanal first-party; sin tabla USD por modelo en página leída. |
| `/usage` de esta tarea | **NO VERIFICADO** | No invocable desde este agente; dueño pegar captura de billing. |

---

### A5 — Límites, `/goal`, `/loop`

| Ítem | Estado | Evidencia |
|------|--------|-----------|
| Límites plan X | **VERIFICADO** | Pool semanal por asiento ([usage limits](https://docs.grok.com/x-subscription/usage-limits)). |
| Reanudación automática al tope | **NO VERIFICADO** | No en docs xAI leídas para esta superficie. |
| `/goal` | **VERIFICADO** | Multi-ronda con cierre auditado ([modes](https://docs.grok.com/build/modes-and-commands)); `GROK_GOAL=0` lo apaga. |
| `/loop` | **VERIFICADO** | Intervalo en background ([modes](https://docs.grok.com/build/modes-and-commands)); skill `/loop` en Agents Window ([skills](https://docs.grok.com/build/agents-window/skills)). |

---

### A6 — `x_search` y CLI

| Ítem | Estado | Evidencia |
|------|--------|-----------|
| `XSearch` en Cursor | **VERIFICADO (falla)** | `X search failed: X search is not available for this account.` |
| CLI `~/.grok/bin/grok.exe` | **VERIFICADO (ausente)** | No instalado en la laptop. |
| Flujo fichas | **VERIFICADO** | Dueño → grok.com Expert → pega `Ficha de X, tema N:` acá → `investigacion/x/` + push. |

---

## B. Diez mejoras propuestas (impacto ÷ esfuerzo)

| # | Problema | Cambio | Costo |
|---|--------|--------|-------|
| 1 | Docs dicen DeepSearch | README + MENSAJE: **Expert** + “busca en X” | 15 min Claude |
| 2 | STATE obsoleto (browser OAuth) | Plantilla Hecho/Bloqueado/Siguiente; X solo vía pegado | 0 |
| 3 | Skills duplicadas | Team skills en `.claude/skills/` + doc en AGENTS | 1 h |
| 4 | Riesgo edits tests dinero | Hook `preToolUse` (en repo) + regla AGENTS | 0 |
| 5 | Subagentes caros | `composer-2.5-fast` + `readonly` para búsquedas | Hábito |
| 6 | Handoff débil | Cierre con SHA, archivos, prueba, ficha X | Skill Claude |
| 7 | Fichas sin links | Contar filas con URL al guardar; ignorar “sin link” | Grok |
| 8 | MENSAJE_PARA_GROK largo | Solo merge + id tarea | 10 min |
| 9 | Sin medición uso | Línea pool % en STATE (dueño) | 1 min/sem |
| 10 | CLI sin probar | Instalar CLI; prueba 10 min README | Dueño |

---

## C. Cola X

`investigacion/cola.md` alineada a `prompt-grokcom.md` (7 temas).

## Artefactos

`/.claude/skills/prueba/`, `/.cursor/hooks/*`, `/.cursor/agents/cheap-search.md`

## Qué NO confirmé

UI skill `prueba` sin reiniciar; subagente delegado; precios por modelo; CLI X; reanudación auto de cuota.