# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/laughing-heisenberg-iuzjrk`)
**Hecho (14-dic-2026):** fase 2 empezada. Leído el repo y las ramas más nuevas (`claude/wonderful-faraday-krju3r` tiene `investigacion/` y `mensajes/` de la fase 1). Respuestas del dueño recogidas. Guardados: `investigacion/PLAN_INVESTIGACION.md`, 3 pedidos en `investigacion/grok/`, `PLAN.md` con dueño por tarea y archivo, `MENSAJE_PARA_GROK.md`. Quitado el nombre de pila del dueño de `PLAN.md`.
**Siguiente paso:** (1) hacer yo los bloques 3 a 6 del plan (oficio de construcción, tecnología, datos y dinero, costos) con docs oficiales y un link por dato; (2) cuando Grok devuelva `inv-01..03`, verificar sus links y cerrar los bloques 1 y 2; (3) escribir `investigacion/RESULTADO.md` con un elegido por bloque y su nivel de evidencia, y pasar las decisiones a `DECISIONES.md`. No escribir código de la app hasta que el dueño apruebe.

## Grok (rama `grok/ui-datos`)
**Hecho (2026-12-11):** Tarea 0 → `tareas/resultados/00-mejoras.md`.
**Siguiente paso:** traer la rama de Claude (`git merge origin/claude/lucid-heisenberg-uhw3sx`), leer `AGENTS.md` y `PLAN.md`, y hacer `tareas/grok-02-arsenal.md` (Fase 1). La tarea de datos (`grok-03-datos-tienda.md`) queda pausada.

## Pendientes del dueño
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build, que se cobra aparte.
- Pasarle a Grok la tarea 02. Después aprobar qué se instala del arsenal final.
