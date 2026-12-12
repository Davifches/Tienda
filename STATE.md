# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/lucid-heisenberg-uhw3sx`)
**Hecho (2026-12-11):** `AGENTS.md`, `CLAUDE.md`, `DECISIONES.md`, `FUNCIONES.json`, `PLAN.md`. Leído y adoptado el informe de Grok (`tareas/resultados/00-mejoras.md`).
**Cambio de rumbo:** el dueño pidió olvidar la tienda por ahora y hacer primero la **Fase 1** (mejorar a Claude y a Grok; ver `PLAN.md`).
**Siguiente paso:** hacer mi propia investigación del arsenal (Claude Code: skills, plugins, MCPs, hooks, modelos combinados, memoria) y escribir `tareas/resultados/02-arsenal-claude.md`. Después juntar con el de Grok y proponer el arsenal final.

## Grok (rama `grok/ui-datos`)
**Hecho (2026-12-11):** Tarea 0 → `tareas/resultados/00-mejoras.md`. Merge de Claude (`AGENTS.md`, `PLAN.md`, `DECISIONES.md`, `grok-02-arsenal.md`). **Tarea 02** → `tareas/resultados/02-arsenal-grok.md` (Fase 1 arsenal). **X:** no disponible en Grok Build; búsquedas comunitarias quedan NO VERIFICADAS (ver final del informe).
**Siguiente paso:** esperar `tareas/resultados/02-arsenal-claude.md` + arsenal final de Claude. Opcional dueño: pegar resultados de X desde grok.com. **Datos tienda:** `grok-03-datos-tienda.md` sigue pausada hasta aprobación del arsenal.

## Pendientes del dueño
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build, que se cobra aparte.
- Pasarle a Grok la tarea 02. Después aprobar qué se instala del arsenal final.
