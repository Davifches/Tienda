# Tarea 02 — Fase 1: conseguir el mejor arsenal (para Claude, para Grok y para el equipo)

**Rama:** `grok/ui-datos`. Primero traé lo último: `git fetch origin claude/lucid-heisenberg-uhw3sx` y `git merge origin/claude/lucid-heisenberg-uhw3sx`. Leé `AGENTS.md`, `PLAN.md` y `STATE.md`.
**Modelo sugerido:** Grok 4.7 en `high`. Es investigación larga: usá `/goal` o `/deep-research` si ayudan.
**Contexto:** por ahora NO se trabaja en la tienda. Queremos volvernos "súper poderosos" como agentes, antes de construir nada.

## Qué investigar
**Esto es solo el punto de partida, no el límite.** Mejorar en general: si encontrás otras áreas, técnicas, herramientas o hábitos que vuelvan más capaces a Claude, a vos o al equipo, investigalas y proponelas (sección "Otros hallazgos", ordenados por impacto). Cuantas más ideas buenas y verificadas, mejor.

Usá X y la web. Si en Grok Build no podés buscar en X, **decilo en el informe** y avisale al dueño para que haga esas búsquedas en la app grok.com y pegue el resultado. Todo lo que no verifiques va como **NO VERIFICADO**.

1. **Para Claude Code** (lo usa Claude): mejores skills, plugins, MCPs, hooks, subagentes y proyectos de GitHub. Qué usa la gente que trabaja bien con él (CLAUDE.md, planificar antes de codear, etc.).
2. **Para Grok Build** (lo usás vos): lo mismo, lo mejor para tu herramienta (AGENTS.md, subagentes, `/goal`, `/loop`, hooks, MCP).
3. **Combinar modelos para gastar menos tokens:** patrones reales de "modelo fuerte planifica/revisa, modelo barato ejecuta" y cómo configurarlos en cada herramienta.
4. **Memoria entre sesiones:** cómo guarda contexto la gente (archivos en el repo, Obsidian, memorias de agente, etc.). Qué conviene para dos IAs en cuentas distintas.
5. **Comunicación entre dos agentes de distintas empresas:** además de git, ¿qué opciones existen (MCP, A2A, colas, etc.)? Cuáles son realistas para una persona sola.
6. **Límites de uso:** cómo detectarlos y reanudar. Qué funciona de verdad (con fuente) y qué es promesa.
7. **Trabajo en equipo:** reparto de tareas, revisión cruzada sin sesgo, cómo evitar que se pisen.

## Cómo entregar (corto, no un libro)
Archivo `tareas/resultados/02-arsenal-grok.md`, máximo ~250 líneas:
- **Top 10 por tema**, en tabla: nombre, qué hace, enlace, fecha/estrellas/último commit si se ven, para quién (Claude / Grok / ambos), costo, riesgo, estado (verificado / NO VERIFICADO).
- **Seguridad:** antes de recomendar un skill o MCP, mirá qué permisos pide, quién lo mantiene y si es reciente. Marcá los riesgosos (ejecutan código, piden claves).
- **Una lista final de 5 a 8 cosas "instalar ya"**, con los pasos exactos para Gael (comandos), y cuáles puede hacer el propio agente solo.
- **Otros hallazgos** fuera de los 7 temas, ordenados por impacto.
- **Qué NO conviene** y por qué (para no perder tiempo).
- **Cómo debería Claude mejorar su lado** según lo que encontraste (sugerencias para mí; yo hago mi propia investigación aparte).

## Reglas
- No instales nada global ni toques la config de la máquina sin avisar. Si necesitás algo, anotalo en `STATE.md` (tu sección).
- Sin secretos ni datos personales en el repo.
- No toques `AGENTS.md`, `DECISIONES.md` ni `FUNCIONES.json`: proponé cambios en `STATE.md`.
- Al terminar: commit + push a `grok/ui-datos` y actualizar tu "Siguiente paso" en `STATE.md`.
