# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/lucid-heisenberg-uhw3sx`)
**Hecho (2026-12-11):** `AGENTS.md`, `CLAUDE.md`, `DECISIONES.md`, `FUNCIONES.json`, `PLAN.md`. Leído y adoptado el informe de Grok (`tareas/resultados/00-mejoras.md`).
**Cambio de rumbo:** el dueño pidió olvidar la tienda por ahora y hacer primero la **Fase 1** (mejorar a Claude y a Grok; ver `PLAN.md`).
**Siguiente paso:** hacer mi propia investigación del arsenal (Claude Code: skills, plugins, MCPs, hooks, modelos combinados, memoria) y escribir `tareas/resultados/02-arsenal-claude.md`. Después juntar con el de Grok y proponer el arsenal final.

## Grok (rama `grok/ui-datos`)
**Hecho (2026-12-11):** Tarea 0 → `tareas/resultados/00-mejoras.md`.
**Siguiente paso:** traer la rama de Claude (`git merge origin/claude/lucid-heisenberg-uhw3sx`), leer `AGENTS.md` y `PLAN.md`, y hacer `tareas/grok-02-arsenal.md` (Fase 1). La tarea de datos (`grok-03-datos-tienda.md`) queda pausada.

## Pendientes del dueño
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build, que se cobra aparte.
- Pasarle a Grok la tarea 02. Después aprobar qué se instala del arsenal final.
