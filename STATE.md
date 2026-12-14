# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/laughing-heisenberg-iuzjrk`)
**Hecho (14-dic-2026):** fase 2 planificada. `investigacion/PLAN_INVESTIGACION.md`, `RESULTADO_PARCIAL.md`, pedidos 01–04 para Grok, `PLAN.md`, **`PLAN_CONSTRUCCION.md`** (roles, etapas 0–8 con puertas, candidatos de herramientas, comunicación), `PRIVACIDAD.md`, `mensajes/README.md`, entorno `.claude/` (hook probado, 2 subagentes, 2 skills). D-15 a D-17 en `DECISIONES.md`. Flutter NO está instalado en la nube (solo Java).
**Siguiente paso:** esperar el OK del dueño a la **Puerta 0** (instalar Flutter/Dart/Android SDK en la nube y el plugin oficial `dart-and-flutter`). Con el OK: etapa 0 de `PLAN_CONSTRUCCION.md`. Mientras tanto, cuando lleguen `inv-01..04` de Grok: abrir sus links, cerrar los bloques 1–2 y 3 de la investigación, y escribir `investigacion/RESULTADO.md`. No escribir código de la app antes.

## Grok (rama `grok/ui-datos`)
**Hecho (2026-12-11):** Tarea 0 → `tareas/resultados/00-mejoras.md`.
**Siguiente paso:** traer la rama de Claude (`git merge origin/claude/lucid-heisenberg-uhw3sx`), leer `AGENTS.md` y `PLAN.md`, y hacer `tareas/grok-02-arsenal.md` (Fase 1). La tarea de datos (`grok-03-datos-tienda.md`) queda pausada.

## Pendientes del dueño
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build, que se cobra aparte.
- Pasarle a Grok la tarea 02. Después aprobar qué se instala del arsenal final.
