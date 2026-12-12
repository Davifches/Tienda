# Mensaje para grok.com (un chat NUEVO por tema; pegar el bloque entero)

Usa tus herramientas de X (y web solo para confirmar). Periodo: últimos 120 días. Idioma de las fuentes: CUALQUIERA (inglés, chino, japonés...); solo importa la calidad. Responde en español.
Objetivo: encontrar el MAYOR número posible de candidatos (repos, skills, plugins, MCPs, prompts, configuraciones, flujos) para mejorar a Claude Code y a Grok Build, y como equipo, gastando pocos tokens.
TEMA: [PEGAR UN TEMA DE LA LISTA]

Entrega una TABLA con 25-30 candidatos (más es mejor; no te limites a los famosos; incluye también los poco conocidos con buenas señales). Columnas:
| # | Nombre | URL del repo/docs | Estrellas y último commit (fecha) | Qué hace (1 línea) | Para quién (Claude/Grok/ambos) | Posts de X que lo respaldan (2+ links con fecha y autor) | Quejas/riesgos (links) | Costo en tokens/dinero | Impacto 1-5 |
Después de la tabla: TOP 10 ordenado por impacto/costo, y 5 trucos de prompts/config copiados literal con link.
Reglas duras:
- Cada fila con URL real. Si no tienes el link, escribe "sin link" y baja el impacto. NUNCA inventes estrellas, links ni citas.
- Prioriza autores que construyen y muestran resultados (capturas, repos, métricas), no hype.
- Marca riesgo de seguridad si el repo ejecuta código, pide claves o tiene pocos contribuyentes.
- Cierra con "Qué NO pude confirmar".

## Temas, EN ESTE ORDEN (impacto en velocidad y costo)
1. Gastar menos tokens/dinero: combinar un modelo fuerte que planifica con uno barato que ejecuta; subagentes; compactar contexto; cachés. Claude Code y Grok Build.
2. Memoria y continuidad entre sesiones: archivos handoff, plugins de memoria, qué guardar y dónde (Claude Code y Grok Build).
3. Skills, plugins y MCPs más usados y mejor valorados para programar (Claude Code y Grok Build), con seguridad (repos revisados vs dudosos).
4. Dos IAs de cuentas distintas trabajando en el mismo repo: coordinación, revisión cruzada, evitar conflictos.
5. Hooks y guardrails (bloquear rutas, correr tests solos, no tocar archivos protegidos).
6. Límites de uso y reanudación automática; trabajar casi continuo con planes de $20-30.
7. (Más adelante) Flutter + Drift + Android offline-first: skills/MCPs/prompts útiles.

## Después
Copiar la tabla completa y pegarla en el chat de Grok en Cursor: "Ficha de X, tema N:" + la tabla. Grok la guarda en `investigacion/x/` y hace push (no hace falta darle permiso de escritura a grok.com).
