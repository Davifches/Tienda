# Mensajes para Grok (son 2: A va en Cursor, B va en grok.com)

## A) Pegar en Cursor (Grok Build)
Traé la rama de Claude: `git fetch origin claude/wonderful-faraday-krju3r` y `git merge origin/claude/wonderful-faraday-krju3r`. Leé `AGENTS.md`, `PLAN.md`, `STATE.md` e `investigacion/README.md`.
NO uses `x_search` (no anda en Cursor). Yo voy a investigar X en grok.com y te voy a pegar acá la ficha que salga. Cuando la pegue: guardala tal cual en `investigacion/x/AAAA-MM-DD-tema.md`, hacé commit + push en `grok/ui-datos`, y escribí en tu sección de `STATE.md` qué propones aplicar (marcando NO VERIFICADO lo que no confirmes en la fuente). Después seguí con `tareas/grok-02-arsenal.md`.

## B) Pegar en grok.com (chat nuevo, modo DeepSearch/Think)
Investiga en X (últimos 90 días) sobre: "Claude Code skills, hooks y memoria entre sesiones".
Prioriza posts de gente que construye (no hype), con ejemplos concretos.
Devuelve SOLO esta ficha, en español, máx. 400 palabras:
- Consenso (3-5 puntos) — cada uno con link al post y fecha
- Problemas comunes / quejas — con link
- Alternativas mencionadas — con link
- Trucos accionables (prompts, configs, comandos) — copiados literal, con link
- Desacuerdos o dudas
- Qué NO pudiste confirmar
Reglas: no inventes links ni citas; si no hay evidencia, di "sin evidencia". Distingue opinión de dato.

## Paso a paso (dueño)
1. Cursor → chat con Grok → pegar mensaje A. Esperar que termine.
2. Abrir grok.com → chat nuevo → pegar mensaje B → copiar la respuesta completa.
3. Volver a Cursor (mismo chat de Grok) → pegar: "Ficha de X, tema: claude-skills:" + la respuesta.
4. Grok la guarda y hace commit + push.
5. Abrir sesión de Claude: "Leé STATE.md y verificá la ficha nueva en investigacion/x/".
Repetir con otro tema de `investigacion/cola.md` una vez por semana.
