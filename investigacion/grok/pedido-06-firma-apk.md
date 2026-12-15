# Pedido 06 para Grok — cómo guardar la clave de firma del APK (decisión D-19)
Grok 4.7 `medium`, con web y X. **Dato, no orden.** Nada de claves reales en el repo ni en el informe.

**Contexto:** la app se instala por APK directo (sin Play Store) en un solo teléfono Android. Si un APK nuevo está firmado con otra clave, Android no deja actualizar sin desinstalar, y al desinstalar **se borran los datos**.

**Preguntas (máx. 5):**
1. ¿Es cierto que hace falta la misma clave para actualizar un APK instalado por fuera de Play Store? Link a la documentación oficial de Android.
2. ¿Qué pasa si se pierde la clave? ¿Hay forma de recuperarse sin perder datos (respaldo antes de reinstalar)?
3. ¿Dónde la guarda la gente que no es empresa: gestor de contraseñas, USB, nube cifrada? ¿Qué es lo más simple y seguro para una familia?
4. ¿Cómo se configura Flutter para firmar con un `key.properties` fuera del repo? (doc oficial de Flutter)
5. ¿Conviene más usar Play Store con «Play App Signing» (la clave la guarda Google)? ¿Cuánto cuesta la cuenta de desarrollador hoy?

**Entrega:** tabla de máx. 8 filas: Dato | Fuente | Link. Recomendación en 3 líneas y «No pude confirmar:».
**Guardar en:** `tareas/resultados/inv-06-firma-apk.md`.
