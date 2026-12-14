# Resultado parcial — bloques 4 y 6 (14 dic 2026)

Niveles: **A** doc oficial leída · **B** varias fuentes · **C** una fuente · **D** mi criterio. Los links son de resultados de búsqueda (extracto leído, no la página entera): donde importa, lo digo.

## Pregunta del dueño: ¿cómo ve las cuentas el familiar?
Tres caminos, del más fácil al más difícil:
| Camino | Dificultad | Qué hace | Problema |
|---|---|---|---|
| 1. Solo en el teléfono + respaldo manual (archivo) | Muy fácil | Ella toca «Respaldar» y comparte el archivo | Se olvidará (justo su problema). No sirve como «automático». |
| 2. **Respaldo semanal automático a una base en la nube, y el familiar abre la app en modo lectura** | Media | La app sube lo nuevo sola 1 vez por semana (o al detectar internet) | Necesita una cuenta de nube gratuita y que el teléfono deje correr la tarea |
| 3. Sincronización en vivo entre teléfonos | Difícil | Todo al instante | Más piezas y más errores; no hace falta para un regalo |

**Elegido: camino 2, pero en dos pasos** (nivel D para el orden, A para los datos de abajo): primero la app **solo local** (funciona sin nada de nube); después se agrega el envío semanal. Así lo importante no espera a lo difícil, y el envío semanal se puede probar sin riesgo (es reversible).

## Dónde guardar lo que se sube (bloque 6, costos)
| Opción | Gratis | Dato clave | Nivel | Link |
|---|---|---|---|---|
| **Firebase, plan Spark (Firestore)** | Sí, sin tarjeta | 1 GiB, 50 000 lecturas y 20 000 escrituras por día; una tienda chica usa una fracción | A | https://firebase.google.com/pricing |
| Supabase gratis | Sí | **Pausa el proyecto tras 1 semana sin actividad**; un envío semanal queda justo en el borde | A | https://supabase.com/docs/guides/platform/free-project-pausing |
| Revisar a mano cada semana | Sí | No es automático | D | — |

**Elegido provisional: Firebase Spark (Firestore).** Supabase se descarta por la pausa. Falta comprobar con una prueba: el costo real de configurar las cuentas, y que no pida tarjeta al crear el proyecto (sin comprobar: la página dice «No payment method needed» para Spark en el extracto, pero no creé un proyecto).
Encaja con la regla 9: cada movimiento tiene UUID, así que subir dos veces no duplica.

## ¿Se puede hacer «automático cada semana» en Android?
- Android no deja repetir tareas en segundo plano más seguido que cada 15 minutos; semanal es posible con WorkManager (paquete `workmanager` de Flutter). Nivel A. https://developer.android.com/develop/background-work/background-tasks/persistent/getting-started/define-work
- **Riesgo sin comprobar:** algunas marcas (Honor incluida) matan tareas en segundo plano para ahorrar batería. Se prueba en el teléfono real. Plan B: además, subir al abrir la app si pasó más de una semana desde el último envío. Nivel D.

## Seguridad (regla 11)
La clave del proyecto de nube **no va en el repo**. El familiar entra con su cuenta; las reglas de Firestore deben dejar solo-lectura al familiar. Esto se diseña antes de construir.

## Lo que falta
Bloques 3 (oficio de construcción), 5 (datos y dinero: fotos de producto, ganancia, migración) y la verificación de los pedidos de Grok. Siguiente paso en `STATE.md`.
