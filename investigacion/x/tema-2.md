# Ficha de X, tema 2
(Pegada por el dueño tal como la dio Grok. Sin verificar: ver sección "Verificación de Claude" al final.)

**Tema:** Memoria y continuidad entre sesiones: archivos handoff, plugins de memoria, qué guardar y dónde (Claude Code y Grok Build).
**Fecha:** 12 dic 2026 · **Periodo:** últimos 120 días · **Fuentes:** X + web de confirmación

| # | Nombre | URL | Estrellas/commit | Qué hace | Para quién | Posts X | Riesgos | Costo | Impacto |
|---|---|---|---|---|---|---|---|---|---|
| 1 | claude-mem | https://github.com/thedotmack/claude-mem | ~120k★ | Captura sesiones vía hooks, comprime con modelo observador e inyecta en la siguiente | Claude | https://x.com/HARNESSROUTER/status/2131793531090137371 · https://memu.pro/blog/claude-mem | Consumo extra del observador; sync de pago | Medio | 5 |
| 2 | handoff.md / notas compartidas | https://lotsnotes.com/blog/claude-code-handoff | Guía oct 2026 | Archivo done/broken/next que el agente lee al empezar | Ambos | https://x.com/luongnv89/status/2131795189287080369 | Disciplina manual | ~0 | 5 |
| 3 | supermemory plugin | https://supermemory.ai/blog/claude-code-memory-rehab/ | Plugin | Busca memorias de sesiones anteriores e inyecta | Claude | sin link X independiente | Hosted; cuenta | Medio | 4 |
| 4 | Hark memory mod | https://harkstudio.io/blog/why-claude-code-forgets-between-sessions | Plugin | Brief compacto al inicio; restaura decisiones tras compaction | Claude | sin link X | Early access; Claude Code 2.1.287+ | Bajo | 4 |
| 5 | CLAUDE.md corto + skills | https://code.claude.com/docs | Docs | Instrucciones durables en CLAUDE.md; procedimientos en skills | Claude | https://x.com/AiwithDharmik/status/2131574792998568320 | Se carga cada turno si es largo | ~0 | 5 |
| 6 | Auto memory de Claude Code | Docs Anthropic | Docs | Notas que Claude escribe en ~/.claude/projects/.../memory/ | Claude | supermemory blog | Solo local | ~0 | 3 |
| 7 | Basic Memory (Markdown) | https://brain-tube.com/compare/claude-code-memory-tools | oct 2026 | Memoria en archivos Markdown | Claude | sin link X | Manual | ~0 | 3 |
| 8 | Mem0 plugin | https://brain-tube.com/compare/claude-code-memory-tools | — | Memorias en servicio hosted vía hooks | Claude | sin link X | Hosted; costo | Medio | 3 |
| 9 | Knowledge Graph Memory (oficial) | Docs Claude / MCP | Docs | MCP server de grafo de conocimiento | Claude | sin link X | Setup MCP | Bajo | 3 |
| 10 | Beacon | https://nimbalyst.com/blog/ai-agent-memory-tools-compared/ | nov 2026 | Extrae de historial; multi-harness | Ambos | sin link X | Cloud opcional | Medio | 3 |
| 11 | HarnessRouter + MeMoon | https://x.com/HARNESSROUTER/status/2131793531090137371 | 12 dic 2026 | Memoria unificada entre 32 harnesses | Ambos | mismo post | Nuevo; benchmarks propios | Medio | 4 |
| 12 | AGENTS.md compartido | https://agents.md / docs Grok | Docs | Reglas que leen Claude y Grok | Ambos | posts varios | Mantener corto | ~0 | 5 |
| 13 | /rename + --resume | Docs Claude | Docs | Nombrar y reanudar sesiones | Claude | lotsnotes | Misma máquina | ~0 | 4 |
| 14 | cleanupPeriodDays alto | https://www.excellent.so/research/keep-your-agent-logs-longer-than-your-agent-does | nov 2026 | Extiende retención de transcripts | Claude | link truncado por Grok (dev.to/mohamedaminehamdi/...) | Más disco | ~0 | 3 |
| 15 | Progressive disclosure (claude-mem) | https://memu.pro/blog/claude-mem | Docs | Índice al inicio, detalle bajo demanda | Claude | docs del repo | Requiere mem-search | Bajo | 4 |
| 16 | Handoff con campos fijos | https://www.fabrenhq.com/blog/claude-code-handoff-workflow | jul 2026 | Plantilla goal/files/decisions/tests/blockers/next | Ambos | sin link X | Disciplina | ~0 | 4 |
| 17 | Superpowers handoff | https://github.com/obra/superpowers | ~336k★ | Prácticas de continuidad en su metodología | Claude | posts varios | Más tokens | Alto | 3 |
| 18 | Grok bots / routines | Docs Grok | Docs | Bots de larga vida con memoria propia | Grok | sin link | Solo entorno Grok | Bajo | 4 |
| 19 | STATE.md por sección | Práctica común | — | Cada agente escribe solo su sección | Ambos | sin link X | Convención | ~0 | 4 |
| 20 | mem-search skill | https://github.com/thedotmack/claude-mem | Repo | Consulta historial en lenguaje natural | Claude | docs del repo | Depende de claude-mem | Bajo | 4 |
| 21 | Cloud sync claude-mem | https://memu.pro/blog/claude-mem | Docs | Sync de pago (cmem.ai Pro) | Claude | docs | De pago | Medio | 3 |
| 22 | /import entre agentes | Docs Claude / Codex | Docs | Importa setup y chats de otros CLIs | Ambos | lotsnotes | Limitado (50 chats / 30 días) | ~0 | 3 |
| 23 | Decision guard (Hark) | https://harkstudio.io/blog/why-claude-code-forgets-between-sessions | Plugin | Allow/Stop antes de editar archivos cubiertos | Claude | sin link X | Early access | Bajo | 3 |
| 24 | Compact brief al inicio | Hark / supermemory | Plugins | Resumen compacto de decisiones al SessionStart | Claude | docs | Depende del plugin | Bajo | 4 |
| 25 | Notas en el repo (handoff.md) | Práctica | — | Todo lo necesario vive en el repo | Ambos | lotsnotes | Actualizar siempre | ~0 | 5 |

## TOP 10 (Grok)
1 handoff.md en repo · 2 CLAUDE.md+AGENTS.md cortos · 3 claude-mem · 4 /rename+--resume · 5 supermemory o Hark · 6 progressive disclosure/mem-search · 7 STATE.md por sección · 8 HarnessRouter+MeMoon · 9 cleanupPeriodDays · 10 Grok bots

## 5 trucos (literal)
1. "Al terminar la sesión larga: escribí handoff.md con: done / broken / next. Empieza la próxima sesión leyendo ese archivo."
2. "Mantener CLAUDE.md / AGENTS.md < 200 líneas. El resto va a skills o handoff.md."
3. "/plugin install claude-mem" (o npx claude-mem install) y usar el skill mem-search.
4. "claude -n 'nombre-tarea' && claude --resume nombre-tarea"
5. "Escribí solo tu sección en STATE.md. No toques la del otro agente."

## Qué NO pudo confirmar Grok
Costo real del observador de claude-mem · estabilidad de supermemory/Hark · memoria de Grok bots fuera de la computadora · stars exactas · si /import basta para retomar trabajo complejo.

## Verificación de Claude (12 dic 2026)
- **NO VERIFICADO (todas las filas):** la red de la sesión de Claude bloquea x.com y los blogs citados; no se pudo abrir ningún link ni leer estrellas.
- Filas que son prácticas/convención propia y no hallazgos de X: 12, 19, 25 (y 5 si no hay post independiente).
- Duplicados: 2/16/25 (handoff), 15/20 (claude-mem), 1/21 (claude-mem).
- Stars de claude-mem (~120k) y superpowers (~336k): sospechosas, NO VERIFICADO.
- Pendiente: la sesión local (laptop) debe abrir los links.
