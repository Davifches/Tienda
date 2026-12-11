# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/lucid-heisenberg-uhw3sx`)
**Hecho (2026-12-11):** `AGENTS.md`, `CLAUDE.md`, `DECISIONES.md`, `FUNCIONES.json` y `tareas/grok-01.md`. Leído el informe de Grok (`tareas/resultados/00-mejoras.md`) y adoptado casi todo (ver `DECISIONES.md`).
**Bloqueado / sin verificar:** no hay Flutter ni Android SDK instalados en la nube todavía; falta confirmar que el build funciona ahí.
**Siguiente paso:** esperar el visto bueno del dueño al plan, luego instalar y verificar Flutter + Android SDK, crear el proyecto y el esquema Drift (con triggers append-only y sus tests en `test/dinero/`).

## Grok (rama `grok/ui-datos`)
**Hecho (2026-12-11):** Tarea 0 → `tareas/resultados/00-mejoras.md`.
**Siguiente paso:** traer la rama de Claude (`git merge origin/claude/lucid-heisenberg-uhw3sx`), leer `AGENTS.md` y hacer `tareas/grok-01.md`.

## Pendientes del dueño
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build, que se cobra aparte.
- Dar el visto bueno al plan para empezar la app.
