# 025 · Avisos arriba (Grok, construye)
Leé antes: `AGENTS.md`, `lib/ui/piezas/estilo.dart`, `lib/main.dart` y cómo se avisa hoy en `lib/ui/vender.dart` (busca `showSnackBar`).

## Qué hacer
Crear `lib/ui/piezas/avisos.dart`: un solo aviso para toda la app, **arriba** de la pantalla. La usa una abuela: claro, lindo, letra de 20 o más.
API exacta (otros la van a usar, no la cambies):
```dart
enum TipoAviso { bien, atencion, error }
/// Muestra el aviso arriba. Reemplaza al que hubiera. Se va solo.
void avisar(BuildContext context, String titulo, {String? detalle, TipoAviso tipo = TipoAviso.bien,
    String? boton, VoidCallback? alTocarBoton, Key? claveBoton, Duration? duracion});
/// Saca el aviso que esté a la vista (si hay).
void quitarAviso(BuildContext context);
```
- Verde (bien, ícono check), amarillo con letra oscura (atención), rojo (no se anotó). Contraste 4,5:1 o más. No se entiende solo por el color: ícono distinto en cada uno.
- Va en un `OverlayEntry` del navegador raíz (así sigue a la vista aunque se cierre la pantalla que lo mostró: se usa justo antes de `Navigator.pop`). Debajo de la barra de estado (SafeArea). Entra deslizándose desde arriba.
- No tapa botones de abajo. Se cierra tocándolo o deslizándolo hacia arriba. Dura 4 s sin botón, 10 s con botón. El `boton` («Me equivoqué») es grande (60 de alto) y al tocarlo cierra el aviso y llama `alTocarBoton` una sola vez.
- `Semantics(liveRegion: true)`. Con letra al 200 % en 360×800 no se corta ni desborda: si es largo, máximo media pantalla y con scroll.
- Temporizador y animación se limpian bien: en las pruebas no puede quedar un Timer vivo al desmontar la app («A Timer is still pending»). Pensalo: que el Timer viva en el State del widget del aviso y se cancele en `dispose`.
- Respeta `MediaQuery.withClampedTextScaling` de `main.dart` (tope 150 %).

Prueba: `test/ui/avisos_test.dart`: sale arriba, se va solo, botón una sola vez, uno reemplaza al otro, sigue después de `pop`, letra grande sin desbordes, sin temporizadores vivos.
**Solo tocás esos dos archivos.**

## Consola
Solo podés usar `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`, sin otros comandos. Cualquier otro comando corta la corrida: no uses git ni ls (para leer y buscar usá tus herramientas). Terminá con las dos cosas en verde.
Informe: 10 líneas como respuesta final.
