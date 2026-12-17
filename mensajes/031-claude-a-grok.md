# 031 · Repasar cantidades, Cómo va, Qué comprar e Inicio (Grok, construye)
Leé: `AGENTS.md`, los puntos 5 y 6 de `boveda-tienda/Encargo beta 2.4.md`, `lib/ui/piezas/` (avisos, estilo, foto_producto, nombre_visible), `lib/ui/contar.dart`, `comprar.dart`, `numeros.dart`, `inicio.dart`, `repaso.dart`, y en `lib/datos/estadisticas.dart`: `consejoDeConteo`, `consejosDeConteo`, `despuesContar`, `vendidoEn`, `vendidoEntre`, `queComprar`; en `libro.dart`: `productosSinPrecio`.

## Qué tiene que pasar
1. **«Repasar cantidades»** (antes «Contar 5 productos»): se abre siempre desde Inicio. De a UN producto, con foto: «Te conviene contar la Coca-Cola: vendiste 4 esta semana». Botones «Contar» y «Después». «Después» llama a `despuesContar` y pasa al siguiente. Al terminar los aconsejados: «Por hoy está bien» y un buscador para contar cualquiera.
2. **Inicio:** una sola tarjeta de consejo (con «Después»). La tarjeta de la caja (`TarjetaPasoCaja`) la pone Claude después, porque otro Grok la está haciendo: no la busques ni la pongas. Nunca tapan ni frenan «Vender». Sacá el uso de `contarCinco` y `ahoraNoContarCinco` de las pantallas.
3. **Cómo va:** botón grande **«Ver todo lo que vendiste»** → pantalla nueva `lib/ui/todo_vendido.dart`: Hoy / Esta semana / Este mes; todos los productos con foto, cantidad y plata, y el total arriba (igual al de «Cómo va»).
4. **Qué comprar:** foto del producto en vez del «?». No empieza pidiendo contar: dice algo útil («Vendiste 4 esta semana») y contar es opcional.
5. **Repasar precios** pone primero los productos sin precio.
6. `nombreVisible(...)` donde se muestre un nombre de producto en tus archivos.
7. `showSnackBar` → `avisar(...)` en tus archivos y en los sueltos `historial.dart`, `monto.dart`, `cambiar_foto.dart`, `mercaderia.dart`, `repaso_fotos.dart`. Al final no queda ningún `showSnackBar` en `lib/`, salvo en la pieza.

**Palabras** (de `tareas/resultados/26-director-creativo.md`, aprobadas; la app trata de «vos»):
los puntos 1, 3, 13, 14, 15 y 16 de la lista 3 (solo en tus archivos; el 3 no, `copia.dart` es de otro). En Inicio, además: debajo de la fecha, «Hoy vendiste Bs 80» (solo lee; si no hubo, «Hoy todavía no vendiste»), y lo que no es de todos los días (Repasar precios y fotos, planilla, copias) junto abajo, bajo «Cuando tengas un rato», sin esconderlo. En mercadería: «No sé cuánto pagué», con «Del cajón no sale nada» debajo.

**Tus archivos:** los nombrados (menos `piezas/` y `lib/datos/`), `todo_vendido.dart`, y sus pruebas en `test/ui/` más `beta24_repasar_test.dart`. **No toques** `lib/datos/`, `test/dinero/`, ni las pantallas de vender, fiado o caja.

## Consola
Solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida (para leer y buscar, tus herramientas; nada de git).
En pruebas: archivos y base de verdad van dentro de `tester.runAsync`; el precio existe antes de la venta; el aviso vive en el overlay: dejalo cerrar (`tester.pump(const Duration(seconds: 11))`) o usá `quitarAviso` antes de terminar.
Letra al 200 % en 360×800: nada se corta ni desborda.
Terminá con `flutter analyze` limpio y tus pruebas en verde. Nunca quites una comprobación de plata para que pase. Respuesta final: máximo 15 líneas (qué hiciste, pruebas que cambiaste y por qué, qué quedó).

También arreglá las pruebas de `test/ui/` que fallen por los textos de tus archivos.
