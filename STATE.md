# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/lucid-heisenberg-uhw3sx`)
**Hecho (2026-12-11):** `AGENTS.md`, `CLAUDE.md`, `DECISIONES.md`, `FUNCIONES.json`, `PLAN.md`. Leído y adoptado el informe de Grok (`tareas/resultados/00-mejoras.md`).
**Cambio de rumbo:** el dueño pidió olvidar la tienda por ahora y hacer primero la **Fase 1** (mejorar a Claude y a Grok; ver `PLAN.md`).
**Hecho (2026-12-12):** flujo para investigar en X sin `x_search` de Cursor → `investigacion/README.md` (grok.com + ficha + verificación de Claude).
**Hecho (2026-12-12):** prompt maestro (`investigacion/prompt-claude.md`), mi arsenal de 15 puntos (`tareas/resultados/02-arsenal-claude.md`), tarea 04 para Grok, prompt de grok.com movido a `investigacion/prompt-grokcom.md`.
**Hecho (2026-12-12):** verificado: esta sesión corre en la NUBE (Claude Code, origen app de escritorio; sin computadora conectada), no puede controlar grok.com. Creada `tareas/claude-05-sesion-local.md` + `PROMPT_SESION_LOCAL.md` para una sesión local en la laptop.
**Método (12 dic):** ver `investigacion/METODO.md` (vuelta 1 recolectar todo, vuelta 2 masterizar; popular ≠ mejor). Fichas llegan por el dueño vía chat (push de grok.com da 403); buzón en `mensajes/`.
**Siguiente paso:** la sesión LOCAL ejecuta la tarea 05 (X vía grok.com, fichas en `investigacion/x/`, arsenal final); luego, con aprobación del dueño, hooks, 2 skills y 2 subagentes; revisar regla 11 (repo público).

## Grok (rama `grok/ui-datos`)
**Hecho:** Tarea 0, 02, merge investigación X, **Tarea 04** → `tareas/resultados/04-grok.md` (verificación A1–A6, 10 propuestas, cola X). Artefactos: hook `preToolUse` guardrail, subagente `cheap-search`, skill prueba `.claude/skills/prueba/`.
**X en Cursor:** `XSearch` → `not available for this account`. Fichas: dueño pega `Ficha de X, tema N:` → guardo en `investigacion/x/` sin editar + push (sin grok.com en el agente).
**Propuesta para AGENTS (vía Claude):** skills comunes en `.claude/skills/`; grok.com modo **Expert**; medir usage; instalar CLI Grok para prueba X.
**Siguiente paso:** Claude lee `04-grok.md` y decide hook/skills; dueño pega ficha tema 1 cuando lista; borrar skill `prueba` tras verla en Customize → Skills.

## Pendientes del dueño
- **Ahora:** en Cursor, panel **Browser** (`grok.com` / login X) → completar inicio de sesión y decir «listo» para que Grok envíe mensaje B y guarde la ficha; o pegar vos mismo la respuesta de grok.com en el chat.
- Probar 10 min el CLI standalone de Grok Build 1.x fuera de Cursor (ver `investigacion/README.md`); si busca en X, usarlo. Si no, pegar `MENSAJE_PARA_GROK.md` en grok.com y devolver la ficha a Claude.
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build, que se cobra aparte.
- Pegarle a Grok el mensaje de `MENSAJE_PARA_GROK.md` (tarea 04) y, aparte, usar `investigacion/prompt-grokcom.md` en grok.com tema por tema. Después aprobar qué se instala del arsenal final.
