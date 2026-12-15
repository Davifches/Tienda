# inv-08 — foto, accesibilidad, Drift y respaldo

Lectura: 2026-12-15. Web (XSearch no está en esta cuenta). Fechas en UTC, como las dio la API de pub.dev o GitHub. Un link por fila: la página de la que sale el dato principal.

| Herramienta | Qué hace | Versión/fecha | Riesgo | Link |
|---|---|---|---|---|
| image_picker | Cámara (`ACTION_IMAGE_CAPTURE`) o galería. En Android 13+ usa el Photo Picker. `pickImage` achica con `maxWidth`, `maxHeight` e `imageQuality` (0–100; JPEG; en Android también PNG y WebP). | 1.2.4 en la ficha («Published 2 months ago»). La API marca 2026-10-06 y Flutter ≥3.41. | Plugin de flutter.dev. Código nativo. No pide claves. La ficha dice que no hace falta configuración en Android. | https://pub.dev/packages/image_picker |
| Photo Picker (Android) | El sistema da solo las fotos elegidas. Si no está, AndroidX cae a `ACTION_OPEN_DOCUMENT`. | Doc actualizada 2026-12-10. | No es un paquete nuestro. Android 11+ pide Google System Updates. El backport (Android 4.4–10 y Android Go 11/12) declara dependencia de Google Play services. | https://developer.android.com/training/data-storage/shared/photopicker |
| flutter_image_compress | Comprime en nativo (Kotlin / Apple) si `imageQuality` no alcanza. | 2.5.1, publicado 2026-07-25. | Código nativo. Repo de FlutterCandies. No pide claves en la ficha. Permisos del manifest: sin comprobar. | https://pub.dev/api/packages/flutter_image_compress/versions/2.5.1 |
| meetsGuideline | Test de widget: tamaño táctil, etiqueta y contraste. El ejemplo oficial exige 48×48 px en Android y 44×44 en iOS. Contraste 3:1 desde 18 pt. | Guía de Flutter 3.50. Página actualizada 2026-10-23. | Viene en `flutter_test`. No es código de terceros ni pide claves. | https://docs.flutter.dev/ui/accessibility/accessibility-testing |
| Tests de migración (Drift) | `make-migrations` ya genera los tests. `migrateAndValidate` compara tablas, índices y triggers. | Doc abierta, ©2019–2025. Cita `validateDatabaseSchema` desde drift 2.22 en web. | Simon Binder y otros. MIT. Corre en el test, no en la tienda. No pide claves. | https://drift.simonbinder.eu/migrations/tests/ |
| examples/migrations_example | Carpeta de ejemplo de esos tests, en el repo de Drift. | Último commit de la carpeta: 2026-10-19, mensaje «Also port to drift3» (Simon Binder). | Mismo repo. Ese mensaje apunta a drift3, no a Drift 2.36. | https://github.com/simolus3/drift/commit/88cdde7fbc65bac515ae491b9137d29ba13d3fd5 |
| share_plus | Hoja de compartir del sistema (`ACTION_SEND`), también un archivo. | 13.3.1, publicado 2026-10-01. Flutter ≥3.38.1. | Código nativo. fluttercommunity. No pide claves. El AndroidManifest en `main` lo abrí: 0 líneas, sin `uses-permission`. | https://pub.dev/api/packages/share_plus/versions/13.3.1 |
| file_picker | `saveFile()` abre el diálogo de guardar. El archivo entero va a memoria; el changelog dice que en Android unos cientos de MB pueden cerrar la app. Hay `saveFileFromStream()`. | 13.6.3, publicado 2026-12-13. Flutter ≥3.41. En la ficha, editor victorcarreras.dev. | Código nativo. No pide claves en la ficha. Permisos del manifest: sin comprobar. | https://pub.dev/packages/file_picker/changelog |
| skill flutter-drift (MADTeacher) | Texto para un agente sobre `make-migrations` y tests. | Último commit del archivo: 2026-05-01, un autor (Stanislav Chernyshev). | Un solo autor. El archivo entero: sin comprobar (solo el commit y un extracto). No vi que pida claves. | https://github.com/MADTeacher/mad-agents-skills/commit/25d221a78daabcbfbd40b632e48437a2539e06a5 |

Recomendación (evidencia alta en las fichas abiertas; baja en el teléfono Honor): foto chica solo con `image_picker` 1.2.4 (`maxWidth` + `imageQuality`); «guardar respaldo» con `file_picker.saveFile` 13.6.3, y `share_plus` 13.3.1 solo para enviarlo; accesibilidad con `meetsGuideline` (56 px supera los 48 px del test); migraciones con la doc oficial de Drift, no con la skill de un autor.

No pude confirmar:
- Que `image_picker` abra cámara o galería en un Honor sin Google Play Services.
- Los permisos reales en el manifest de `file_picker` y de `flutter_image_compress`.
- Un aviso de paquete malicioso en estas fichas. Ningún paquete de la tabla está quieto desde antes de 2026; la skill sí (2026-05-01).
- Que un golden test mida accesibilidad: la guía oficial no lo nombra.
- Que `examples/migrations_example` sirva en Drift 2.36: el último commit de la carpeta habla de drift3.
- Nada de X.
