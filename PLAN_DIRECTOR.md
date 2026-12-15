# Plan director (14 dic 2026)

Revisión de `PLAN_CONSTRUCCION.md` por el director técnico. Corto: el detalle de etapas sigue en `PLAN_CONSTRUCCION.md`.
Niveles: **A** doc oficial o código probado acá · **B** varias fuentes · **C** una fuente · **D** criterio propio.

## Veredicto
El plan está bien encaminado (local primero, reglas en la base, Grok en paralelo). Cambio **4 cosas**: el riesgo grande no es técnico sino que **la abuela deje de anotar** o que **se pierdan los datos**. Por eso: llevar al teléfono algo usable antes, adelantar el respaldo, decidir la firma del APK ya, y sacar el «Opus solo para…» porque el esquema ya está hecho.

## Arquitectura (capas)
| Capa | Carpeta | Qué tiene | Regla |
|---|---|---|---|
| Datos | `lib/datos/` | `tablas.drift` (tablas STRICT, triggers, vista, consultas), `base_datos.dart`, `libro.dart` | **`Libro` es la única puerta para escribir.** No tiene métodos de modificar ni borrar movimientos/precios. |
| Dinero | `lib/dinero/` | texto ↔ centavos, montos | Dart puro, sin Flutter, sin `double`. |
| Lógica | `lib/logica/` (etapa 3–4) | ganancia, resúmenes del día/semana/mes | Solo lee; todo sale de `movimientos_vigentes`. |
| Pantallas | `lib/ui/` | pantallas finales (Claude integra) | Riverpod **sin generación de código** (D-21): un `Provider<Libro>` y `FutureProvider`/`StreamProvider` para leer. |
| Borradores | `lib/ui/borradores/` | pantallas de Grok con datos de ejemplo | No importan `lib/datos/`; Claude las conecta. |
| Tests | `test/dinero/` · `test/drift/` | reglas de dinero y append-only · esquema y migraciones | hook: en `test/dinero/` solo se crean archivos, no se editan |

## Etapas (cambios marcados ★)
| Etapa | Qué | Estado |
|---|---|---|
| 0 · Preparar | Flutter 3.50.3 + Dart 3.14.3, proyecto, `flutter test`, APK debug | **Hecho** (15-dic) |
| 1 · Base y dinero | Esquema, triggers, centavos, UUID, anulación, tests, esquema v1 guardado | **Hecho** (45 tests; mutación: quitar triggers hace fallar 5) |
| 2 · Catálogo | Productos, 4 estados, importar `datos/limpios/` de Grok, **conteos de stock** (stock = NULL hasta el primer conteo) | **Hecho a nivel lógica** (15-dic; esquema v2, importador probado con datos inventados) |
| ★ 3 · Vender y ver la caja | Pantalla «Vender» con fotos + «Caja de hoy» + fiado + consumo propio + **respaldo local (exportar archivo)**; primer APK al Honor | **Empezada** (15-dic): «Vender», «Caja de hoy», «Guardar respaldo»; falta cobro de fiado y prueba en el Honor |
| 4 · Ganancias | día/semana/mes; si falta el costo, dice «ganancia incompleta: faltan N precios de compra» (no inventa) | |
| 5 · Pulir pantallas | letra, botones, fotos chicas, favoritos, repetir última venta | con borradores de Grok |
| 6 · Roles | Familiar solo lectura (el respaldo ya está en la 3) | |
| 7 · Envío semanal | Firebase Spark + WorkManager + plan B al abrir la app | |
| 8 · Entrega | APK firmado con la clave definitiva | |

## Riesgos
| Riesgo | Prob./impacto | Qué hacemos |
|---|---|---|
| Ella deja de anotar (flojera, olvido) | alta / alto | venta en ≤3 toques con foto; probar en el Honor en la etapa 3, no en la 5 |
| Se pierde o rompe el teléfono antes del envío semanal | media / **muy alto** | respaldo local en la etapa 3 (D-20) |
| **APK firmado con otra clave al actualizar → hay que desinstalar → se borran los datos** | alta si no se decide / **muy alto** | una clave propia desde el primer APK que se instala en el Honor, guardada fuera del repo (D-19) |
| Honor mata la tarea semanal | media / medio | plan B: enviar al abrir si pasó una semana (ya en `RESULTADO_PARCIAL.md`) |
| Ganancia falsa por costos que no se conocen | alta / medio | costo NULL = desconocido; la pantalla lo dice (etapa 4) |
| Fotos llenan el teléfono | baja / medio | guardar ~400 px JPEG (F17) |
| Agente debilita tests | media / alto | hook + revisor + Grok revisa implementación; prueba de mutación al cerrar cada etapa |
| Herramientas de terceros maliciosas | baja / alto | lista de chequeo; `taches-cc-resources` **rechazado** (Grok lo puso en «instalar ya» sin auditar) |

## Cambios a DECISIONES.md (agregados como D-18 a D-25)
| # | Decisión | Nivel |
|---|---|---|
| D-18 | Dinero: máximo 2 decimales; con más, **avisa** en vez de redondear («1.234» puede ser mil). Afina D-02. | A (probado) |
| D-19 | Firma del APK: clave propia desde el primer APK al Honor, fuera del repo. | A que Android exige misma firma para actualizar (conocido; link sin abrir hoy: https://developer.android.com/studio/publish/app-signing) |
| D-20 | Respaldo local (archivo) adelantado a la etapa 3. | D |
| D-21 | Riverpod sin generación de código. | D (menos piezas que fallen) |
| D-22 | Productos: se editan nombre, foto, estado y favorito; **no se borran**. Cuentas: no se borran ni cambian de tipo. Movimientos y precios: solo agregar. | A (triggers probados) |
| D-23 | Consumo propio se anota a **precio de venta** (provisional; lo decide el dueño). | D |
| D-24 | Usuarios en la base: `abuela` e `importacion`. El familiar no escribe. Un precio solo lo pone la abuela o una importación (regla 3, en la base). | A (probado) |
| D-25 | `INSERT OR REPLACE` se bloquea (trigger + `recursive_triggers`): era un hueco real del append-only. | A (probado) |

## Delegación
| Quién | Tarea | Modelo y por qué |
|---|---|---|
| Grok | `mensajes/007` revisar etapa 1 leyendo la implementación | **Grok 4.7 `high`**: delicado (dinero); otra familia de modelo = segunda opinión de verdad |
| Grok | `mensajes/008` investigación con X: pedidos 01, 02 y 04 (el 03 se absorbe en el 04) | **Grok 4.7 `medium`**: largo, con búsqueda; no hace falta `high` |
| Grok | `mensajes/009` limpiar datos al formato del esquema | **Grok 4.7 `high`** para el criterio (fusionar o no); **Composer 2.5** para escribir los scripts |
| Grok | `mensajes/010` borradores de pantalla «Vender» y «Caja de hoy» | **Composer 2.5**: mecánico, con datos de ejemplo |
| Claude | subagente `explorador` (haiku) para leer ramas/CSV; `revisor` (sonnet) tras cada función | ya usados en esta sesión: el revisor encontró el hueco de REPLACE y 9 mejoras |
| Claude | etapa 2 y 3 | Sonnet alcanza; Opus solo si una revisión final de dinero lo amerita |

## Herramientas
| Herramienta | Estado | Nivel |
|---|---|---|
| Flutter 3.50.3 / Dart 3.14.3 (estable) — `https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.3-stable.tar.xz`, sha256 `2e33e549e2dc61593bad95296ca55da2bae072c2d84e9c010d80a982037364ce`, se descomprime en `/opt` | instalado en la nube (se pierde con el contenedor) | A |
| Android cmdline-tools `commandlinetools-linux-17093898_latest.zip` (dl.google.com, sha1 `004febf4fc1c08a429c3a8bb9811ce5b48c69652`) en `/opt/android-sdk/cmdline-tools/latest` | descargado; **licencias pendientes de aprobación** | A |
| drift 2.36, drift_dev, drift_flutter, uuid 4.7, build_runner | en `pubspec.yaml` | A (probado) |
| Plugin oficial `dart-and-flutter` | **instalación bloqueada: pide aprobación** | A |
| `taches-cc-resources`, memorias de terceros, MCP de CSV | rechazados | — |
