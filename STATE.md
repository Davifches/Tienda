# Estado del proyecto

Cada agente edita **solo su sección**. Al terminar una sesión: commit + push + actualizar "Siguiente paso".

## Claude (rama `claude/laughing-heisenberg-iuzjrk`, trabaja en la LAPTOP)
**Desde el 15-dic se trabaja solo en la laptop** (dos Opus a la vez, nube y laptop, duplicaron la etapa 2). La versión de la laptop de la etapa 2 quedó guardada en `respaldo/etapa2-laptop-sonnet` (no se usa).
**Entorno de la laptop (queda instalado):** `~/dev/flutter` (3.50.3, sha256 verificado), `~/dev/jdk-17.0.21.1+2` (Temurin, sha256), `~/dev/android-sdk` (cmdline-tools sha1, platform-tools, platforms/android-36, build-tools/36.1.0, ndk/28.2.13676358; licencias aceptadas con OK del dueño). En Git Bash:
`export JAVA_HOME="$HOME/dev/jdk-17.0.21.1+2" ANDROID_HOME="$HOME/dev/android-sdk"; export PATH="$HOME/dev/flutter/bin:$JAVA_HOME/bin:$PATH"`
Ojo: `sdkmanager.bat` en Git Bash no acepta `;` en los nombres: usar `ndk/28.2.13676358`, no `ndk;28.2...`.
**Grok por CLI:** carpeta `Documents/Tienda-grok` (rama `grok/ui-datos`). Comando que funciona: `grok --prompt-file tienda-pedido-NN.md -m grok-4.7 --effort medium --cwd C:/Users/59172/Documents/Tienda-grok --permission-mode acceptEdits --allow WebFetch --allow WebSearch --allow XSearch --allow Write --allow StrReplace --allow Read --allow Grep --allow Glob --deny Shell`. **XSearch no está disponible en esta cuenta** (la web sí). Sin los `--allow`, la corrida sin pantalla se frena al pedir permiso. Claude hace commit/push de lo que Grok escribe. Cada uso se anota en `claude-grok-lab/mensajes/grok-noche.md` (cupo compartido con Robot escritor).
**Hecho (15-dic, madrugada):** hook de `test/dinero/` arreglado para Windows (antes no protegía nada) + solo crear; plugin `dart-and-flutter`; trabajo de la nube (etapas 2 y 3) unido y **probado en la laptop**; revisión de Grok `rev-01` (en `grok/ui-datos`): 5 arreglos con tests (D-29), hallazgo 3 decidido provisional (D-30). `flutter test` → 96 OK, `flutter analyze` limpio. Pedidos 07/08 duplicados: quedan los de la nube.
**Hecho (15-dic, tarde):** pantallas Fiado, Productos y Restaurar respaldo. `flutter test` → 114 OK, `flutter analyze` limpio. **Beta 1** armada: `flutter build apk --release --target-platform android-arm64` → 18,9 MB, firmada con la clave de prueba (no sirve para datos reales). Grok terminó inv-01, 07 y 08 (en `grok/ui-datos`; links sin abrir por Claude).
**Organización (15-dic):** Dirección en la nube y Operaciones en la laptop; ver `boveda-tienda/Inicio.md`. El código se sigue escribiendo solo en la laptop. Los 8 originales del catálogo están en el repo privado `Tiendiita` (en la laptop, `Documents/Tiendiita`), nunca en este. Reglas nuevas de repos y de Grok: `AGENTS.md`, D-31.
**Hecho (15-dic, noche):** órdenes 1 a 3: beta 2 armada (APK en `Documents/Tienda-apk`, fuera del repo), 190 pruebas OK. Ver el buzón. **Siguiente paso:** leer `tareas/resultados/rev-beta2.md` (revisión de Grok), corregir lo grave y que el dueño pruebe el APK; después, lo que ordene Dirección. (Antes: orden 1 de `boveda-tienda/Buzon/De Dirección a Operaciones.md` (beta 2; reemplaza el «Orden recomendado» de `PROXIMO_CHAT.md`). En paralelo, el dueño prueba la beta 1 en SU Honor X7C.
**Hecho (16-dic):** beta 2.2 armada (298 pruebas OK) y en manos del dueño. **Siguiente paso (manda sobre los anteriores):** `boveda-tienda/Historial/Encargo beta 2.3.md`.
**Hecho (16-dic, noche):** beta 2.3 armada (`Documents/Tienda-apk/tienda-beta2.3.apk`, versión 0.2.3+5, clave de prueba). Lo hecho, las pruebas y lo no probado: `boveda-tienda/Historial/Beta 2.3.md`. Decisiones D-45 a D-50. **Siguiente paso (manda sobre los anteriores):** 1) el dueño la prueba un día en su celular; 2) corregir lo que encuentre; 3) firma definitiva (D-19) y armar la app de la abuela; 4) versión siguiente: `boveda-tienda/Planes/Plan pedidos.md`.
**Hecho (17-dic):** el dueño probó la beta 2.3 en su celular; bóveda reordenada. **Siguiente paso (manda sobre todos los anteriores):** hacer `boveda-tienda/Encargo beta 2.4.md`.

**Hecho (17-dic, tarde):** beta 2.4 (0.2.4+6). Qué tiene, cómo se revisó y qué no se probó: `boveda-tienda/Historial/Beta 2.4.md`. Decisiones D-54 a D-60. Carpetas de trabajo: `Documents/Tienda24-g1`, `-g2` (Grok) y `-s1` (Sonnet); lanzador de Grok en `Documents/Tienda-apk/grok.sh`. **Siguiente paso (manda sobre todos los anteriores):** 1) el dueño la prueba un día (APK ya armado con la firma definitiva: hay que guardar copia, desinstalar la 2.3, instalar y restaurar); 2) corregir lo que encuentre; 3) recién ahí, a la abuela. La firma está en `Documents/Tienda-firma` (no se borra ni se mueve) con copia del dueño.

**Hecho (17-dic, noche):** beta 2.5 (0.2.5+7, misma firma: se instala encima de la 2.4). Esquema v9. Qué tiene, cómo se revisó y límites: `boveda-tienda/Historial/Beta 2.5.md`. Decisiones D-61 a D-67. 601 pruebas OK. **Siguiente paso (manda sobre todos los anteriores):** 1) el dueño prueba la 2.5 y responde `boveda-tienda/Ideas para preguntar.md`; 2) probar la migración v8→v9 con una copia temporal de la base real del dueño (nunca dentro del repo; borrarla después); 3) corregir lo que encuentre; 4) recién ahí, a la abuela. Cómo abrir el chat: `boveda-tienda/Historial/Abrir chat nuevo (beta 2.6).md`.

## Grok (rama `grok/ui-datos`)
**Hecho (2026-12-11):** Tarea 0 → `tareas/resultados/00-mejoras.md`.
**Siguiente paso:** traer la rama de Claude (`git merge origin/claude/lucid-heisenberg-uhw3sx`), leer `AGENTS.md` y `PLAN.md`, y hacer `tareas/grok-02-arsenal.md` (Fase 1). La tarea de datos (`grok-03-datos-tienda.md`) queda pausada.

## Pendientes del dueño
- **Decidir D-23:** consumo propio a precio de venta (hoy) o de compra. Grok trae información (pedido 05).
- **Decidir D-19:** dónde guardar la clave de firma del APK. Grok trae información (pedido 06). Hasta entonces, la beta va solo en el celular del dueño y con datos inventados.
- ~~Poner los archivos originales~~ **Hecho el 15-dic:** los 8 están en `datos/originales/` (git la ignora). Falta limpiarlos e importarlos. Guía: `boveda-tienda/Catálogo - qué hay en cada archivo.md`.
- En la próxima sesión en la nube, elegir el entorno «Tienda» (instala Flutter solo).
- Revisar `/usage` en Grok: la Tarea 0 corrió con un modelo de terceros dentro de Grok Build.
