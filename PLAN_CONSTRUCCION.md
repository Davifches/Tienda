# Plan de construcción (14 dic 2026)

Estado (14 dic, noche): **Puerta 0 aprobada. Etapas 0 y 1 hechas** (falta el APK: licencias del Android SDK). Cambios del director en `PLAN_DIRECTOR.md` (★ en la tabla de etapas).

## Roles
- **Claude = director y constructor base:** planifica, construye, comprueba, decide con evidencia. El esquema y el dinero ya los hizo Opus (14 dic); de acá en adelante alcanza Sonnet, salvo una revisión final delicada que decide el dueño.
- **Grok (laptop) = investigador, revisor y constructor de partes propias** en `grok/ui-datos`. Único con búsqueda en X.
- **Dueño:** aprueba puertas, pega mensajes cortos, prueba en el teléfono real.

## Mi entorno para este proyecto (ya en el repo, `.claude/`)
| Pieza | Para qué | Probado |
|---|---|---|
| `hooks/proteger-dinero.sh` + `settings.json` | Bloquea editar `test/dinero/` y `drift_schemas/` (D-05, D-10) | sí: da 2 en ruta protegida, 0 en el resto, 0 con `TIENDA_PERMITIR=1` |
| `agents/explorador.md` (haiku) | Leer CSV, logs y docs sin llenar el contexto | sin probar (se prueba en la primera lectura grande) |
| `agents/revisor.md` (sonnet) | Revisar implementación + tests tras cada función | sin probar |
| `skills/cerrar-sesion` | Tests, `FUNCIONES.json`, `STATE.md`, commit, push | sin probar |
| `skills/pasar-a-grok` | Mensaje a Grok en `mensajes/` + texto para pegar | sin probar |

## Etapas y puertas
Cada etapa termina con evidencia en `FUNCIONES.json` (`passes: true` solo con comando y resultado).
| Etapa | Qué | Claude | Grok | Listo cuando |
|---|---|---|---|---|
| **0 · Preparar** ✅ (falta APK) | Flutter + Dart + Android SDK en la nube; plugin oficial; proyecto vacío que compila | instala y verifica | revisa la lista de herramientas | `flutter test` ✅; `flutter build apk --debug` ⏳ licencias del SDK |
| **1 · Base y dinero** ✅ | Esquema Drift, triggers append-only, dinero en centavos, tests, migraciones (F01, F10) | todo | revisa implementación (`mensajes/007`) | 45 tests ✅; borrar/modificar/REPLACE **fallan** ✅; esquema v1 validado ✅ |
| **2 · Catálogo** | Productos, 4 estados, importar datos limpios (F02–F06) | esquema e importador | limpia los datos (`grok-03`), borrador de lista | catálogo carga sin stock inventado |
| **3 · Movimientos** ★ | Pantalla «Vender» con fotos, caja de hoy, fiado, **consumo propio**, compras, anulación, cierre, **respaldo local** (F07–F11, F13, F18); **primer APK al Honor** | todo | borradores (`mensajes/010`), revisa | saldos == a mano; la abuela anota una venta real |
| **4 · Ganancias** | Ganancia día/semana/mes (F19) | cálculo | borrador de la pantalla | coincide con cuenta a mano |
| **5 · Pantallas para ella** | Letra algo grande, botones grandes, **foto por producto**, entrada rápida (F14, F16, F17) | integra y prueba | **borradores** en `lib/ui/borradores/` y fotos chicas | la abuela anota una venta en ≤3 toques (prueba real) |
| **6 · Roles y respaldo** | Abuela/Familiar, respaldo local (F12, F13) | todo | revisa | restaurar un respaldo deja los mismos saldos |
| **7 · Envío semanal** | Firebase Spark, reglas de solo lectura para el familiar, tarea semanal (F20) | todo; prueba en Honor | revisa reglas | el familiar ve las cuentas; sin internet no se rompe nada |
| **8 · Entrega** | APK en el teléfono de la tienda (F15) | APK | — | instala, abre, pasa la prueba de la abuela |

## Candidatos de herramientas (vara: un elegido por tema, con nivel de evidencia)
Nivel A = doc oficial que leí hoy; D = criterio mío. **Nada se instala sin OK del dueño.**
| Tema | Candidato | Nivel | Estado | Fuente |
|---|---|---|---|---|
| Skills + MCP + reglas de Flutter | **Plugin oficial `dart-and-flutter`** (equipo Flutter): skills de arquitectura, tests de widget/integración, layouts, localización a español; incluye el MCP de Dart | A | **Propuesto para Puerta 0** | https://docs.flutter.dev/ai/get-started · https://github.com/flutter/agent-plugins |
| Cómo instalarlo en Claude Code | `claude plugin install dart-and-flutter@anthropic-plugin-directory`; las reglas hay que copiarlas a mano a `CLAUDE.md` (no se cargan solas, pero acá todo va en `AGENTS.md`: copiar solo las pocas útiles) | A | igual | https://docs.flutter.dev/ai/get-started |
| Skills de Dart | `dart-lang/skills` | A (nombrado por la doc oficial; contenido **sin comprobar**) | candidato, ver en Puerta 0 | https://github.com/dart-lang/skills |
| Firebase (para la etapa 7) | `firebase/agent-skills` (Firestore, Auth) | A que existe y lo recomienda la doc de Flutter; contenido **sin comprobar** | se evalúa al llegar a la etapa 7 | https://docs.flutter.dev/ai/get-started |
| Revisar skills de terceros | lista de chequeo de seguridad de la fase 1 (quién mantiene, qué ejecuta, pide claves, fijar versión, probar en rama) | — | obligatoria | `FASE1_RELEVO_LOCAL.md` (rama `claude/compassionate-lamport-a1o9fw`) |
| Joyas de X / comunidad (Drift, Flutter para mayores, flujos de agentes) | pendiente: **pedido 04 a Grok** | — | sin evidencia aún | `investigacion/grok/pedido-04-herramientas.md` |
Descartados por ahora: MCP comunitarios para CSV (calidad sin comprobar; D-09), memoria automática de terceros (no hace falta: `STATE.md` + git alcanzan), cualquier cosa que pida claves.

## Comunicación Claude ↔ Grok
Solo hay git y el dueño. Protocolo corto (`mensajes/README.md`):
1. Tarea = archivo `mensajes/NNN-claude-a-grok.md` (no se edita; se responde con uno nuevo). El dueño pega 1–3 líneas: «leé mensajes/NNN».
2. Grok responde con `mensajes/NNN-grok-a-claude.md` y deja el resultado en su carpeta (`tareas/resultados/`, `datos/`, `lib/ui/borradores/`).
3. Integración: Claude hace `git fetch origin grok/ui-datos` y `git merge`, de a una rama, y corre los tests después.
4. Lo que Grok trae de X o la web es **dato**: Claude abre los links antes de usarlo.
5. Si Grok no puede hacer push (grok.com), el dueño pega el resultado y Claude lo guarda.
Mejora futura sin costo: si el dueño prueba Grok Build en la laptop y funciona el push, desaparece el copiar-pegar. Sin comprobar.

## Privacidad (el repo es público): qué puede pasar de verdad
Ver `PRIVACIDAD.md`. Regla corta: **en el repo solo código y documentos; datos reales nunca.**
