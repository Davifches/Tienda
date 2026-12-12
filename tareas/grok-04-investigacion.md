# Tarea 04 — Investigación profunda del lado Grok (reemplaza a la 02 si aún no la cerraste)
**Rama:** `grok/ui-datos`. Primero: `git fetch origin claude/wonderful-faraday-krju3r` y `git merge origin/claude/wonderful-faraday-krju3r`. Leé `AGENTS.md`, `STATE.md` y `tareas/resultados/02-arsenal-claude.md`.
**Modelo:** Grok 4.7 `high`. Todo lo no verificado = **NO VERIFICADO**. Entrega en `tareas/resultados/04-grok.md` (máx. ~200 líneas) + commit + push.

## A. Verificar con docs OFICIALES de xAI (docs.grok.com, grok.com/news) — cada ítem: VERIFICADO + link, o NO VERIFICADO
1. ¿Grok Build lee `AGENTS.md` y `CLAUDE.md`? ¿Y skills desde `.claude/skills/`? **Probalo de verdad**: creá `.claude/skills/prueba/SKILL.md` en una rama temporal y comprobá si la ves. Esto decide si compartimos una sola carpeta de skills.
2. Hooks de Grok Build: formato real, eventos (PreToolUse, etc.), cómo bloquear una acción. Escribí un hook de ejemplo que bloquee editar `test/dinero/` y probalo.
3. Subagentes: cómo fijar `model` en su definición (para no heredar el caro). Ejemplo funcionando.
4. Composer 2.5 vs Grok 4.7: precios/límites reales, cuándo usar cada uno. Mostrá tu `/usage` de esta tarea.
5. Límites de uso del plan y cómo reanudar. ¿Qué es `/goal` y `/loop` exactamente? ¿Sirven para trabajar casi continuo?
6. `x_search`: probá de nuevo y reportá el error exacto. Probá también el CLI standalone (ver `investigacion/README.md`). Resultado: funciona sí/no.

## B. Mejoras del equipo (proponé 10, ordenadas por impacto/esfuerzo)
Qué cambiarías vos en `AGENTS.md`, `STATE.md` y en cómo nos pasamos trabajo. Cada una con: problema que viste, cambio exacto, costo.

## C. Cola de investigación en X (la hace el dueño en grok.com)
Dejá en `investigacion/cola.md` los temas ya ordenados (están en `investigacion/prompt-grokcom.md`). Cuando el dueño te pegue una "Ficha de X, tema N", guardala en `investigacion/x/AAAA-MM-DD-tema-N.md`, sin editarla, y marcá cuántas filas traen link. Las filas sin link no se usan.

## Se considera hecho si
Cada ítem de A tiene VERIFICADO/NO VERIFICADO con evidencia (comando, captura o link), B tiene 10 propuestas, y hay commit + push.
Reglas: sin secretos ni datos personales; no toques `AGENTS.md`/`DECISIONES.md`/`FUNCIONES.json` (proponé en `STATE.md`).
