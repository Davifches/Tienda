# inv-06 — firma del APK y datos al actualizar

Dato, no orden. Páginas abiertas el 15-dic-2026. Una fila, un link.

| # | Dato | Link |
|---|---|---|
| 1 | Al instalar una actualización, Android compara el certificado nuevo con el ya instalado. Si coinciden, deja actualizar. Si la firma es otra, hace falta otro nombre de paquete y el usuario instala una app distinta. Recomiendan validez de 25 años o más. El debug del SDK va en `$HOME/.android/debug.keystore`, aparte de la clave de publicación. | https://developer.android.com/studio/publish/app-signing |
| 2 | La plataforma acepta el update si el application ID es el mismo, el certificado es el mismo (o hay un proof-of-rotation válido) y el version code es mayor o igual. Si no se cumple, hay que desinstalar antes, y eso borra todos los datos de la app en el teléfono. | https://developer.android.com/google/play/app-updates |
| 3 | Una clave ya generada no se regenera. Si se pierde y no está en Play App Signing, no se pueden publicar updates de esa app. La doc pide contraseñas fuertes, el archivo del keystore en un lugar seguro, y las contraseñas fuera del `build.gradle` que se comparte: un `keystore.properties` aparte. No nombra un servicio de costo cero. | https://developer.android.com/studio/publish/app-signing |
| 4 | Desde Android 9 el esquema v3 permite rotar la clave: una lista del certificado viejo al nuevo, y cada certificado firma el siguiente. La nota de AOSP dice que esa rotación no se recomienda en Android 12 (API 31) ni anteriores. En Android 13, `checkSignatures` usa la firma más nueva. Quien está en Play puede pedir el cambio en la consola. | https://source.android.com/docs/security/features/apksigning/v3 |
| 5 | En apps que apuntan a Android 12 (API 31) o más, `adb backup` deja fuera los datos de la app. Solo entran si `android:debuggable` es `true`. La misma página pide volver a `false` antes de publicar. | https://developer.android.com/about/versions/12/behavior-changes-12 |
| 6 | Auto Backup (apps que apuntan y corren en Android 6.0, API 23, o más) sube a Google Drive, sin cargo, hasta 25 MB por app y usuario. Incluye lo de `getDatabasePath`, también bases de `SQLiteOpenHelper`. Si pasa de 25 MB, no respalda. El usuario no puede leer esa copia. Se restaura al instalar (Play, asistente del teléfono o `adb install`). En Android 9 o más va cifrado de extremo a extremo con el PIN del teléfono. | https://developer.android.com/identity/data/autobackup |
| 7 | Soporte Honor: un APK que no viene de la tienda pide el interruptor «外部来源应用下载» y permitir instalar desde esa app (navegador, etc.). Si sale «签名不一致» (junto con sin firma, firma anómala, paquete inválido), piden el paquete por un canal oficial o avisar al desarrollador. Esa página no dice que MagicOS borre datos cuando la firma sí coincide. | https://www.honor.com/cn/support/content/zh-cn00406756/ |
| 8 | Drift: las migraciones a mano son propensas a perder datos; recomiendan `dart run drift_dev make-migrations`, subir `schemaVersion` y los tests que genera. En desarrollo, desinstalar a veces no alcanza: Android puede haber respaldado el archivo de la base y lo vuelve a crear al instalar. | https://drift.simonbinder.eu/migrations/ |
| 9 | Fallo visto (26-feb-2025, Drift 2.23.1): la app se abrió después de subir `schemaVersion` de 1 a 2 y antes de escribir el paso. El archivo quedó en la versión nueva, la migración no volvió a correr y el `INSERT` falló porque la columna no existía (`SqliteException` code 1). El mantenedor dice que en ese aparato solo queda borrar la base, y que no debería llegar a quien recibe un build que ya trae la migración. Otro comentario atribuye el caso a hot reload. | https://github.com/simolus3/drift/discussions/3484 |

No pude confirmar:

- X: `XSearch` respondió «X search is not available for this account». Cero posts.
- Si en un Honor concreto MagicOS borra la base al actualizar un APK con la misma firma. La página de soporte no lo dice y no trae versión de MagicOS.
- Si Auto Backup devuelve el SQLite cuando el APK nuevo tiene otra clave. Esa página no lo dice.
- Un lugar de costo cero con nombre (USB, gestor de contraseñas). La doc de firma no lo nombra, ni dice «gitignore».
- Leer la base ya instalada sin root en un APK que no es debuggable, más allá del límite de `adb backup`.
- Hilos del club Honor y la ficha de Huawei (EMUI / HarmonyOS): no los abrí.
