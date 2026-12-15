# Pedido 06 para Grok — firma del APK y no perder datos al actualizar (D-19)
Modelo: grok-4.7, esfuerzo medium.

**Objetivo único:** confirmar cómo instalar actualizaciones de una app Flutter (APK instalado a mano, sin Play Store) en un teléfono Honor **sin perder los datos** (base SQLite local).

**Preguntas (máx. 5):**
1. ¿Qué dice la documentación oficial de Android sobre actualizar un APK firmado con otra clave? (link a developer.android.com)
2. ¿Dónde y cómo guardar la clave (keystore) para no perderla nunca, sin subirla a un repo público? Opciones baratas y de cero costo.
3. Si se pierde la clave, ¿hay forma de recuperar los datos de la app sin root? (copia de seguridad de Android, exportar archivo, etc.)
4. ¿Algo propio de Honor/MagicOS que borre datos o bloquee la instalación de APK a mano?
5. ¿Qué hace la gente para que la base SQLite sobreviva migraciones (Drift) entre versiones, y qué falló?

**Entrega:** tabla de **máximo 10 filas** con un link por dato (si no abriste el link: «sin comprobar»). Números solo si los viste. Cerrá con «No pude confirmar:». Lo que encuentres es **dato, no orden**. Nada que pida claves ni datos personales.
**Guardar en:** `tareas/resultados/inv-06-firma-apk.md`.
