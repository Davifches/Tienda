---
name: cerrar-sesion
description: Cierra una sesión de trabajo del proyecto Tienda: tests, commit, push y STATE.md. Usar al terminar cualquier tarea.
---
1. Correr los tests que existan (ver "Comandos" en AGENTS.md). Si fallan, decirlo; no cerrar como «listo».
2. Si una función de FUNCIONES.json quedó probada de punta a punta, poner `passes: true` con la evidencia (comando y resultado). Nunca borrar entradas.
3. Actualizar SOLO mi sección de STATE.md: qué se hizo, qué falló, «Siguiente paso» concreto.
4. Revisar que no haya claves, teléfonos, nombres de clientes ni datos reales (regla 11): este repo es público; los datos reales van en `Tiendiita`.
5. Commit con mensaje claro y push a la rama de la sesión. Si dejé trabajo a Grok: escribir `mensajes/NNN-claude-a-grok.md` y reescribir `MENSAJE_PARA_GROK.md`.
