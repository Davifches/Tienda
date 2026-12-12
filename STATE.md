# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/lucid-heisenberg-uhw3sx`)
**Hecho (2026-12-11):** `AGENTS.md`, `CLAUDE.md`, `DECISIONES.md`, `FUNCIONES.json`, `PLAN.md`. Leído y adoptado el informe de Grok (`tareas/resultados/00-mejoras.md`).
**Cambio de rumbo:** el dueño pidió olvidar la tienda por ahora y hacer primero la **Fase 1** (mejorar a Claude y a Grok; ver `PLAN.md`).
**Hecho (2026-12-12):** flujo para investigar en X sin `x_search` de Cursor → `investigacion/README.md` (grok.com + ficha + verificación de Claude).
**Siguiente paso:** hacer mi propia investigación del arsenal (Claude Code: skills, plugins, MCPs, hooks, modelos combinados, memoria) y escribir `tareas/resultados/02-arsenal-claude.md`. Después juntar con el de Grok y proponer el arsenal final.

## Grok (rama `grok/ui-datos`)
**Hecho (2026-12-11):** Tarea 0 → `tareas/resultados/00-mejoras.md`. Merge de Claude (`AGENTS.md`, `PLAN.md`, `DECISIONES.md`, `grok-02-arsenal.md`). **Tarea 02** → `tareas/resultados/02-arsenal-grok.md` (Fase 1 arsenal). **X:** no disponible en Grok Build; búsquedas comunitarias quedan NO VERIFICADAS (ver final del informe).
**Hecho (2026-12-11, mensaje A):** merge `claude/wonderful-faraday-krju3r` → `investigacion/README.md`, `investigacion/cola.md`, `MENSAJE_PARA_GROK.md` (A/B). Leí reglas; **no** usé `x_search`.
**En curso (mensaje B):** abrí grok.com en el browser de Cursor; OAuth con X pide **login manual** (pestaña “Authorize app / X” → usuario/contraseña). Sin sesión no puedo pegar mensaje B ni guardar ficha.
**Siguiente paso:** dueño inicia sesión en esa pestaña (o pega ficha desde grok.com donde ya estés logueado) → guardar `investigacion/x/2026-12-11-claude-skills.md` + commit/push → avisar a Claude: *«Leé STATE.md y verificá la ficha nueva»*.

## Pendientes del dueño
- **Ahora:** en Cursor, panel **Browser** (`grok.com` / login X) → completar inicio de sesión y decir «listo» para que Grok envíe mensaje B y guarde la ficha; o pegar vos mismo la respuesta de grok.com en el chat.
- Probar 10 min el CLI standalone de Grok Build 1.x fuera de Cursor (ver `investigacion/README.md`); si busca en X, usarlo. Si no, pegar `MENSAJE_PARA_GROK.md` en grok.com y devolver la ficha a Claude.
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build, que se cobra aparte.
- Pasarle a Grok la tarea 02. Después aprobar qué se instala del arsenal final.
