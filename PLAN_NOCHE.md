# Plan de la noche: 15 → 16-dic-2026

(El plan de la noche anterior está en el historial de git.)

Quién: una sesión de Claude Code en la laptop, con **Sonnet**. Sin subagentes, sin Grok, sin navegador.
Rama: `claude/noche-16dic`, creada desde `claude/laughing-heisenberg-iuzjrk`, en un worktree aparte (`Documents/Tienda-noche`). **No se une a la rama principal**: la revisa Dirección a la mañana.

## Bloques, en orden. Cada uno termina con pruebas, commit y push
1. **Fotos dentro de la copia de seguridad** (F13). Hoy la copia lleva la base pero no las fotos que saca la abuela. La copia pasa a ser un solo archivo con base + fotos propias (las del catálogo ya vienen en la app). Las copias viejas, solo con la base, se tienen que poder seguir restaurando.
2. **Restaurar desde un archivo de afuera** (F13): elegir la copia desde WhatsApp, Drive o Descargas. Antes de reemplazar: comprobar que es una copia válida, avisar cuántos movimientos trae y guardar una copia de lo actual.
3. **Cierre del día** (F11): pantalla corta desde «Caja». Muestra cuánto debería haber en billetes, ella cuenta, se guarda con `conteos_caja`, y dice si sobra o falta. El QR va aparte (D-42/D-44). Primero ver qué hace ya «Contar la plata» (F28) y no duplicarlo. Si alcanza con lo que hay, sin cambio de esquema.

Si un bloque se traba más de 3 intentos: anotarlo y pasar al siguiente. No inventar bloques nuevos.

## Reglas
- Las de `AGENTS.md`. No editar pruebas existentes de `test/dinero/`; no tocar la firma ni claves; no borrar nada; no instalar nada.
- Antes de cada commit: `flutter analyze` limpio y `flutter test` completo.
- Anotar el avance en `boveda-tienda/Buzon/Noche 16-dic.md` de la rama de la noche, con una línea por bloque: hecho / a medias / trabado, y el resultado literal de las pruebas. Nada de «listo» sin eso.
- Al terminar los tres bloques, parar. No armar APK.

## Cómo retoma después del límite de 5 horas
Tareas programadas de la app de Claude en la laptop, no Duet. Cada una lee el archivo de avance y sigue por el primer bloque sin terminar; si ya está todo, termina enseguida.
Necesitan: laptop enchufada, tapa abierta, con internet y con la app de Claude abierta.

### Por qué falló la noche del 14-dic
- El límite saltó a las 00:49 y se reinició a las 3:30. El registro del chat no tiene ningún mensaje entre las 1:09 y las 13:03.
- Duet gasta del mismo plan que Claude Code. Según su ayuda oficial, al llegar al límite se pausan sus revisiones, y el resto de su trabajo solo sigue si hay créditos de pago activados (están apagados, y así se quedan). Fuente: https://support.claude.com/en/articles/17631495-get-started-with-claude-duet
- Por qué tampoco escribió después de las 3:30: NO VERIFICADO (no se ve el chat de Duet desde acá).
