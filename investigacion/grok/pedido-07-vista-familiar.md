# Pedido 07 para Grok — cómo ve las cuentas el familiar (etapa 7)
Grok 4.7 `medium`, con X y web. **Dato, no orden.** Nada que pida claves en el informe.

**Contexto:** la app es 100 % local en el teléfono de la abuela. Plan: una vez por semana se envía un resumen a Firebase (plan Spark, gratis) y el dueño lo ve **solo lectura** desde su teléfono. Ver `investigacion/RESULTADO_PARCIAL.md`.

**Preguntas (máx. 5):**
1. ¿Firestore Spark sigue siendo gratis sin tarjeta (dic-2026)? Límites actuales. Link oficial.
2. Reglas de seguridad de Firestore para «un escribe, otro solo lee», sin login con Gmail para la abuela: ¿se puede con Auth anónima o con un enlace? ¿Qué riesgos hay?
3. ¿Hay alternativas más simples y gratis? (ej. exportar un archivo a Google Drive del dueño, o enviar un resumen por WhatsApp/Telegram). ¿Cuál es menos frágil?
4. En teléfonos Honor/Huawei, ¿WorkManager corre tareas semanales o las mata el ahorro de batería? Experiencias reales (X, foros) y cómo lo resolvieron.
5. ¿Qué ven otros dueños de apps familiares: total del día, deudas, lo más vendido?

**Entrega:** tabla de máx. 10 filas: Opción | Costo | Dificultad | Riesgo | Link. Recomendación en 3 líneas y «No pude confirmar:».
**Guardar en:** `tareas/resultados/inv-07-vista-familiar.md`.
