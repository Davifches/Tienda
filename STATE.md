# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/opus-director-tienda`)
**Resumen para el dueño (10 líneas, lo cuenta Sonnet):**
1. Ya empezamos a construir. Flutter 3.50.3 y Dart 3.14.3 están instalados en la nube y el proyecto compila y pasa los tests.
2. Está hecha la base de datos de la tienda: productos, precios, clientes de fiado, la cuenta propia de la abuela y el libro de movimientos.
3. El dinero se guarda siempre en centavos enteros. Si alguien escribe «1.234», la app pregunta en vez de adivinar si son mil.
4. Nada se puede borrar ni modificar: para corregir se agrega una «anulación» con motivo. Lo prueban 45 tests automáticos.
5. Probé que los tests sirven: si saco las protecciones, los tests fallan (prueba de mutación).
6. Un revisor automático encontró un hueco real (`INSERT OR REPLACE` podía pisar datos). Ya está cerrado y probado.
7. Cambios al plan: llevar una versión usable al teléfono antes (etapa 3), con respaldo local desde ahí. Además, decidir ya la «firma» del APK para no perder datos al actualizar.
8. A Grok le dejé 4 tareas en orden: revisar mi trabajo, investigar con X, limpiar los datos y hacer borradores de pantallas.
9. Falta aprobar: aceptar las licencias de Android (sin eso no sale el APK) e instalar el plugin oficial de Flutter.
10. Siguiente: etapa 2 (catálogo de productos e importar los datos que limpie Grok).

**Hecho (14-dic, noche):** etapa 0 (menos APK) y etapa 1. `PLAN_DIRECTOR.md` (arquitectura, riesgos, etapas ★), D-18 a D-25, `AGENTS.md` → «Comandos» reales, F01 `passes: true` con evidencia, F10 parcial. Mensajes 007–010 para Grok y `MENSAJE_PARA_GROK.md`.
Código: `lib/datos/tablas.drift` (STRICT, triggers, vista `movimientos_vigentes`), `lib/datos/libro.dart`, `lib/dinero/dinero.dart`, tests en `test/reglas/` y `test/drift/`, esquema v1 en `drift_schemas/`.
**Entorno (se pierde al cerrar el contenedor):** Flutter en `/opt/flutter` (bajado de storage.googleapis.com, sha256 verificado). Android cmdline-tools en `/opt/android-sdk/cmdline-tools/latest` (sha1 verificado), **sin licencias aceptadas → sin plataformas → sin APK**. Si una sesión nueva no tiene `/opt/flutter`, reinstalar: ver la URL y el sha256 en `PLAN_DIRECTOR.md` → Herramientas (3.50.3 estable).
**Bloqueado, espera al dueño:**
- Aceptar licencias del Android SDK (`sdkmanager --licenses`) e instalar `platforms;android-36`, `build-tools`, `platform-tools` → después `flutter build apk --debug`. El modo automático lo bloqueó.
- `claude plugin install dart-and-flutter@anthropic-plugin-directory --scope project` (oficial, nivel A). Bloqueado por el modo automático.
- Los tests de reglas están en `test/reglas/` porque el hook no deja **crear** archivos en `test/dinero/`. Opción A: el dueño aprueba moverlos (`git mv test/reglas/*.dart test/dinero/`). Opción B: cambiar el hook para que permita crear archivos nuevos pero no editarlos. Recomiendo B (después mover).
**Espero de Grok y cómo lo verifico:** `rev-01-etapa1.md` (reproduzco cada hallazgo con un test antes de arreglar); `inv-01/02/04` (abro los links antes de usar); `datos/limpios/` (corro su `chequear.py` y un importador con tests); borradores (compilo con `flutter analyze` y los conecto).
**Cambio (14-dic, noche):** el dueño prefiere trabajar en LOCAL (laptop) para que Opus hable con Grok sin intermediario. Mensaje listo en `PROMPT_LOCAL_OPUS.md`. La nube queda para cuando no esté en la laptop.
**Siguiente paso:** con licencias aprobadas, `flutter build apk --debug` y completar F15 parcial. Después etapa 2: tabla `conteos` (stock = NULL hasta el primer conteo; nueva versión de esquema con `make-migrations` y test de migración v1→v2), importador de `datos/limpios/` (cuando llegue el 009) y F02/F04/F05/F06 a nivel lógica con tests. Integrar `grok/ui-datos` de a una rama y correr los tests.

**Local (14-dic, tarde):** canal directo con Grok **funciona por Grok CLI** (ver `mensajes/README.md`). Se cortó por límite de uso antes de mandarle 007–010. En la laptop **no hay Flutter, Java ni Android SDK** (instalarlos pide OK del dueño). Los originales de datos para el 009 no están en la laptop.
**Siguiente paso (local):** crear worktree `../Tienda-grok` en `grok/ui-datos`, mandar 007 con `grok --prompt-file mensajes/007-claude-a-grok.md -m grok-4.7 --effort high --cwd ../Tienda-grok`, después 008; escribir pedidos 05–08 (D-23, D-19, familiar, herramientas Flutter+Drift); pedir OK para instalar Flutter + Android SDK.

## Grok (rama `grok/ui-datos`)
**Hecho:** Tarea 0, 02, merge investigación X, **Tarea 04** → `tareas/resultados/04-grok.md` (verificación A1–A6, 10 propuestas, cola X). Artefactos: hook `preToolUse` guardrail, subagente `cheap-search`, skill prueba `.claude/skills/prueba/`.
**X en Cursor:** `XSearch` → `not available for this account`. Fichas: dueño pega `Ficha de X, tema N:` → guardo en `investigacion/x/` sin editar + push (sin grok.com en el agente).
**Propuesta para AGENTS (vía Claude):** skills comunes en `.claude/skills/`; grok.com modo **Expert**; medir usage; instalar CLI Grok para prueba X.
**Siguiente paso:** Claude lee `04-grok.md` y decide hook/skills; dueño pega ficha tema 1 cuando lista; borrar skill `prueba` tras verla en Customize → Skills.
**Hecho (15-dic):** revisión etapa 1 → `tareas/resultados/rev-01-etapa1.md`. Sin hallazgo grave. Medios: caja con fecha a revisar, precio empatado, anulación que reescribe la caja vieja, esquema v1 guardado desactualizado.
**Siguiente paso:** Claude reproduce cada hallazgo con un test antes de cambiar código.

## Pendientes del dueño
- **Aprobar** (o no): licencias del Android SDK, plugin oficial de Flutter, y opción A/B para `test/dinero/` (ver sección Claude).
- **Decidir:** ¿el consumo propio de la abuela se anota a precio de venta (hoy) o a precio de compra? (D-23)
- **Decidir:** la firma del APK (D-19). Propuesta: Claude genera la clave una vez, el dueño la guarda en la laptop (nunca en el repo), y todos los APK se firman con ella.
- Pegarle a Grok `MENSAJE_PARA_GROK.md`.
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build, que se cobra aparte.
