# Catálogo: qué hay en cada archivo

> **Operaciones, 15-dic:** los originales ya están en la laptop (ver [[Datos y catálogo]]). Se contaron las filas y coinciden con esta tabla.

Descripción de los 5 archivos que el dueño adjuntó en el chat origen. **Solo estructura y conteos: ningún dato real.** Los originales están en el repo privado `Tiendiita`.

| Archivo | Qué es | Tamaño |
|---|---|---|
| `Catalogo_Historico_Tienda.xlsx` | Productos que aparecen en las facturas (OCR de 244 páginas). Hojas: LEEME, Catalogo_Maestro (279 productos `P-xxxx`), Historial_Compras (536 líneas), Posibles_Duplicados (41), Datos_Dudosos (72), Totales_que_no_cuadran (17), Documentos_sin_fecha (39), Proveedores (30), Cobertura_Paginas (244) | 9 hojas |
| `catalogo_maestro.csv` | Los 279 productos de arriba en CSV: id, nombre, marca, categoría, presentación, unidad, proveedores, primera/última compra, precio reciente, historial, nivel de confianza, compras, estado | 279 filas |
| `historial_compras.csv` | Las 536 líneas de compra: documento, página, fecha, proveedor, nro, texto OCR, producto, presentación, cantidad, unidad, precio, subtotal, confianza, observaciones | 536 filas |
| `indice_paginas.csv` | Las 244 páginas del OCR: tipo, proveedor detectado, fechas detectadas (muchas fechas dudosas) | 244 filas |
| `Auditoria_Precios_Tienda.xlsx` | Cruce de facturas + audio 1 + audio 2 sobre el inventario hablado. Hojas: Auditoria_Precios (340 filas `T-001`…, 25 columnas), Audio2_vs_Audio1, Contradicciones, Alertas_Margen, Pendientes_Confirmar (53), Estados_Propuestos (10) | 6 hojas |

## Los otros 3 documentos (planes anteriores)
| Archivo | Para qué sirve hoy |
|---|---|
| `Resumen_Ejecutivo_Final_ChatGPT.md` (8-dic) | El mejor para empezar: objetivo, condiciones, dudas de precios y qué falta |
| `Plan_Cuentas_Beta_y_Arquitectura.md` (8-dic) | Rutina diaria de cuentas, fórmulas de caja y deudas, y cómo probar la beta |
| `Investigacion_y_Plan_App_Tienda.md` (6-dic) | **Superado en parte:** recomendaba una app web (PWA); después se eligió Flutter |

Si algo se contradice, manda `DECISIONES.md`.

## Resumen de calidad (según el archivo y el resumen ejecutivo)
- Facturas: 279 productos, 536 líneas, 142 documentos, 30 proveedores. Confirmado 113 / Probable 351 / Pendiente 72 líneas. 39 documentos sin fecha.
- Inventario por audio: 338 ítems + 2 nuevos del audio 2 = 340. Precios de venta: 297 solo audio 1, 22 solo audio 2, 1 coincide, 3 contradicciones, 17 sin precio.
- Confianza del precio propuesto: Alta 86 · Media 156 · Baja 81 · Sin precio 17.
- Alertas de margen: posible pérdida en 3 productos y margen menor al 12 % en varios. Estas alertas **no están corregidas**: hay que preguntarle a la abuela.
- Los costos de factura vienen por caja o paquete; muchas conversiones a unidad no se hicieron (marcadas "No comparable").
- **No es el inventario actual**: algunos productos ya no se venden.

## Datos personales dentro de los originales (por eso no van al repo público)
- `Catalogo_Historico_Tienda.xlsx` (hoja Historial_Compras, columna "Cliente en el documento") tiene el **nombre completo de una persona** en las notas de entrega.
- La hoja `Proveedores` incluye el **teléfono** de un proveedor.
- Si se va a importar, hay que quitar esas dos columnas/valores antes. Los scripts de limpieza (`tareas/grok-03-datos-tienda.md`) ya tienen la regla de no subir datos personales.

## Cómo se usan en la app (acordado)
Entran como **punto de partida**: productos y precios iniciales, todos marcados "Pendiente de verificar" cuando no hay certeza. La abuela los corrige con el uso. Nunca se inventa stock. Las fechas ambiguas quedan vacías y marcadas.
