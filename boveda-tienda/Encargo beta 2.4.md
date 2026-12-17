# Encargo beta 2.4 (17-dic-2026)

El dueño probó la beta 2.3 en su celular. Esto es lo que pidió y lo que hay que construir. **Meta: que esta versión se la pueda mandar a la abuela.** Plazo: lo que queda de la ventana de 5 horas que termina hoy a las 13:20 y, si no alcanza, una ventana más.

Leer antes: `AGENTS.md`, `STATE.md` y esta nota. Nada más para empezar.
Pruebas del dueño (Excel, base y 5 capturas): `Documents\Tiendiita\pruebas-beta-2.3\`. Son privadas: **no copiarlas a este repo**.

## Cómo trabajar
- **Dirección es Opus:** reparte, revisa, une y habla con el dueño. No escribe pantallas enteras.
- **Más Grok que Claude, cerca de 70/30.** Lo pidió el dueño porque el límite de 5 horas de Claude se acaba rápido. Grok hace pantallas, búsquedas, revisión e ideas. Sonnet hace el esquema, la plata y sus pruebas (regla de `AGENTS.md`), máximo 2 a la vez.
- **Grok: hasta 2 a la vez**, cada uno en su carpeta y su rama `grok/<tarea>`. Modelo `grok-4.7` para lo difícil y Composer 2.5 para lo mecánico. Nunca modelos de terceros. Si el uso semanal de Grok pasa del 70 %, parar y avisar. Anotar cada uso en `claude-grok-lab\mensajes\grok-noche.md`. Antes de manejar la app Grok Bot, mirar `claude-grok-lab\mensajes\turno-grok.md`.
- **Ni bien haya APK, mandárselo por el chat (SendUserFile), sin que lo pida.** Nunca en GitHub.
- Hablarle corto y simple. No gastar plata extra.

### Lo que aprendimos en la 2.3
- Grok no podía correr nada (`--deny Shell`) y dejó pruebas rotas que Dirección pagó en tokens. **Primer paso: en una carpeta de Grok, probar si se le puede permitir solo `flutter analyze` y `flutter test`** (`--allow`, sin `git push` ni otros comandos). La sintaxis exacta está NO VERIFICADA. Si se puede, cada pedido termina con las pruebas en verde.
- Pedidos chicos, una pantalla cada uno. El grande tardó más de una hora.
- En las pruebas de pantalla: archivos y base de verdad van dentro de `tester.runAsync` (si no, se cuelga todo); usar `AlmacenVentaMemoria`; el precio tiene que existir antes de la venta.
- Si se corta una corrida de pruebas, queda vivo `flutter_tester.exe` y bloquea la siguiente: cerrar solo ese.
- La corrida entera tarda 5 minutos: en segundo plano, y una sola vez por unión.
- El APK se arma solo en `Documents\Tienda` (las fotos del catálogo no están en git).

## Lo que funcionó (no romper)
La venta sobrevive a cerrar la app. La cuenta como factura gusta. Las fotos (cámara y galería) andan bien. La copia y el Excel salen del teléfono. Los números de «Cómo va» coinciden con la base (Bs 170 + Bs 30 = Bs 200).

## Lo que hay que hacer

### 1. Cobrar pasa siempre por la factura
**Hoy:** `_cobrar()` en `lib/ui/vender.dart` salta directo a «¿Con cuánto te paga?».
**Tiene que:** «Cobrar» abre siempre la factura con foto, nombre, cantidad, precio y total, para que la abuela revise por segunda vez. Ahí corrige, y con «Está bien, cobrar» pasa a cobrar. No se puede saltar. Propuesta de Dirección: lo mismo al fiar desde Vender.

### 2. Avisos arriba, verdes y claros
**Hoy:** salen abajo (`SnackBar` en 15 pantallas) y estorban.
**Tiene que:** un solo aviso para toda la app, arriba, lindo, con ícono y detalle: «Ana te pagó Bs 20. Todavía debe Bs 35». Verde = salió bien, amarillo = atención, rojo = no se anotó. No tapa botones, se va solo y conserva «Me equivoqué» donde ya existe.
**Va primero**, porque las demás pantallas lo usan: `lib/ui/piezas/avisos.dart`.

### 3. Fiado como los contactos de WhatsApp
**Hoy:** «Anotar un fiado» obliga a decir cuánto debe para poder crear a la persona.
**Tiene que:**
- Lista de personas con inicial o foto, nombre y lo que debe. Buscador arriba.
- **«Agregar persona»:** solo el nombre y listo, aunque no deba nada.
- Al tocar a la persona: cuánto debe, su historia y dos botones grandes, **«Anotar lo que se llevó»** y **«Me pagó»**.
- **«Pasar del cuaderno»:** para cargar lo viejo. Muchos renglones seguidos para la misma persona, con productos o solo monto, sin cerrar cada vez. No es una venta de hoy: no suma a lo vendido hoy, no toca la caja y no baja el stock.
- **«Me pagó»** con «Todo» y «Una parte» bien a la vista: «Pagó Bs 20, queda debiendo Bs 15».
- Buscar buenas palabras. Crear a la persona ya se puede con `libro.crearCuenta`, sin cambiar el esquema.

### 4. Caja: abrir a la mañana, cerrar a la noche
**Hoy:** un solo botón «Contar la plata» que sirve para todo. No se sabe si es el conteo de la mañana o de la noche. Al contar, «Empecé con» toma ese número y «Debería haber» da lo mismo, y eso no se entiende.
**Tiene que:**
- **Abrir la caja** (a la mañana, antes del primer cliente): cuenta el cambio por billete y por moneda, con − y + en cada uno. La app suma sola.
- **Durante el día:** se ve simple: «Empezaste con… · Vendiste en billetes… · Te pagaron fiado… · Gastaste… · Debería haber…».
- **Cerrar la caja** (a la noche): la app dice cuánto debería haber, la abuela cuenta lo suyo y se comparan. Igual: «¡Cuadra!» en verde. Distinto: «Faltan Bs 5» o «Sobran Bs 5», con «Contar otra vez» y lo anotado hoy para revisar. La app nunca corrige sola.
- Inicio muestra el paso que toca (abrir o cerrar), sin frenar ventas si ella se olvida.
- El QR nunca suma a los billetes.
- **Billetes:** Bs 200, 100, 50, 20 y 10. **Monedas:** Bs 5, 2 y 1, y 50, 20 y 10 centavos. Fuente: Banco Central de Bolivia (bcb.gob.bo), visto en el resumen de una búsqueda, sin abrir el documento. **Confirmarlo en la página antes de programarlo.**
- **Esquema v7 (Sonnet):** cada conteo dice si es de abrir, de cerrar u otro, y una tabla nueva solo-agregar guarda cuántos hubo de cada billete y moneda. Los conteos viejos quedan sin momento, no se adivina. Probar la migración con una copia de la base real del dueño.

### 5. Repasar cantidades (antes «Contar 5 productos»)
**Hoy:** el título no gusta, y «Ahora no» lo esconde hasta el lunes (`ahoraNoContarCinco` en `lib/datos/estadisticas.dart`), así que nunca se hace.
**Tiene que:**
- Llamarse **«Repasar cantidades»** y poder abrirse siempre.
- La app aconseja como un ayudante, **de a un producto**: «Te conviene contar la Coca-Cola: vendiste 4 esta semana». Opciones: «Contar» y «Después».
- «Después» vuelve al día siguiente con ese u otro producto. La app insiste siempre, sin frenar una venta.
- Con cada conteo y cada venta se sabe mejor cuánto queda. Sin contar sigue siendo «desconocido», nunca 0.
- Es un aviso dentro de la app. Las notificaciones del teléfono, solo si sobra tiempo.

### 6. Cómo va y Qué comprar
**Hoy:** «Lo que más se vende» está cortado en 5 (`filas.take(5)` en `lib/datos/estadisticas.dart`). El dueño vendió 16 productos distintos y vio 5: pensó que faltaban.
**Tiene que:**
- **«Ver todo lo que vendiste»:** todos los productos con foto, cantidad y plata, por día, semana y mes.
- **Qué comprar** con foto del producto en vez del «?», y que no empiece pidiendo contar. Decir algo útil sin conteo: «Vendiste 4 esta semana».

### 7. Productos con su foto
**Hoy:** `lib/ui/productos.dart` solo dibuja la estrella, nunca la foto, aunque la app tenga 237.
**Tiene que:** mostrar la foto que ya existe con `FotoProducto`, y la estrella a la derecha. Las que faltan las saca la abuela con «Repasar fotos»: **no buscar más fotos**.

### 8. Excel del mes más detallado
**Tiene que sumar:**
- **Productos:** estante, precio, cuánto en billetes, en QR y fiado, primera y última venta.
- **Qué se vendió cada día:** un renglón por día y producto.
- **Caja:** apertura, cierre, lo que debería haber, la diferencia, y cuántos billetes y monedas de cada uno. Solo lo que ella contó: la app no sabe con qué billetes pagó cada cliente y no lo inventa.

## Lo que Dirección vio en las capturas y en la base
- **Productos** y **Restaurar una copia** tienen otro estilo (fondo crema, botón verde). Llevarlas al azul y blanco de las demás.
- 9 productos muestran «(por confirmar)» o «(¿refresco?)» en el nombre. No mostrárselo a la abuela: limpiar lo que se ve y darle la lista al dueño. No fusionar ni adivinar.
- 21 productos no tienen precio: que «Repasar precios» los ponga primero.
- «Ahora no» es a la vez un botón y un estado de producto. Cambiar el estado a «Por ahora no lo vendo».
- Recuperar una copia desde WhatsApp: el dueño no dijo si lo completó. Preguntarle al entregar.

## Director creativo (Grok)
Un pedido aparte a Grok, en paralelo: que recorra la app como si fuera la abuela y proponga como máximo 10 mejoras, con qué problema resuelve cada una, cuánto cuesta y si entra ahora. Resultado en `tareas/resultados/`. Dirección elige las chicas y seguras para la 2.4 y le cuenta al dueño las demás. Ideas para empezar:
- Resumen al cerrar el día: vendiste, te deben, qué se está acabando.
- Guía del primer día: abrir caja, vender, fiar y cerrar, con ejemplos que no tocan las cuentas.
- «Guardé plata»: sacar billetes del cajón para la casa o el banco sin que la caja quede mal.
- Aviso de fiados viejos, con un mensaje amable listo para WhatsApp.
- Buscar un producto hablando.
- Vencimientos.

## Reparto y orden
Dos trabajos nunca tocan el mismo archivo. Se une y se prueba al final de cada tanda.

| Tanda | Quién | Qué | Archivos |
|---|---|---|---|
| 0 | Grok | Avisos arriba (punto 2), solo la pieza y su prueba | `lib/ui/piezas/avisos.dart` |
| 0 | Sonnet | Esquema v7, funciones de caja (4), «Después» (5) y lista completa (6) | `lib/datos/`, `test/dinero/`, `test/drift/` |
| 1 | Grok | Factura obligatoria (1) | `vender.dart`, `cuenta_venta.dart`, `cobrar.dart` |
| 1 | Grok | Productos con foto (7) y estilo parejo | `productos.dart`, `producto.dart`, `restaurar.dart`, `copia.dart` |
| 1 | Sonnet | Excel (8) | `excel_mes.dart`, `xlsx.dart` |
| 2 | Grok | Fiado como contactos (3) | `fiado.dart`, `anotar_fiado.dart`, `me_pago.dart`, `fiado_piezas.dart` |
| 2 | Grok | Caja (4) | `caja_hoy.dart`, `gasto.dart` |
| 3 | Grok | Repasar cantidades y Cómo va (5 y 6) | `contar.dart`, `comprar.dart`, `numeros.dart`, `inicio.dart` |
| 3 | Grok | Director creativo | solo su informe |
| 4 | Grok | Revisión de todo, buscando errores de plata | solo su informe |
| 4 | Dirección | Arreglar, probar, armar el APK y mandarlo | versión 0.2.4+6 |

Cada pantalla cambia sus propios avisos viejos por la pieza nueva. Los que queden sueltos (`historial.dart`, `monto.dart`, `cambiar_foto.dart`), en la tanda 3.

**Si el tiempo no alcanza**, este orden: 1, 4, 3, 2, 5, 7, 6, 8. Un APK a medias y probado vale más que todo sin probar.

## Está listo cuando
- [ ] Los 8 puntos se pueden hacer en la app.
- [ ] `flutter analyze` limpio y todas las pruebas en verde (hoy son 404), sin editar las de `test/dinero/`.
- [ ] La base real del dueño pasa a la versión nueva sin perder nada, y una copia de la 2.3 se puede restaurar.
- [ ] La revisión de Grok no deja errores de plata abiertos.
- [ ] APK mandado por el chat, con una lista corta de qué probar y qué se mejoró sin que lo pidiera.
- [ ] Dicho con claridad si ya se le puede mandar a la abuela.

## Antes de mandársela a la abuela: la firma
Falta la firma definitiva (D-19). Con la de prueba, cambiarla después obliga a desinstalar y recuperar una copia.
- Preparar el comando y que **lo corra el dueño**: la contraseña la escribe y la guarda él. La clave va en `Documents\Tienda-firma\`, con una copia en un USB, nunca en un repo.
- Pedírselo temprano, para que no frene el final.
- Su celular tiene la firma de prueba: él guarda una copia, desinstala, instala la nueva y restaura. La abuela instala la nueva directamente.

## No va en esta versión
Facturas con QR y NIT, cuánto comprar exactamente ([[Plan pedidos]]), actualización automática, buscar más fotos.
