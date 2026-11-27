# Bitácora de IA — prueba LexCore

Registro vivo, append-only. Se consolida en `SOLUCION.md` y se resume en el PR. Formato y
reglas: `flujos/bitacora.md`. Solo intercambios reales.

### #1 · 2026-11-27 · Marco base: construir un agente experto con mi Constructor
- **Herramienta:** Constructor, mi taller personal de ingeniería de agentes (corre sobre Claude
  Code con Claude Opus 5.5). Tiene un ciclo fijo: especificación → construcción → entrenamiento
  → evaluación → retro.
- **Pedido:** antes de tocar el código, armar un agente dedicado a esta prueba (`testLaboral`)
  que la resuelva, documente la solución, corra el proyecto en local y lleve esta bitácora.
- **Qué hizo:** leyó el enunciado y el código completo, escribió la especificación del agente
  (objetivo verificable, qué NO hace, métricas con umbral numérico, riesgos) y armó la
  estructura: instrucciones, procedimientos por tarea, casos de evaluación y scripts de setup y
  de git, con sus pruebas.
- **Decisiones mías sobre lo que propuso la IA:**
  - *Rechazada:* quiso traer el repo a su entorno en la nube antes de leerlo. Le pedí que
    primero leyera el proyecto: entender el problema va antes que armar herramientas.
  - *Rechazada:* propuso extender mi agente de búsqueda laboral (AsistenteLaboral) en lugar de
    crear uno nuevo. Elegí uno nuevo y acotado: la prueba es un problema técnico con entrega
    propia, y mezclarlo con el seguimiento de postulaciones ensucia los dos.
  - *Corregida:* lo clonó en la raíz de `Developer/`; lo moví a `Developer/Personal`, donde
    viven mis proyectos personales, y le indiqué usar mi cuenta personal de GitHub.
  - *Aceptada:* clonar con git en vez de bajar el zip, para tener historial, rama y PR.
  - *Aceptada:* regla de que el agente **no decide** los supuestos ambiguos de negocio: me los
    presenta con opciones y elijo yo, porque la prueba evalúa mi criterio y los voy a defender.
  - *Aceptada:* que esta bitácora se escriba durante el trabajo y no al final.
- **Por qué este enfoque:** con un plazo de 5 días y una entrega que se evalúa por criterio, me
  conviene que la IA trabaje con reglas explícitas (qué puede decidir sola, qué me pregunta,
  qué nunca hace) en vez de pedirle "resolvé la prueba". El costo fue unos minutos de
  especificación; a cambio, cada paso queda trazable.

### #2 · 2026-11-27 · Primer análisis del código (pendiente de verificar ejecutando)
- **Herramienta:** testLaboral (Claude Code).
- **Pedido:** leer el repo e identificar causas y trampas antes de proponer cambios.
- **Sugerencia:** T1: `DB::table()` se saltea SoftDeletes y suma el pago cancelado; el job de
  estado de cuenta usa el mismo método y necesita el bruto (CONT-201); el test existente
  codifica el bug. T2: el seeder descarta `created_at`, el cast `date` deja las fechas a las
  00:00 y la regla tiene al menos ocho puntos ambiguos.
- **Decisión:** pendiente. Lo tomo como hipótesis hasta reproducirlo en local.
- **Por qué:** una lectura de código no es evidencia de comportamiento; primero lo corro.

### #3 · 2026-11-27 · Setup local: el lock exige PHP 8.4.1
- **Herramienta:** testLaboral (Claude Code).
- **Pedido:** levantar el proyecto siguiendo el README.
- **Hallazgo:** `composer install` falla con PHP 8.3.13: `composer.lock` fija Symfony 8.1, que
  requiere PHP >= 8.4.1, aunque `composer.json` declara `^8.3`.
- **Sugerencias descartadas por el propio agente:** `composer update` (el README pide `install`
  para una instalación reproducible) e `--ignore-platform-reqs` (instalaría paquetes que no
  corren en esa versión de PHP).
- **Decisión:** pendiente de Jose: PHP 8.4 de Homebrew solo para el proyecto, o Docker.
- **Por qué:** se arregla el entorno, no el lock; la inconsistencia se documenta en el PR.

### #4 · 2026-11-27 · Publicar el agente para que se pueda revisar
- **Herramienta:** Constructor / Claude Code.
- **Pedido:** subir el agente a un repo propio (`eJme1992/prueba-lexcore-edwin-mogollon-agent`),
  separado del de la prueba, para que se pueda ver cómo trabajé con IA.
- **Sugerencia:** la IA propuso hacerlo privado e invitar solo a los evaluadores, porque
  `conocimiento/prueba.md` resume el enunciado de una prueba privada.
- **Decisión:** rechazada. Lo dejé público en el repo que ya había creado: la idea es que se
  pueda mirar sin pedir acceso.
- **Aceptada:** antes del push la IA revisó qué quedaba expuesto y quitó de los archivos y de la
  historia (todavía sin publicar) las menciones a mi empleador actual.
- **Error de la IA, detectado por las pruebas:** al hacer esa limpieza perdió el bit de
  ejecución de `herramientas/git-personal.sh` y el commit salió igual, porque encadenó las
  pruebas con un `tail` que siempre devuelve 0. Lo corrigió en el commit siguiente y ahora las
  corre con `pipefail`. Lección: una prueba que no puede frenar el commit no protege nada.
