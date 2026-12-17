# Tienda — reglas para los agentes (Claude y Grok)

Este es el único archivo de reglas. `CLAUDE.md` solo lo importa. Si algo se repite dos veces como error, se agrega acá.

## Qué estamos haciendo
App Android (Flutter) para las **cuentas** de una tienda de barrio en Cochabamba, Bolivia. La usa la abuela del dueño: español, botones grandes, pocos pasos, sin internet (offline primero). Después se refina durante meses, así que todo tiene que ser extensible.
Roles de la app: **Abuela** (todo) y **Familiar** (solo lectura). Hay respaldos.

## Reglas que NO se rompen
1. **No se borra historial.** Una corrección es un movimiento de anulación nuevo (con motivo, fecha y usuario) que apunta al original. Nunca `UPDATE` ni `DELETE` sobre movimientos ni precios.
2. **El historial de precios no se pisa.** Un precio nuevo es una fila nueva.
3. **La app nunca cambia precios de venta sola.** Solo la abuela.
4. **Stock desconocido = `NULL` ("desconocido / pendiente de conteo").** Nunca 0 ni un número inventado.
5. **Dinero = `INTEGER` en centavos de boliviano.** Nunca `double`/`REAL`. Se redondea una sola vez, al entrar el dato.
6. **Totales y saldos se calculan** desde los movimientos; no se guardan.
7. **Estados de producto:** Activo / Inactivo / Pendiente de verificar / Descontinuado.
8. **Fechas ambiguas (OCR) no se adivinan:** se dejan `NULL` y se marcan para revisión manual.
9. **Cada movimiento lleva un UUID generado en el teléfono** (evita duplicados al sincronizar después).
10. **Lo que no está verificado se escribe "NO VERIFICADO"**, con la fuente si la hay. No se inventan datos.
11. **Sin secretos ni datos personales en este repo** (claves, teléfonos, correos, nombres de clientes). Los datos reales van en el repo privado `Davifches/Tiendiita`; las claves, en ninguno.

## Dos repos (D-31): no hace falta volver a avisarlo
- **`Tienda` es público a propósito.** El dueño ya lo sabe y lo decidió. No frenar, no advertirle de nuevo ni proponerle hacerlo privado. Acá van código y notas.
- **`Tiendiita` es privado.** Ahí van los datos reales: `originales/` (no se modifican) y `limpios/`. En la laptop: `Documents/Tiendiita`.
- Avisarle solo si aparece un dato real o una clave **ya subidos** a `Tienda`, o si una tarea obliga a publicarlos.

## Quién es dueño de qué
| Cosa | Dueño |
|---|---|
| Esquema Drift, `drift_schemas/`, `pubspec.yaml`/`pubspec.lock`, lógica de dinero, `test/dinero/` | **Claude** |
| `AGENTS.md`, `DECISIONES.md`, `FUNCIONES.json` | **Claude** (Grok propone en `STATE.md`) |
| `datos/` (limpieza y scripts), `lib/ui/borradores/`, `tareas/resultados/`, y las pantallas que se le encarguen | **Grok** |
| `STATE.md` | Cada uno escribe **solo su sección** (para no pisarse) |

Grok no toca `test/dinero/`. Si hace falta cambiar algo ahí, se anota en `STATE.md` con el motivo y lo decide Claude.
Los tests de dinero **no se editan para que pasen**: se arregla la implementación. El que revisa mira también la implementación, no solo el diff del test.

## Grok es parte del equipo, no solo el que investiga (D-31)
- **Meta de reparto: cerca de 70 % Grok y 30 % Claude (D-51, dueño).** El límite de 5 horas de Claude se acaba antes.
- **Construye, limpia datos, investiga y revisa.** Al repartir trabajo, preguntarse primero qué puede hacer Grok en paralelo.
- **Puede haber varios Grok a la vez:** uno por tarea, hasta 3, cada uno con su carpeta y su rama `grok/<tarea>` (opción `--worktree` del CLI). Grok también puede abrir sus propios subagentes, siempre con modelos de Grok. El cupo semanal es compartido: mirar `/usage` antes de abrir varios. Varios a la vez todavía está SIN PROBAR: empezar con 2.
- **Dos agentes nunca tocan los mismos archivos.** Grok puede hacer pantallas completas y scripts; el esquema, la lógica de dinero y `test/dinero/` siguen siendo de Claude.
- **Solo Operaciones (laptop) lanza a Grok y une su trabajo**, después de leerlo y correr las pruebas. La nube lo pide por el buzón.
- **Grok corre en la laptop sobre carpetas locales:** no necesita entrar a GitHub, ni que `Tiendiita` sea público. Si una tarea usa datos reales, Operaciones le prepara con un script una copia **sin el nombre ni el teléfono** que traen los originales.
- Sin agentes de Grok en la nube: su costo está NO VERIFICADO.

## Cómo trabajamos
- **Departamentos (desde el 15-dic, lo pidió el dueño):** el chat de la **nube es Dirección** (decide, ordena, revisa; no escribe código) y el de la **laptop es Operaciones** (ejecuta, lanza a los Grok, y es el único que une código). Se hablan por `boveda-tienda/Buzon/`. Todo se ordena desde `boveda-tienda/Inicio.md`.
- Claude trabaja en `claude/laughing-heisenberg-iuzjrk` (desde el 14-dic noche; antes `claude/opus-director-tienda` y `claude/lucid-heisenberg-uhw3sx`). Grok en `grok/ui-datos` o `grok/<tarea>`. Nadie empuja a `main`.
- Para ver lo del otro: `git fetch origin <rama>` y `git merge <rama>` en la propia rama. Se integra de a una rama, y se corren los tests después.
- **Cada sesión termina con commit + push + el "siguiente paso" en `STATE.md`.** Una sesión nueva no tiene memoria: solo tiene el repo.
- **Siempre que Claude le deja trabajo a Grok, también deja un mensaje corto listo para copiar y pegar en `MENSAJE_PARA_GROK.md`** (se reescribe cada vez), además de las instrucciones al dueño. El dueño no tiene que redactar nada.
- Las tareas para Grok están en `tareas/grok-NN.md`; sus resultados, en `tareas/resultados/`.
- Se trabaja en paralelo solo lo que no se toca entre sí (investigar, revisar, limpiar datos). Esquema + pantallas que lo usan van en orden.
- Antes de decir "listo", se prueba de punta a punta. `FUNCIONES.json` solo se marca `passes: true` con evidencia; nunca se borran entradas.
- Contexto: `/clear` entre tareas distintas. Lecturas grandes (CSV, logs) van por scripts o subagentes, no pegadas en la conversación.

## Datos
Limpiar datos con **scripts deterministas** (Python) versionados en `datos/scripts/`, que generan un reporte de filas dudosas. El modelo revisa las excepciones; no "lee" los CSV fila por fila.
Ante la duda de si dos productos son el mismo: **no se fusionan**, se marcan "Pendiente de verificar". Se conservan los IDs originales (`P-xxxx`, `T-xxx`).

## Modelos (Grok Build)
- **Grok 4.7**: tareas difíciles o largas (reconciliar datos, investigar, revisar código de Claude). Esfuerzo `medium` por defecto, `high` para lo delicado, `xhigh` casi nunca.
- **Composer 2.5**: trabajo mecánico e interactivo (borradores de pantallas, formato, cambios chicos).
- **No usar modelos de terceros** (Claude, Gemini, GPT, etc.) dentro de Grok: se cobran aparte, a precio de API. Además, una revisión hecha por un modelo de la misma familia no es una segunda opinión independiente.
- Los subagentes heredan el modelo del padre: fijar `model` en su definición.
- Ver gasto con `/usage`; ver contexto con `/context`.

## Comandos
En la nube, Flutter está en `/opt/flutter` (si no está, ver `STATE.md`): antes de todo, `export PATH=/opt/flutter/bin:$PATH`.
- Dependencias: `flutter pub get`
- Generar código de Drift (después de tocar `lib/datos/`): `dart run build_runner build`
- Tests (todos): `flutter test` · solo reglas: `flutter test test/dinero test/drift`
- Análisis: `flutter analyze` (tiene que decir «No issues found!»)
- Build APK: `ANDROID_HOME=/opt/android-sdk flutter build apk --debug` → `build/app/outputs/flutter-apk/app-debug.apk` (SDK: platform-tools, platforms;android-36, build-tools;36.1.0; Gradle baja NDK y CMake la primera vez, ~5 min)
- Migraciones Drift: subir `schemaVersion` en `lib/datos/base_datos.dart`, `dart run drift_dev make-migrations`, y correr los tests de `test/drift/` en cada cambio de esquema.
- Prueba de mutación al cerrar una etapa de dinero/esquema: en una copia, quitar un trigger y comprobar que algún test falla.
