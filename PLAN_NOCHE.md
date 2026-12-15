# Plan de trabajo: noche del 14-dic → noche del 15-dic-2026

Director: Claude (Opus 5.5) en la laptop. Supervisor: **Duet** (empuja a Claude cuando se detiene). Ayudante: **Grok** por la CLI `grok` (sin el dueño).
Rama de Claude: `claude/laughing-heisenberg-iuzjrk`. Rama de Grok: `grok/ui-datos` (en la carpeta aparte `Documents/Tienda-grok`).

## Entrega para mañana a la noche
1. Flutter + Android instalados en la laptop y **un APK de prueba** (debug) que abre.
2. **Etapa 2 hecha**: catálogo de productos con sus 4 estados, tabla de conteos (stock vacío = desconocido), importador de datos, con tests.
3. **Etapa 3 empezada**: pantalla «Vender» con foto por producto, letra y botones grandes; «Caja de hoy»; exportar respaldo a un archivo.
4. Grok: revisión de la etapa 1 (007), investigación con X (008 + pedidos nuevos 05–08), borradores de pantallas (010).
5. `STATE.md`, `MENSAJE_PARA_GROK.md` al día y resumen de 10 líneas.

## Orden de trabajo (por bloques; cada bloque termina con commit)
| # | Bloque | Quién | Tiempo aprox. |
|---|---|---|---|
| 1 | Arreglar la subida a GitHub (ver Permisos) | Claude + dueño antes de dormir | 10 min |
| 2 | Lanzar a Grok el **007** (revisar etapa 1, grok-4.7 high) en segundo plano | Grok | 1 h, en paralelo |
| 3 | Instalar Java 17, Flutter 3.50.3 (Windows), Android SDK; aceptar licencias; `flutter doctor` | Claude | 1–2 h (descargas ~6 GB) |
| 4 | `flutter pub get`, `flutter test`, `flutter analyze`, `flutter build apk --debug` | Claude | 30–60 min (la primera vez Gradle baja mucho) |
| 5 | Escribir pedidos **05** (D-23 consumo propio), **06** (D-19 firma del APK), **07** (cómo ve las cuentas el familiar), **08** (herramientas/skills/MCP Flutter+Drift, letra grande, foto por producto) | Claude | 30 min |
| 6 | Grok hace el **008** (pedidos 02, 01, 04) y después 05–08, de a uno | Grok (grok-4.7 medium) | varias horas, en paralelo |
| 7 | Etapa 2: tabla `conteos`, esquema v2 + test de migración v1→v2, importador con datos de EJEMPLO, F02/F04/F05/F06 con tests, prueba de mutación | Claude | 4–6 h |
| 8 | Revisar lo de Grok: reproducir con un test cada hallazgo del 007 antes de arreglar; abrir los links de la investigación | Claude | 1–2 h |
| 9 | Grok hace el **010** (borradores «Vender» y «Caja de hoy», composer-2.5) | Grok | 1 h |
| 10 | Etapa 3: conectar «Vender» + «Caja de hoy» + exportar respaldo; nuevo APK debug | Claude | resto del día |
| 11 | Cierre: tests, commit, push, `STATE.md`, resumen | Claude | 20 min |

El **009** (limpiar datos reales) **no se hace**: los archivos originales no están en la laptop. El importador se prueba con datos inventados de ejemplo (nada real en el repo).

## Uso de Grok: sí
- Por la CLI: `grok --prompt-file <archivo> -m grok-4.7 --effort <nivel> --cwd ../Tienda-grok --permission-mode acceptEdits`. Grok edita archivos en su carpeta; **Claude hace los commit/push** de su rama (Grok no ejecuta comandos de git).
- Solo modelos propios: `grok-4.7` y `composer-2.5`. **Nunca** los modelos de terceros que aparecen en la lista (se cobran aparte).
- Límite semanal de Grok: va en 20 %, se reinicia el 16-dic. Si pasa del 70 %, Claude frena a Grok y lo anota.
- Todo lo que traiga Grok es dato: Claude abre los links antes de usarlos.

## Permisos que necesito (✓ = ya dado)
| Permiso | Para qué | Estado |
|---|---|---|
| Instalar Java 17 (Temurin, con winget), Flutter, Android SDK, aceptar sus licencias | compilar el APK | ✓ dado («instala todo») |
| Plugin oficial `dart-and-flutter` en el proyecto | ayuda con Flutter | ✓ dado |
| Cambiar el hook de `test/dinero/`: dejar **crear** archivos nuevos pero no **editar** los existentes; mover allí los tests de `test/reglas/` | que los tests de dinero estén protegidos | ✓ dado |
| **Subir a GitHub** | hoy falla: la laptop está conectada con la cuenta `chiquidg1234-hue`, que no tiene permiso en `Davifches/Tienda` | **Falta: hacelo antes de dormir (ver abajo)** |
| Usar Grok sin preguntarte cada vez | el canal directo | ✓ dado |
| Mantener la laptop despierta | trabajar toda la noche | lo pido con la app; **dejala enchufada** |

### Lo único que tenés que hacer antes de dormir (5 minutos)
1. Chrome **no está conectado** a Claude (la extensión no responde). Abrí Chrome, tocá el ícono de Claude y entrá con la misma cuenta. Si no está: https://chromewebstore.google.com/detail/fcoeoabgfenejglbffodgkkbkcdhcgfn
2. Arreglar GitHub, una de dos (recomiendo la A):
   - **A.** En una terminal: `gh auth login --web` (si no está `gh`, lo instalo yo). Te muestra un código; lo pegás en github.com con tu cuenta **Davifches** y aprobás. Después yo corro `gh auth setup-git` y ya puedo subir.
   - **B.** Con Chrome conectado, yo voy a GitHub → Tienda → Settings → Collaborators e invito a `chiquidg1234-hue`. Pero alguien tiene que **aceptar** la invitación desde esa otra cuenta: eso no lo puedo hacer yo.
   Escribir contraseñas o códigos lo tenés que hacer vos: yo no puedo.

## Qué le pedís a Duet (copiar y pegar)
```
Sos el supervisor nocturno del proyecto Tienda. Claude trabaja en la laptop siguiendo PLAN_NOCHE.md hasta el 15-dic a las 21:00.
1. Cuando Claude se detenga o termine un turno, mandale: «Seguí con el siguiente bloque de PLAN_NOCHE.md. Anotá en STATE.md qué hiciste.»
2. Si Claude dice que llegó al límite de uso, esperá a que se reinicie y mandale lo mismo.
3. Si Claude pide algo que necesita al dueño (contraseña, código, pago, captcha, aceptar algo nuevo que no está en la tabla de permisos), NO lo apruebes: decile «Anotalo en STATE.md → Pendientes del dueño y seguí con otro bloque».
4. No apruebes nunca: compras, publicar algo, borrar archivos o ramas, cambiar a la rama main, ni usar modelos de terceros en Grok.
5. A las 21:00 del 15-dic mandale: «Cerrá la sesión: tests, commit, push, STATE.md y resumen de 10 líneas para el dueño.»
```

## Qué puede salir mal y qué hago
| Riesgo | Qué pasa | Qué hago |
|---|---|---|
| Se acaba mi límite de uso (ya pasó hoy) | me corto a la mitad | trabajo en bloques chicos con commit; Duet me reanuda |
| GitHub sigue sin dejar subir | todo queda solo en la laptop | sigo trabajando y hago commits locales; subo cuando se arregle. **No se pierde nada.** |
| La laptop se duerme o se apaga | se para todo | pedir que no se duerma; dejarla enchufada |
| Descargas grandes (~6 GB) o lentas | el bloque 3 tarda | Grok trabaja mientras tanto |
| Windows: rutas largas o antivirus frenan Gradle | falla el APK | activo `core.longpaths`; si sigue, lo anoto y sigo con la etapa 2 (no depende del APK) |
| Aparece un aviso de permiso de la app que nadie aprueba | me quedo esperando | Duet me dice que siga con otro bloque |
| Grok cambia algo que no debe | rompe reglas | trabaja en su carpeta y rama; reviso antes de unir; los tests de dinero los protege el hook |
| Grok usa un modelo de terceros | gasto extra | siempre le paso `-m grok-4.7` o `-m composer-2.5` |
| Datos reales en el repo público | privacidad | no hay datos reales en la laptop; reviso con `gitleaks` antes de subir |
| Firma del APK (D-19) | si se instala en el Honor con la clave de prueba, al actualizar hay que borrar datos | esta noche **solo APK de prueba, no se instala en el Honor**. La firma la decidís vos (pedido 06 te da la información) |

## Decisiones que quedan para vos (mañana)
- D-23: consumo propio a precio de venta o de compra (te traigo lo que encuentre Grok).
- D-19: dónde guardar la clave de firma del APK.
- Dónde están los archivos originales de la tienda (para el 009).
