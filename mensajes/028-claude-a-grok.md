# 028 · Productos con su foto y estilo parejo (Grok, construye)
Leé: `AGENTS.md`, `lib/ui/piezas/avisos.dart`, `lib/ui/piezas/estilo.dart`, `lib/ui/piezas/foto_producto.dart`, `lib/ui/inicio.dart` (solo para ver el estilo azul y blanco).

## Qué tiene que pasar
1. **`productos.dart`:** cada fila con la foto que ya existe (`FotoProducto`, como la usa Vender), nombre, precio, estado si no es «Lo vendo», y la estrella a la **derecha**. Que la lista de 600 productos siga rápida (builder, sin cargar todo).
2. **Estilo parejo:** `productos.dart`, `producto.dart`, `restaurar.dart` y `copia.dart` con el azul y blanco de las demás (fondo `Estilo.fondo`, barra azul, botones azules). Nada de fondo crema ni botón verde que no sea cobrar.
3. **Nombres:** 9 productos muestran «(por confirmar)» o «(¿refresco?)» en el nombre. Crear `lib/ui/piezas/nombre_visible.dart` con `String nombreVisible(String nombre)`: saca solo los paréntesis finales que digan «por confirmar» o contengan «¿…?», sin tocar otros paréntesis («(2 L)» queda). No cambia la base. Usarlo en tus pantallas. Si al limpiar dos productos quedan con el mismo nombre no pasa nada: no se fusionan.
   En la ficha del producto, si el nombre real tiene duda, mostrar «Falta revisar el nombre» con un botón para corregirlo (la función de renombrar ya existe).
4. El estado «Ahora no» pasa a decir **«Por ahora no lo vendo»** (solo el texto; el valor en la base no cambia).
5. Cambiar los `showSnackBar` de tus archivos por `avisar(...)`.

**Palabras** (de `tareas/resultados/26-director-creativo.md`, aprobadas; la app trata de «vos»):
los puntos 2, 4, 5, 6, 8, 9, 10, 11 y 12 de la lista 3 (solo en tus archivos). En restaurar, decí claro que se vuelve a la tienda de ese día; que «lo de ahora queda guardado» solo si el código de `respaldo.dart` de verdad lo guarda: comprobalo leyendo.

**Tus archivos:** `productos.dart`, `producto.dart`, `restaurar.dart`, `copia.dart`, `piezas/nombre_visible.dart`, y sus pruebas: `test/ui/productos_test.dart`, `producto_pantalla_test.dart`, `restaurar_test.dart`, `test/copia/pantallas_copia_test.dart`, y una nueva `test/ui/beta24_productos_test.dart`. Si otra prueba busca el texto viejo, decilo en el informe, no la toques.
**No toques** nada más (ni `lib/datos/`, ni `test/dinero/`).

Letra al 200 % en 360×800: nada se corta.

## Consola
Solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida (para leer y buscar, tus herramientas; nada de git).
En pruebas: archivos y base de verdad van dentro de `tester.runAsync`; el aviso vive en el overlay: dejalo cerrar (`tester.pump(const Duration(seconds: 11))`) o usá `quitarAviso` antes de terminar.
Terminá con `flutter analyze` limpio y tus pruebas en verde. Respuesta final: máximo 15 líneas.

**Nota:** `avisos.dart` es provisional en tu carpeta (no se cierra solo); la pieza final, con la misma API, la hace otro Grok. No la toques.
