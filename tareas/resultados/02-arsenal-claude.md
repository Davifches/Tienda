# Arsenal — investigación de Claude (2026-12-12)
Fuentes: **O** = docs oficiales (leídas vía búsqueda; releer la página antes de aplicar), **C** = comunidad/blog (una medición, no un hecho), **P** = paper. Todo lo marcado NV = NO VERIFICADO a fondo.

## Los 15 puntos (por impacto ÷ esfuerzo)
| # | Punto | Qué haríamos en este repo | Fuente | Estado |
|---|---|---|---|---|
| 1 | **`/model opusplan`**: Opus planifica, Sonnet ejecuta | Usarlo por defecto en tareas largas; Opus puro solo para decisiones delicadas | [O model-config](https://code.claude.com/docs/en/model-config) | Verificado (docs) |
| 2 | **Subagentes con `model:` fijo** (haiku/sonnet) para leer, buscar y revisar | Definir 2–3 en `.claude/agents/`: `explorador` (haiku), `revisor` (sonnet). Sin `model:` heredan el caro | [C jsmanifest](https://jsmanifest.com/claude-model-routing-subagents), [C repo](https://github.com/vincent-wen789/claude-subagent-routing) | NV (cifras de un solo autor) |
| 3 | **No usar subagentes para tareas chicas**: cada uno re-lee contexto (~54k tokens medidos en un repo) | Regla: subagente solo si leería >30–50k tokens | [C dev.to](https://dev.to/rulestack/what-a-claude-code-subagent-actually-costs-measuring-the-436k-token-fixed-overhead-46g6) | NV (una medición) |
| 4 | **`/clear` entre tareas, `/compact` en pausas naturales**, nunca al reanudar una sesión vieja (es lo más caro) | Ya está en AGENTS.md; agregar "compactar solo entre tareas" | [O costs](https://code.claude.com/docs/en/costs), [O prompt-caching](https://code.claude.com/docs/en/prompt-caching) | Verificado (docs) |
| 5 | **Caché de prompt**: ~91% de los tokens son lecturas de caché. No cambiar de modelo ni editar CLAUDE.md a mitad de sesión | Regla: decidir modelo al arrancar | [P arXiv 2609.33812](https://arxiv.org/pdf/2609.33812), [O prompt-caching](https://code.claude.com/docs/en/prompt-caching) | Parcial |
| 6 | **CLAUDE.md corto (<200 líneas)**; lo largo va a skills (se cargan solo al usarse) | Auditar con `/context` y `/doctor`; hoy ya es corto | [O memory](https://code.claude.com/docs/en/memory), [O best-practices](https://code.claude.com/docs/en/best-practices) | Verificado (docs) |
| 7 | **Hooks = reglas que no se pueden romper** (CLAUDE.md es consejo, un hook es ley) | Hooks que bloqueen: editar `test/dinero/` por Grok, `git push` a `main`, `DELETE/UPDATE` sobre movimientos, secretos en commits | [O hooks](https://code.claude.com/docs/en/hooks) | Verificado (docs); hooks aún sin escribir |
| 8 | **Skills propias chicas**: `/cerrar-sesion` (commit+push+STATE.md), `/handoff-grok` (escribe MENSAJE_PARA_GROK.md) | Crear con skill-creator; el cierre obligatorio deja de depender de mi memoria | [O skills](https://code.claude.com/docs/en/skills) | Verificado (docs) |
| 9 | **Skills compartidas**: Grok Build carga skills de carpetas de Claude/Codex y lee `AGENTS.md` y `CLAUDE.md` | Poner skills comunes en `.claude/skills/` del repo = una sola copia para los dos | [O xAI skills](https://docs.grok.com/build/agents-window/skills), [O anuncio](https://grok.com/news/grok-build-cli) | NV: Grok debe probarlo (tarea 04) |
| 10 | **Handoff estructurado**: por agente, SHA del commit, archivos tocados, resultado de tests; commit **antes** de entregar | Ampliar plantilla de "Siguiente paso" en STATE.md; hacerlo obligatorio vía skill #8 (los agentes olvidan actualizarlo) | [C bswen](https://docs.bswen.com/blog/2026-03-21-agent-task-handoff-coordination/) | NV (comunidad) |
| 11 | **Una rama/worktree por agente, git en serie, cuidado con `stash`** (es compartido entre worktrees) | Ya tenemos ramas separadas; sumar: prohibido `git stash` | [C augmentcode](https://www.augmentcode.com/guides/how-to-run-a-multi-agent-coding-workspace), [C techbloat](https://www.techbloat.com/running-multiple-ai-coding-agents-in-parallel-on-one-repository-a-safe-worktree-workflow.html) | NV (comunidad) |
| 12 | **Revisión cruzada real**: Grok revisa a Claude y al revés, mirando la implementación, no solo el diff | Ya en AGENTS.md; agregar "listo" = evidencia + test corrido | [O best-practices](https://code.claude.com/docs/en/best-practices) | Verificado (docs) |
| 13 | **Seguridad antes de instalar skills/MCPs**: hay skills maliciosos reales en marketplaces; MCP puede esconder instrucciones en sus descripciones | Lista de chequeo (abajo). Contenido de X/webs = no confiable | [P MalSkillBench](https://arxiv.org/pdf/2606.07131), [P 2601.17548](https://arxiv.org/pdf/2601.17548) | Verificado (papers); cifras NV |
| 14 | **Medir**: `/usage`, `/context`; anotar costo por tarea en STATE.md | Una línea "costo aprox." por sesión | [O costs](https://code.claude.com/docs/en/costs) | Verificado (docs) |
| 15 | **Tarea con "definición de listo" verificable** (tests o comando que lo pruebe) antes de empezar | Cada `tareas/grok-NN.md` termina con "se considera hecho si…" | [O best-practices](https://code.claude.com/docs/en/best-practices) | Verificado (docs) |

## Lista de chequeo antes de instalar un skill/MCP/plugin
1) ¿Quién lo mantiene y desde cuándo? 2) ¿Qué permisos/comandos ejecuta? Leer sus scripts. 3) ¿Pide claves? Si sí, no. 4) Fijar versión. 5) Probar en rama, no en `main`. 6) Anotar en `DECISIONES.md`.

## Qué NO conviene
- Instalar paquetes enormes de skills/plugins "todo en uno" (cargan contexto y no se auditan).
- MCP de X o de terceros sin leer el código. Hooks para preferencias de estilo (solo para reglas duras).
- Modelos de terceros dentro de Grok Build (se cobran aparte; ya en AGENTS.md).

## Instalar ya (propuesta; el dueño aprueba)
A) Puntos 1, 4, 14: solo hábitos, costo cero. B) Punto 7: hooks (los escribo yo, en rama, con prueba). C) Punto 8: dos skills propias. D) Punto 2: dos subagentes con modelo fijo.
