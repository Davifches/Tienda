# inv-07 — cómo ve las cuentas el familiar

Lectura: 2026-12-15. Web (XSearch no está en esta cuenta). Un link por fila, el de la página abierta. Números solo de esa página.

| Opción | Costo | Dificultad | Riesgo | Link |
|---|---|---|---|---|
| Spark | Sin dato de pago. El ejemplo de esa página: 20.000 escrituras y 50.000 lecturas de Firestore al día, sin costo. | Crear el proyecto. Auth (casi todas las vías) está en la lista gratis; el teléfono, no. | Si se pasa el cupo gratis de un producto en el mes, ese producto se apaga el resto del mes. Enlazar facturación pasa el proyecto a Blaze. | https://firebase.google.com/docs/projects/billing/firebase-pricing-plans |
| Cupo Firestore | 1 GiB; 50.000 lecturas, 20.000 escrituras y 20.000 borrados al día; 10 GiB de salida al mes. Una base gratis por proyecto. El cupo diario se reinicia cerca de medianoche, hora del Pacífico. | Cabe en un resumen semanal. | TTL, PITR, copias, restaurar y clonar no entran en el gratis: piden facturación. | https://firebase.google.com/docs/firestore/quotas |
| Reglas «uno escribe, otro lee» | Un `get()` de rol cobra una lectura. | Hay que nombrar al uid. El emulador prueba anónimo o un uid concreto. | Por defecto está cerrado. `if true`: quien adivine el id del proyecto lee, cambia o borra. `auth != null`: entra cualquier sesión. | https://firebase.google.com/docs/firestore/security/insecure-rules |
| Auth anónima | Sin cifra en esta página. | La abuela no escribe un Gmail: la app llama `signInAnonymously`. | Es una cuenta temporal, no una persona. Otro teléfono puede crear otra. Si se activa la limpieza de Identity Platform, Firebase puede borrar anónimos de más de 30 días. | https://firebase.google.com/docs/auth/android/anonymous-auth |
| Enlace por correo | Spark: 5 correos de enlace al día. Para más, la página pide un instrumento de pago. | Hace falta un buzón y abrir el enlace. No es la pantalla de Gmail. | El tope es bajo y «puede cambiar sin aviso». | https://firebase.google.com/docs/auth/limits |
| Hoja de compartir | Sin precio: es el sistema. Texto o un archivo (`ACTION_SEND`). | Un toque. Ella elige WhatsApp u otra app si está instalada. | No sale solo. Si no toca, el familiar no ve nada. | https://developer.android.com/training/sharing/send |
| Telegram `sendMessage` | No vi tarifa para un texto. El broadcast gratis llega a 30 mensajes por segundo; por encima, 0.1 Stars. | Hay que llamar a la API por HTTPS. | Cada bot tiene un token. Si el token va en la app, quien lo copie envía en su nombre. El texto máximo que vi: 4.096 caracteres. | https://core.telegram.org/bots/api |
| Supabase gratis | Plan Free. En esa página no hay un precio en dólares. | Hay que generar actividad. | Pausa el Free con poca actividad en 7 días. Dice que unas pocas peticiones al día en la semana suelen bastar, y que a veces no. Aviso cerca de una semana antes. Restaurar: hasta 1 año. Página del 22 sep 2026. | https://supabase.com/docs/guides/platform/free-project-pausing |
| WorkManager semanal | API del sistema. | El intervalo mínimo es 15 minutos. Una semana entra. | El intervalo es el mínimo entre corridas; la hora la decide el sistema. Si la red no está en esa ventana, esa corrida puede no hacerse. | https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work |
| Segundo plano en Honor | Sin cifra. | A mano: quitar «Manage automatically», permitir segundo plano, «Don't allow» en optimización de batería, y apagar el ahorro. | Honor escribe que el ahorro cierra apps de fondo y que, si siguen mucho tiempo, el sueño de Android las para. No nombra WorkManager. | https://www.honor.com/global/support/content/en-us00428704/ |

Recomendación (A en las páginas de arriba; el orden es criterio): resumen a Firestore Spark, reglas por uid concreto (escribir solo el de la abuela, leer el del familiar), y subirlo al abrir la app si pasó una semana; WorkManager solo de más, porque Honor documenta que mata el fondo. Si eso falla, la hoja de compartir.

No pude confirmar:
- Crear el proyecto: no lo creé. La doc dice que Spark no pide dato de pago.
- Si pasarse del cupo diario apaga Firestore el resto del mes o solo hasta medianoche Pacífico: las dos páginas de Firebase no coinciden.
- Que un uid anónimo siga igual si se borran los datos de la app o se cambia el teléfono.
- Google Drive y la API de WhatsApp Business: no abrí esas páginas.
- Un Honor o Huawei de este año con un trabajo semanal. En https://dontkillmyapp.com/huawei vi el corte a los 60 minutos en algunas EMUI, PowerGenie sin apps ajenas, y un Honor 9 Lite. No es este aparato. Honor manda activar Smart tune-up; esa página, apagarlo.
- Fiado. En https://docs.develop.pmbh.vn/en/modules/core/lite/prds/PRD-HOM-001-home-dashboard.html el dueño ve lo cobrado hoy, desde las 00:00, y el top 10 del día por cantidad. No vi deudas.
- Fijar un rol con custom claims sin pasar a Blaze.
- Nada de X.
