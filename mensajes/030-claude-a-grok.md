# 030 · Caja: abrir a la mañana, cerrar a la noche (Grok, construye)
Leé: `AGENTS.md`, el punto 4 de `boveda-tienda/Encargo beta 2.4.md`, `lib/ui/piezas/avisos.dart`, `estilo.dart`, `lib/ui/caja_hoy.dart`, `gasto.dart`, y en `lib/datos/libro.dart`: `MomentoCaja`, `denominacionesCentavos`, `registrarConteoCaja`, `cajaDelDia`, `EstadoCaja`, `ConteoCajaVista`, `cajaEsperada`, `resumenEntre`, `cajaEntre`.

## Qué tiene que pasar
1. **`lib/ui/contar_caja.dart` (nueva):** contar por billete (Bs 200, 100, 50, 20, 10) y moneda (Bs 5, 2, 1, y 50, 20, 10 centavos; visto en bcb.gob.bo). Cada uno con su dibujo simple (billete = rectángulo de color, moneda = círculo), − y + grandes, y tocar el número para escribirlo. Cuánto suma cada renglón y el TOTAL siempre a la vista. Opción «Escribir el total nomás» para quien no quiere contar por billete. Constructor: `PantallaContarCaja({required MomentoCaja momento})`. Salir con algo contado: preguntar.
2. **Abrir la caja:** «¿Con cuánto empiezas hoy?». Guarda con `momento: abrir` y los billetes. Aviso: «Caja abierta con Bs 85».
3. **Cerrar la caja:** primero ella cuenta, y recién al terminar se compara con lo que debería haber (calculado ANTES de guardar el conteo). Igual: «¡Cuadra!» en verde. Distinto: «Faltan Bs 5» o «Sobran Bs 5», con «Contar otra vez», «Ver lo anotado hoy» y «Guardar así». La app nunca corrige nada sola ni anota la diferencia como gasto. Al guardar: resumen corto del día (vendiste, en billetes, en QR, te fiaron, te pagaron, gastaste).
4. **Caja de hoy:** simple: «Empezaste con…», «Vendiste en billetes…», «Te pagaron fiado…», «Gastaste…», raya, «Debería haber…». Aparte y más chico: «Por QR: Bs … (no está en el cajón)». Un botón grande con el paso que toca (Abrir / Cerrar) y, más chico, «Contar ahora» (`momento: otro`). Que las cuentas sumen: si hubo un conteo en el medio, que se entienda (`Contaste Bs X a las 15:00`). Si se olvidó de abrir, decirlo sin retar y sin inventar un número: «No contaste a la mañana».
5. **Para Inicio:** una pieza `lib/ui/piezas/paso_caja.dart`, `TarjetaPasoCaja({VoidCallback? alVolver})`: muestra lo que toca («Abrir la caja» a la mañana; «Cerrar la caja» desde las 18:00 si está abierta; nada si ya está cerrada). No frena ventas. Otro la pone en `inicio.dart`: vos no lo toques.
6. `showSnackBar` → `avisar(...)` en tus archivos, también en `gasto.dart`.
7. Un toque doble no guarda dos veces.

**Palabras** (de `tareas/resultados/26-director-creativo.md`, aprobadas; la app trata de «vos»):
el 20 de la lista 3. «Ver lo que anoté».

**Tus archivos:** `caja_hoy.dart`, `gasto.dart`, `contar_caja.dart`, `piezas/paso_caja.dart`, `test/ui/caja_test.dart`, `test/ui/beta24_caja_ui_test.dart` (nueva). **No toques** nada más (ni `lib/datos/`, ni `test/dinero/`).

## Consola
Solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida (para leer y buscar, tus herramientas; nada de git).
En pruebas: archivos y base de verdad van dentro de `tester.runAsync`; el precio existe antes de la venta; el aviso vive en el overlay: dejalo cerrar (`tester.pump(const Duration(seconds: 11))`) o usá `quitarAviso` antes de terminar.
Letra al 200 % en 360×800: nada se corta ni desborda.
Terminá con `flutter analyze` limpio y tus pruebas en verde. Nunca quites una comprobación de plata para que pase. Respuesta final: máximo 15 líneas (qué hiciste, pruebas que cambiaste y por qué, qué quedó).
