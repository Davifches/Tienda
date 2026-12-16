# 023 · Revisar toda la app antes de la beta 2.3 (Grok)
**Modelo:** grok-4.7 `high`. **Carpeta:** `Documents/Tienda-grok-revision`. **Rama:** `grok/revision-beta23`.

**Objetivo único:** encontrar errores de verdad antes de que una abuela use la app con su plata real. Sé duro.
**Solo leés.** Único archivo que escribís: `tareas/resultados/rev-beta23.md`. No toques nada más, no uses git ni comandos.

Leé `AGENTS.md`, `boveda-tienda/Encargo beta 2.3.md` y después el código: `lib/` entero (sin `*.g.dart` ni `*.steps.dart`) y `lib/datos/tablas.drift`.
La copia con fotos, el Excel y «Repasar fotos» los están haciendo otros: no los marques como faltantes.

## Qué buscar, en este orden
1. **Plata y cuentas:** redondeo, doble cobro, saldos, pagos parciales (`cobro_fiados`, `registrarPago`, `fiadosPendientes`), anular en cualquier orden, caja contra historial contra «Cómo va»: ¿dan lo mismo para el mismo día?
2. **Se pierde algo:** volver atrás, cerrar la app, tocar dos veces, girar, quedarse sin espacio. Mirá en especial «Llegó mercadería», «Contar», «Gasté», agregar producto y repasar precios.
3. **Sin salida:** la primera vez, todo vacío; cómo se saca o corrige algo; mensajes de error con texto técnico.
4. **Estadísticas:** «Qué conviene comprar», «Cómo va», «Contar 5»: días sin abrir, productos nuevos, agotados, cambio de mes, ventas anuladas, fiados con fecha vieja o dudosa.
5. **Esquema y migración:** de v1 a v6 con datos; triggers que se puedan saltar.
6. **Que se entienda:** palabras confusas para alguien de 70 años, botones chicos, letra al 200 %, pasos de más.
7. **Mejoras:** hasta 10, baratas y con mucho efecto. Ordenadas.

## Cómo entregarlo
Una tabla: `#`, gravedad (grave / media / leve), `archivo:línea`, qué pasa, **pasos exactos para que pase**, arreglo propuesto. Primero lo grave.
Cada hallazgo se comprueba leyendo el código que lo causa; si no estás seguro, escribí «NO VERIFICADO». Nada de estilo ni de gustos. Al final: qué archivos leíste enteros y cuáles no, y tu veredicto: ¿se la darías hoy a la abuela?, ¿qué lo impide?
