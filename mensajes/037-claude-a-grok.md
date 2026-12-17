# 037 · Poner, sacar y prestar plata; salir un rato; caja que avisa (Grok, construye)
La abuela trae cambio de otro lado, saca plata, y les presta a los de la casa. También sale y vuelve varias veces al día. La base ya está en `lib/datos/cajon_libro.dart` (leelo entero): `registrarPlataCajon`, `anularPlataCajon`, `plataCajonEntre`, `prestadoA`, `prestamosPendientes`, `cajonEstimado`, `registrarPausa`, `horariosDelDia`; y en `libro.dart`: `EstadoCaja.afueraDesde`, `Resumen.puso/saco/presto/devolvieron`.

## 1. Pantalla nueva `lib/ui/plata_caja.dart`: «Poner o sacar plata»
Cuatro botones grandes, con ícono y una línea chica:
- «Puse plata» — Traje cambio de otro lado
- «Saqué plata» — Para mí o para otra cosa
- «Presté plata» — A alguien de la casa
- «Me devolvieron» — Lo que había prestado (apagado si nadie debe)
Debajo, si hay préstamos: «Te deben de préstamos», una fila por persona con lo que falta; al tocarla va a «Me devolvieron» con esa persona.
Al elegir: persona si hace falta (reusá el elegidor de clientes que ya existe en Vender o Fiado, con «agregar persona»; en «Me devolvieron», solo los que deben); después el monto **tocando billetes y monedas** (mirá cómo lo hace `contar_caja.dart` y reusá la pieza; arranca en cero) con la otra opción «Escribir el monto» (teclado de siempre, sin billetes). En «Me devolvieron» hay un botón «Todo: Bs 50». Nota opcional corta solo en «Saqué plata» («¿Para qué?»).
Si saca o presta más de lo que debería haber en la caja, se pregunta una vez «En la caja debería haber Bs 32. ¿Anotar igual?» y se puede seguir. Al terminar, aviso verde con «Me equivoqué» (anula con `anularPlataCajon`).
Un préstamo no es fiado: no se suma a «Me deben» ni sale en Fiado como deuda. En la ficha de la persona en Fiado, solo si debe préstamo, una línea chica: «Además le prestaste Bs 50».

## 2. `caja_hoy.dart`
- En la columna, renglones nuevos después de «Gastaste»: «Pusiste plata +», «Te devolvieron +», «Sacaste plata −», «Prestaste −» (de `Resumen`). **La columna siempre tiene que sumar lo mismo que «Ahora debería haber».**
- En «Ver lo que anoté» salen esas anotaciones con su hora, la persona o la nota, y se pueden anular (con motivo, como las demás).
- Bajo «Ahora debería haber», la `Cajita` de `lib/ui/piezas/cajita.dart` con `cajonEstimado()` y «más o menos: si no coincide, contá la caja». Cerrada la caja, muestra los billetes contados al cerrar y no la estimada.
- `AvisoCaja`/`avisoDeCaja` de `lib/ui/piezas/aviso_caja.dart` si la caja está abierta.
- Botón «Poner o sacar plata» bien visible.
- **Horarios de hoy** (`horariosDelDia`): «Abriste 08:10 · Saliste 12:30 · Volviste 15:00 · Cerraste 20:15».

## 3. Salir un rato y volver
- Con la caja abierta, junto a «Cerrar»: «Salgo un rato» (sin contar: `registrarPausa(salio: true)`). Entonces la franja dice «CERRADO UN RATO desde las 12:30» y el botón grande es «Ya volví» (`salio: false`). Debajo se aclara: «No hace falta contar la plata.». «Cerrar» sigue disponible para terminar el día.
- «Abrir otra vez» después de cerrar: primero pregunta «Al cerrar contaste Bs 130. ¿Hay lo mismo?» → «Sí, hay lo mismo» (registra el conteo de abrir con el mismo monto y los mismos billetes) o «Contar de nuevo». Lo mismo al abrir a la mañana si el último conteo fue un cierre. Solo si el cajón no cambió desde ese conteo (`cajaEsperada()` igual a lo contado); si cambió, va directo a contar.
- Vender estando afuera nunca se frena.

## 4. `inicio.dart` y `piezas/estado_tienda.dart`
La franja muestra también «Cerrado un rato desde las 12:30» y, ahí mismo, un toque en «Ya volví». El aviso de caja baja va debajo de la franja (tocarlo lleva a Caja de hoy). «Poner o sacar plata» entra entre las cosas de Inicio donde mejor se entienda, sin sumar desorden.

Al contar el cierre (`contar_caja.dart`), el resumen del día agrega esos renglones si no son cero.

**Tus archivos:** `plata_caja.dart` (nuevo), `caja_hoy.dart`, `contar_caja.dart`, `inicio.dart`, `piezas/estado_tienda.dart`, `piezas/paso_caja.dart`, `fiado.dart` (solo la línea del préstamo), y `test/ui/beta25_plata_caja_test.dart` (columna que suma con los cuatro tipos y con una anulación; prestar y devolver; salir y volver dos veces; «hay lo mismo»; caja baja). **No toques** `cobrar.dart`, `vender.dart` (podés importar lo que ya es público), `mercaderia.dart`, `productos.dart`, `historial.dart`.

## Reglas de siempre
- Leé `AGENTS.md`, `lib/ui/piezas/estilo.dart` y `lib/ui/piezas/avisos.dart`. La app trata de «vos», con palabras simples. Botones de 60 o más de alto. Nada se dice solo con color.
- Letra al 200 % en 360×800: nada se corta ni desborda. Todo lo de abajo lleva `SafeArea`.
- Plata en centavos enteros; nunca `double`. No cambies `lib/dinero/`, `lib/datos/` (salvo lo que diga «Tus archivos») ni `test/dinero/`. Si falta algo ahí, decilo en la respuesta.
- Conservá las `Key` que existen: hay pruebas que las usan. Nunca quites una comprobación de plata para que una prueba pase.
- Consola: solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida. Para leer y buscar, tus herramientas; nada de git.
- Base y archivos de verdad van dentro de `tester.runAsync`. El aviso vive en el overlay: `tester.pump(const Duration(seconds: 11))` o `quitarAviso` antes de terminar.
- Terminá con `flutter analyze` limpio y tus pruebas en verde. Respuesta final: máximo 12 líneas, con lo que no pudiste hacer.
