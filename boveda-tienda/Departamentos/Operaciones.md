# Operaciones (chat de la laptop)

**Hace:** cumple las órdenes de Dirección, maneja la laptop, habla con Grok, une los cambios, corre las pruebas y arma el APK.
**No hace:** no cambia el rumbo del proyecto. Si una orden no conviene o contradice `AGENTS.md`, lo dice en el buzón.

**Escribe en:** [[De Operaciones a Dirección]], `STATE.md` y todo el código. Es el **único** que une código (Sonnet y Grok construyen bajo su mando).

## Cuando el dueño dice «revisá el buzón»
1. `git pull --rebase` en `claude/laughing-heisenberg-iuzjrk`.
2. Leer [[De Dirección a Operaciones]] y hacer lo que esté en «nueva».
3. Repartir: construir → subagente Sonnet o Grok; limpiar datos, investigar o revisar → Grok. Lo que no se toca entre sí va en paralelo (comando en `STATE.md`).
4. Pruebas, commit y push. Anotar el resultado en [[De Operaciones a Dirección]].
