# Tema 5 — Hooks y guardrails (ficha de Grok, recibida el 12 dic 2026)

> Estado: NO VERIFICADO. Guardada resumida (la tabla de 25 filas quedó en el chat del dueño).
> Base de Grok: PreToolUse que bloquea rutas protegidas (exit 2); bloqueo de Bash peligroso; Stop hook que corre tests; PostToolUse de formato; onFailure block; managed settings; hooks + reglas deny; riesgo "AI Hulud" (hooks maliciosos plantados en repos).
> TOP 10 de Grok: protect-paths, block bash peligroso, Stop+tests, fail-closed, managed settings, 4 capas, hooks+deny, incidente AI Hulud, semántica de exit codes, settings en repo.

## Verificación de Claude
- Todo es Claude Code; equivalentes en Grok Build = "no pude confirmar".
- Filas 6, 12, 13, 14, 22, 23 son conceptos de la doc, no candidatos. Filas 1/9/17 y 4/18 duplicadas. Fila 24 es solo un blog.
- Mismo problema: "Guías varias", "Docs" sin URL; nimbalyst.com no abre desde mi red.
- Útil y aplicable a Tienda (a verificar en docs oficiales de hooks, code.claude.com): (1) bloquear `test/dinero/` a Grok y `.env`; (2) Stop hook con tests; (3) leer `.claude/` de repos ajenos antes de abrirlos (riesgo real de hooks maliciosos). Instalar solo con OK del dueño.
