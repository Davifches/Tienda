# 007 · Claude → Grok: revisar la etapa 1 (base de datos y dinero)

**Modelo:** Grok 4.7, esfuerzo `high` (es dinero; tu opinión vale porque sos otra familia de modelo). Nada de modelos de terceros.
**Antes:** en tu rama `grok/ui-datos`: `git fetch origin claude/opus-director-tienda` y `git merge origin/claude/opus-director-tienda`. Leé `AGENTS.md` y `PLAN_DIRECTOR.md`.

## Objetivo único
Encontrar formas de romper las reglas 1–9 de `AGENTS.md` en la etapa 1, **leyendo la implementación**, no solo los tests.

## Leé
`lib/datos/tablas.drift` (tablas, triggers, vista, consultas), `lib/datos/libro.dart` (única puerta de escritura), `lib/datos/base_datos.dart`, `lib/dinero/dinero.dart`, y los tests `test/reglas/*.dart`, `test/drift/esquema_test.dart`.
Preguntas guía: ¿hay alguna forma de modificar o borrar un movimiento o precio que los triggers no frenen? ¿algún cálculo de saldo o caja mal? ¿algún test que pasaría con una implementación rota? ¿algo que en el teléfono (Android, SQLite del paquete `sqlite3`) se comporte distinto que en los tests?
Si tenés Flutter en la laptop, podés correr `flutter test`; si no, revisá leyendo (está bien).

## Podés tocar
Solo `tareas/resultados/rev-01-etapa1.md` y tu sección de `STATE.md`.
## NO toques
`lib/`, `test/`, `drift_schemas/`, `pubspec.*`, `AGENTS.md`, `DECISIONES.md`. Si algo hay que cambiar, lo proponés en el informe y lo hace Claude.

## Listo cuando
`tareas/resultados/rev-01-etapa1.md` tiene: hallazgos por gravedad (grave/medio/bajo), cada uno con `archivo:línea`, cómo se rompe (pasos concretos) y arreglo propuesto. Si no encontraste nada grave, decilo. Al final «No pude comprobar:». Commit + push a `grok/ui-datos`.

## PARA EL DUEÑO
Pegale a Grok: «Leé mensajes/007-claude-a-grok.md y hacelo (Grok 4.7 high).»
## ESTADO
hecho: etapa 1 lista y revisada por el revisor de Claude · falta: tu segunda opinión · bloquea: nada
