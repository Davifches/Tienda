# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/opus-director-tienda`)
**Resumen para el dueño (15-dic, 10 líneas):**
1. Ya sale el APK de prueba (de depuración): compila en la nube. No está probado en un teléfono porque acá no hay emulador.
2. Etapa 2 hecha a nivel lógica: catálogo con 4 estados, búsqueda sin tildes, historial de precios, conteos de stock (si nunca se contó, el stock es «desconocido», no 0).
3. Hay un importador para los datos limpios de Grok. Se probó con datos inventados: si se importa dos veces no duplica, y lo dudoso va a una lista de revisión.
4. Etapa 3 empezada: pantalla «Vender» con foto grande por producto (2 columnas), «Cobrar», «Fiado» y «Para mí». Una venta se anota en 3 toques.
5. «Caja de hoy»: muestra cuánto se vendió, cobró y gastó, y cuánto queda en caja. Tiene un botón «Anular» que pide el motivo (no borra nada).
6. «Guardar respaldo»: hace una copia completa de la base y la comparte (WhatsApp, Drive, etc.). Probado: la copia da los mismos saldos.
7. 91 tests automáticos, incluidas las pautas de accesibilidad de Flutter (botones grandes y contraste). El revisor encontró 4 fallas graves en el importador y ya están arregladas.
8. Ya están el plugin oficial de Flutter y el cambio del guardián de tests (los tests de dinero quedaron protegidos en `test/dinero/`).
9. A Grok le quedan, en orden: 007 (revisar), 008 (investigar con X), 011 (pedidos 05–08: consumo propio, firma del APK, vista del familiar, herramientas) y 010 (borradores). Todavía no entregó nada nuevo.
10. Te toca decidir: el precio del consumo propio (D-23) y la firma del APK (D-19) antes de instalarlo en el Honor.

**Hecho (15-dic):** licencias del SDK aceptadas y `flutter build apk --debug` OK (`build/app/outputs/flutter-apk/app-debug.apk`, no se sube al repo). Plugin `dart-and-flutter` instalado (scope proyecto). Hook: deja crear archivos nuevos en `test/dinero/` pero no editarlos (probado: Write nuevo → 0, Edit → 2). Tests movidos a `test/dinero/`. Pedidos 05–08 + mensaje 011. Etapa 2: esquema v2 (`conteos`, código de origen único), migración v1→v2 con tests, `Libro` (catálogo, stock, historial), `Importador`; revisión del revisor aplicada (D-26 a D-28). Etapa 3: `lib/ui/` (Riverpod sin codegen), `lib/datos/respaldo.dart`. Pruebas de mutación de las etapas 1 y 2: los tests fallan al quitar las protecciones.
**Nota:** este trabajo lo hice en la nube (no en la laptop) y en esta rama, no en `claude/laughing-heisenberg-iuzjrk` como dice `PLAN_NOCHE.md`, porque esta sesión solo puede subir a `claude/opus-director-tienda`. La laptop puede traerla con `git fetch origin claude/opus-director-tienda`. Desde acá no puedo usar la CLI `grok`: Grok sigue con `MENSAJE_PARA_GROK.md`.
**Entorno:** el entorno nuevo «Tienda» instala Flutter solo. El Android SDK (en `/opt/android-sdk`) no está en ese script: en una sesión nueva, reinstalar cmdline-tools (URL y sha1 en `PLAN_DIRECTOR.md`), `sdkmanager --licenses`, y `sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.1.0"`.
**Espero de Grok y cómo lo verifico:** `rev-01-etapa1.md` (reproduzco cada hallazgo con un test antes de arreglar); `inv-0*.md` (abro los links antes de usarlos); borradores (los compilo y tomo de ellos lo que mejore «Vender» y «Caja de hoy»).
**Siguiente paso:** (1) Pantalla de fiado: lista de deudas con saldo y botón «Me pagó» (F08). (2) Pantalla de catálogo: agregar producto, sacar foto chica (F05, F17; esperar `inv-08` para elegir el paquete), cambiar precio y estado. (3) Restaurar un respaldo (F13). (4) Integrar `grok/ui-datos` cuando entregue 007/008/011/010. (5) Probar el APK en un teléfono (pide al dueño) solo después de decidir D-19.
**Cambio (14-dic, noche):** el dueño prefiere trabajar en LOCAL (laptop) para que Opus hable con Grok sin intermediario. Mensaje en `PROMPT_LOCAL_OPUS.md`. **La rama con el trabajo más nuevo se unió a `claude/laughing-heisenberg-iuzjrk` el 15-dic.**

**Local (14-dic, tarde):** canal directo con Grok **funciona por Grok CLI** (ver `mensajes/README.md`). Se cortó por límite de uso antes de mandarle 007–010. En la laptop **no hay Flutter, Java ni Android SDK** (instalarlos pide OK del dueño). Los originales de datos para el 009 no están en la laptop.
**Siguiente paso (local):** crear worktree `../Tienda-grok` en `grok/ui-datos`, mandar 007 con `grok --prompt-file mensajes/007-claude-a-grok.md -m grok-4.7 --effort high --cwd ../Tienda-grok`, después 008; escribir pedidos 05–08 (D-23, D-19, familiar, herramientas Flutter+Drift); pedir OK para instalar Flutter + Android SDK.

**AVISO (15-dic, Sonnet CEO):** dos Opus trabajaron a la vez (nube y laptop) y la unión (`590456c`) NO se probó con `flutter test` (en esa sesión no había Flutter). Hay pedidos duplicados: `pedido-07-familiar` / `pedido-07-vista-familiar` y `pedido-08-herramientas-flutter` / `pedido-08-herramientas-ui`; `lib/ui/proveedores.dart` viene de la laptop. **Primera tarea del Opus local:** correr `flutter pub get`, `dart run build_runner build`, `flutter test`, `flutter analyze`; dejar un solo pedido 07 y un solo 08. Desde ahora, trabajar solo en la laptop para no duplicar.

## Grok (rama `grok/ui-datos`)
**Hecho:** Tarea 0, 02, merge investigación X, **Tarea 04** → `tareas/resultados/04-grok.md` (verificación A1–A6, 10 propuestas, cola X). Artefactos: hook `preToolUse` guardrail, subagente `cheap-search`, skill prueba `.claude/skills/prueba/`.
**X en Cursor:** `XSearch` → `not available for this account`. Fichas: dueño pega `Ficha de X, tema N:` → guardo en `investigacion/x/` sin editar + push (sin grok.com en el agente).
**Propuesta para AGENTS (vía Claude):** skills comunes en `.claude/skills/`; grok.com modo **Expert**; medir usage; instalar CLI Grok para prueba X.
**Siguiente paso:** Claude lee `04-grok.md` y decide hook/skills; dueño pega ficha tema 1 cuando lista; borrar skill `prueba` tras verla en Customize → Skills.
**Hecho (15-dic):** revisión etapa 1 → `tareas/resultados/rev-01-etapa1.md`. Sin hallazgo grave. Medios: caja con fecha a revisar, precio empatado, anulación que reescribe la caja vieja, esquema v1 guardado desactualizado.
**Siguiente paso:** Claude reproduce cada hallazgo con un test antes de cambiar código.

## Pendientes del dueño
- **Decidir D-23:** consumo propio a precio de venta (hoy) o de compra. Grok trae información (pedido 05).
- **Decidir D-19:** dónde guardar la clave de firma del APK. Grok trae información (pedido 06). Hasta entonces, el APK de prueba **no** se instala en el Honor.
- Pegarle a Grok `MENSAJE_PARA_GROK.md` (o que lo lance Claude desde la laptop).
- Dónde están los archivos originales de la tienda (para el 009).
- En la próxima sesión en la nube, elegir el entorno «Tienda» (instala Flutter solo).
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build.
