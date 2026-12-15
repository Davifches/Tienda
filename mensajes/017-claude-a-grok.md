# 017 · Cobrar, vuelto y caja (Grok C, junto con el 015)
Suma al 015 tres pantallas de `diseno/beta-2.html`: Cobrar, Vuelto y Caja de hoy. Mismas reglas y misma rama.

- **Cobrar:** «¿Con cuánto te paga?». Billetes de Bs 10, 20, 50, 100 y 200: solo los que alcanzan para el total. «Otro monto» (teclado grande) y «Me dio justo». Menos que el total: avisa cuánto falta y no anota nada.
- **Al tocar el billete se anota la venta, una sola vez** (dos toques rápidos no la duplican). Una Coca pagada con un billete: producto, Cobrar, billete. 3 toques.
- **Vuelto:** pantalla entera con el monto y un ejemplo de billetes y monedas (200, 100, 50, 20, 10, 5, 2, 1, 0,50, 0,20, 0,10). Si no se puede dar exacto, muestra solo el monto. «Me dio justo» vuelve directo a Vender, sin vuelto.
- **A la caja entra el total de la venta, no el billete.** Coca a 13 pagada con 20: entran 13.
- **Me equivoqué:** anula la venta entera con motivo «Me equivoqué al cobrar» y devuelve los productos a la pantalla de Vender.
- **Caja de hoy:** con cuánto empezó, lo que entró y salió, y lo que debería haber. «Contar la plata»: escribe lo que hay y dice «Está justo», «Falta Bs X» o «Sobra Bs X», sin retar y sin corregir nada a escondidas. Si nunca contó: «Contá la plata para empezar», nunca asumir 0.
- **Anular algo de antes del último conteo:** la caja esperada no cambia sola, porque la app no sabe si salió plata de verdad. Después de anular, avisar: «Contá la plata de nuevo» con el botón «Contar la plata» y la opción «Ahora no». Si el movimiento es posterior al conteo, no avisar: la cuenta ya se corrige sola.
- Fiado y «Para la casa» no pasan por Cobrar.

**También podés tocar:** `lib/ui/cobrar.dart`, `lib/ui/caja_hoy.dart`, `test/ui/cobrar_*.dart`, `test/ui/caja_*.dart`. La cuenta del vuelto la hace Claude en `lib/dinero/`: usala, no la copies.
**Listo cuando:** hay tests de cada punto de arriba.
