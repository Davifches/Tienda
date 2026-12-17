# 036 · La cajita al cobrar, y el vuelto con lo que hay en la caja (Grok, construye)
La abuela cobra y la app le sugiere billetes de vuelto que quizá no tiene. Ahora la app sabe, más o menos, qué billetes y monedas hay: `Libro.cajonEstimado()` (en `lib/datos/cajon_libro.dart`) devuelve un `Cajon?` (`lib/dinero/cajon.dart`; leé ese archivo entero: `Cajon`, `darCon`, `juntar`, `piezasDelPago`, `piezasProbables`, `vueltoFacilConCaja`). NULL = no se sabe.

## 1. Pieza nueva `lib/ui/piezas/cajita.dart`
`Cajita`: un cajón de plata dibujado (formas de Flutter, sin imágenes ni copiar el diseño de un billete real). Casilleros: arriba billetes 200, 100, 50, 20, 10; abajo monedas 5, 2, 1, 0,50, 0,20, 0,10. Cada uno con su número grande y «×3». Billete = rectángulo con un color suave propio (10 azul, 20 naranja, 50 violeta, 100 rojo, 200 marrón); moneda = círculo. Los que están en cero se ven apagados, con «×0».
Título: «En tu caja hay más o menos Bs 131». Con `cajon` NULL: «Contá la caja por billetes y te digo con qué dar el vuelto.» y ningún número inventado.
Animación: recibe `entra` y `sale` (denominación → cantidad). Lo que entra cae a su casillero y cambia el número; después lo que sale sube y se va, y cambia el número. Menos de 1,5 s en total, termina sola (nada en bucle: `pumpAndSettle` tiene que terminar) y no traba ningún botón. Con `MediaQuery.disableAnimationsOf(context)` muestra directo el resultado. `Semantics` con el contenido en palabras.
También `CajitaChica`: un renglón de unos 56 de alto, con un dibujo chico del cajón y «Tu caja: Bs 131 · 1 de 50 · 2 de 20…», que al tocarlo abre la grande en una hoja.

## 2. `cobrar.dart`
- `PantallaCobrar` y `PantallaVuelto` reciben `Cajon? cajon` (opcional, la caja ANTES de esta venta). NULL = todo funciona como hoy.
- **Cobrar:** `CajitaChica` bajo el total. «Venta en QR» se tiene que seguir viendo sin bajar en 360×800. En cada botón de billete, chico debajo: «vuelto Bs 47»; y si `darCon(vuelto, juntar(cajon.piezas, piezasDelPago(b, b)))` da NULL, «sin cambio justo» con un ícono de atención. Se puede tocar igual.
- **Vuelto:** las fichas salen de `darCon(vuelto, juntar(cajon.piezas, piezasDelPago(primero, ahora)))`, con «Dale de tu caja» en vez de «Por ejemplo». Si da NULL: «En tu caja no hay ese cambio justo» y las ideas pasan arriba, bien grandes. Las ideas («Me dio Bs 3 más: le doy Bs 50») salen de `vueltoFacilConCaja` cuando hay cajón; sin cajón, de `vueltoMasFacil` como hoy. Si tampoco hay ideas: «Pedile que te pague con menos, o conseguí cambio.». Si el vuelto no es múltiplo de 0,10, quedate con el comportamiento de hoy.
- Abajo de las fichas, la `Cajita` con la animación: entra lo que pagó y sale el vuelto. Al tocar «Me dio Bs 3 más» se vuelve a animar.
- El monto del vuelto, lo que se anota y las reglas de «Me equivoqué» no cambian en nada.

## 3. `vender.dart`
Antes de abrir Cobrar, leé `cajonEstimado()` y pasalo. Si falla, NULL: nunca frena una venta. Mirá los demás lugares que abren `PantallaCobrar`.

## 4. Aviso de caja baja
Pieza nueva `lib/ui/piezas/aviso_caja.dart`: función pura `String? avisoDeCaja(int? esperada, Cajon? cajon)`: si `esperada` no es NULL y está por debajo de `cajaBajaCentavos`: «Queda poca plata en la caja: Bs 32.»; si no, y el cajón se conoce y `cajon.cambio < pocoCambioCentavos`: «Te queda poco cambio: Bs 12 en monedas y billetes de 10. Conseguí cambio.»; si no, NULL. Y un cartel amarillo `AvisoCaja(texto)`. Mostralo en Cobrar solo si entra sin tapar nada; en Inicio y en Caja lo pone otro encargo.

**Tus archivos:** `piezas/cajita.dart`, `piezas/aviso_caja.dart`, `cobrar.dart`, `vender.dart`, y pruebas nuevas `test/ui/beta25_cajita_test.dart` (fichas salen de la caja; sin 50 no promete un 50; caja NULL = como antes; animación termina; letra 200 %; aviso de caja baja). **No toques** `caja_hoy.dart`, `inicio.dart`, `mercaderia.dart`, `productos.dart`, `historial.dart`.

## Reglas de siempre
- Leé `AGENTS.md`, `lib/ui/piezas/estilo.dart` y `lib/ui/piezas/avisos.dart`. La app trata de «vos», con palabras simples. Botones de 60 o más de alto. Nada se dice solo con color.
- Letra al 200 % en 360×800: nada se corta ni desborda. Todo lo de abajo lleva `SafeArea`.
- Plata en centavos enteros; nunca `double`. No cambies `lib/dinero/`, `lib/datos/` (salvo lo que diga «Tus archivos») ni `test/dinero/`. Si falta algo ahí, decilo en la respuesta.
- Conservá las `Key` que existen: hay pruebas que las usan. Nunca quites una comprobación de plata para que una prueba pase.
- Consola: solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida. Para leer y buscar, tus herramientas; nada de git.
- Base y archivos de verdad van dentro de `tester.runAsync`. El aviso vive en el overlay: `tester.pump(const Duration(seconds: 11))` o `quitarAviso` antes de terminar.
- Terminá con `flutter analyze` limpio y tus pruebas en verde. Respuesta final: máximo 12 líneas, con lo que no pudiste hacer.
