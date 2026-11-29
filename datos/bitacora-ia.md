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

### #5 · 2026-11-27 · El agente primero: es mi entorno de desarrollo
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** un diagnóstico del estado del proyecto, mirado como experto.
- **Sugerencia:** la IA dijo que el riesgo principal era el tiempo invertido en el agente
  sin una línea de solución, y propuso destrabar PHP con Docker y pasar directo a las tareas.
- **Decisión:** rechazada. Dividí el trabajo en tres objetivos: (1) resolver las tareas 1, 2
  y 3; (2) SOLUCION.md y una buena bitácora; (3) el agente como entregable en sí, con una
  estructura prolija para que la empresa lo analice. Su rol, como en un proyecto real: dar
  soporte a este código, resolver bugs complejos y encarar desarrollos nuevos sobre la
  estructura existente con buenas prácticas de código y arquitectura. Primero se definen sus
  políticas, restricciones y skills, y no se pasa al paso siguiente hasta que yo lo pida.
- **Por qué:** no se puede programar sin el entorno bien configurado, y el agente es parte de
  mi entorno de desarrollo.

### #6 · 2026-11-27 · Políticas, skills y análisis del sistema
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** definir la estructura del agente como entregable: políticas, restricciones y skills.
- **Sugerencia:** pasar `flujos/` a skills, separar procedimientos (skills) de datos del
  proyecto (`conocimiento/`), 8 skills, políticas de código derivadas del código existente,
  endurecer permisos (`composer update` prohibido, `git checkout`/`stash` a preguntar), un hook
  que corra la suite antes de cada commit y que cambiar las reglas del agente requiera mi OK.
- **Decisión:** aceptadas la migración a skills y la aprobación obligatoria para cambiar las
  reglas del agente. **Modificada** la lista de skills: agregué `analisis`, y que
  `conocimiento/` empiece con un análisis de todo el sistema (código Laravel, infraestructura,
  front y demás componentes). Pedí una explicación más a fondo del hook y de `composer update`
  antes de decidir.
- **Corrección de premisa:** pedí analizar "la infra que propone el docker". El análisis
  mostró que el repo **no trae Docker** (ni Sail ni CI); Docker había sido una sugerencia de
  la IA para destrabar PHP 8.4. Quedó registrado así en `conocimiento/arquitectura.md`.
- **Hallazgos nuevos del análisis:** Vue no está instalado (`package.json` sin `vue`,
  `app.js` vacío); la `UserFactory` usa columnas que la migración no tiene; la cola es `sync`
  en local, así que la compatibilidad del job encolado no se ve sin una cola real.
- **Por qué:** primero el entorno, después el código; y el agente es parte del entorno.

### #7 · 2026-11-27 · PHP 8.4: se respeta el versionado del sistema
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** de dónde sale la exigencia de PHP 8.4.1: ¿de la prueba, de la versión de
  Laravel, de un Docker o de lo que tengo instalado?
- **Respuesta de la IA:** sale del `composer.lock` que commiteó el autor de la prueba: 16
  paquetes de Symfony 8.1 exigen PHP ≥ 8.4.1, aunque Laravel 13.24 acepta `^8.3` y
  `composer.json` también. Mi Mac tiene 8.3.13, por eso falla. El repo no trae Docker: era
  una propuesta de la IA para conseguir PHP 8.4. Antes, la IA había dejado como opción
  "corregir" `composer.json` a `^8.4.1` o fijar `config.platform`.
- **Decisión:** probablemente es una trampa. En un sistema legacy se mantiene la estructura:
  no sabemos qué recursos tiene el servidor ni si actualizar es factible sin romper nada. Si
  el lock fija una versión de PHP, se respeta, y el entorno se adapta al proyecto. Respetar el
  versionado es una política, igual que no hacer `composer update`. Quedó en
  `politicas/codigo.md` §Versionado y `composer update` pasó de "preguntar" a prohibido.
- **Por qué:** no romper lo que funciona en producción pesa más que la comodidad de mi entorno
  local; la inconsistencia se documenta en el PR, no se corrige a ciegas.

### #8 · 2026-11-27 · Herramientas y documentación antes del código: Confluence
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5), Confluence (API REST v2/v1),
  Desktop Commander, Graphviz.
- **Pedido:** sumar mi Confluence personal como herramienta del agente y publicar el análisis
  en dos partes (técnico del repo y de la tarea). Después: informes visuales (tablas, íconos,
  diagramas de flujo, links y glosario) que entienda un junior y le sirvan a un senior, y un
  resumen ejecutivo de problema y solución posible en cada tarea.
- **Qué hizo la IA:** guardó la credencial en un archivo local ignorado por git y bloqueado por
  el control de secretos; armó `herramientas/confluence.py` (publica y adjunta imágenes) y
  `render-confluence.py` (paneles, estados, desplegables, anclas); creó la skill `informe`
  con las reglas; dibujó 9 diagramas con fuente editable y republicó las 3 páginas.
- **Decisiones mías sobre lo que propuso la IA:**
  - *Rechazada:* usar el conector de Atlassian ya conectado. Apuntaba a otro sitio; le pedí
    trabajar con la API y los datos que le di.
  - *Rechazada:* publicar tomando el control del navegador (fue su forma de esquivar el proxy
    que bloquea `atlassian.net` en su entorno). Le pedí publicar sin el explorador; terminó
    corriendo el script en mi Mac con Desktop Commander.
  - *Corregida:* el primer formato era texto plano convertido; le pedí informes visuales y,
    luego, un resumen ejecutivo por tarea.
  - *Aceptada:* asumo el riesgo de que las credenciales se impriman en el chat cuando lo pido:
    en mi trabajo es necesario pasarlas en curl y mensajes, y se valora la velocidad. La
    seguridad del equipo es mi responsabilidad.
- **Errores detectados al verificar:** los emojis salían como cuadrados en Graphviz (se pasó a
  símbolos de la fuente y quedó como regla); dos paneles seguidos se fusionaban en el
  conversor (corregido con prueba); Confluence devolvía 500 al resubir una imagen sin cambios
  (ahora no se resuben adjuntos idénticos).
- **Por qué este enfoque:** antes de un escenario real, el agente tiene que manejar
  herramientas: leer logs y analizar en varias herramientas. Y la documentación del problema
  es importante: si se puede escribir el problema, se tiene más de la mitad del trabajo para
  resolverlo. Por eso que documente con claridad es una capacidad central, no un extra.

### #9 · 2026-11-27 · El proyecto corre en Docker con PHP 8.4
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5), Docker en mi Mac vía Desktop Commander.
- **Pedido:** correr el proyecto en Docker con una versión de PHP que permita trabajar sin
  caer en la trampa de la versión.
- **Sugerencia:** la IA ya había propuesto Docker en la #3; armó la receta (`php:8.4-cli` +
  composer 2) dentro de las herramientas del agente.
- **Decisión:** aceptada con una corrección: frené el build y pedí que la receta (`Dockerfile`,
  `docker-compose.yml`) esté **dentro del proyecto**. Queda como cambio de setup a documentar
  en el PR. El agente agregó un `.dockerignore` sin que lo pidiera; lo informó.
- **Resultado (ejecutado):** PHP 8.4.28, `composer install` sin tocar el lock, migraciones y
  seeder OK, suite en verde (5 tests) y el bug reproducido: `GET /api/dashboard/revenue` →
  `{"total_cents":150000}`. La hipótesis de la #2 para la Tarea 1 pasa a confirmada ejecutando.
- **Errores de la IA, detectados al ejecutar:** el atajo `lexcore.sh shell` ignoraba los
  argumentos y dejó una sesión abierta (se cerró y corrigió); y un `sed -i` le quitó el bit de
  ejecución al script, el mismo error de la #4. Esta vez quedó una prueba que verifica el bit de
  ejecución de todas las herramientas.
- **Por qué:** el lock manda; el entorno se adapta. Docker deja el entorno reproducible para
  cualquiera que revise la entrega.

### #10 · 2026-11-28 · Tarea 1 (SOP-114): Repository + Strategy en lugar de dos métodos
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5), suite en Docker.
- **Pedido:** resolver la Tarea 1.
- **Sugerencia previa de la IA:** separar neto y bruto en dos métodos del servicio
  (`conocimiento/tareas/tarea1.md`).
- **Decisión:** **rechazada**. Es eficaz, pero poco elegante, poco escalable y no alineada con la
  separación de responsabilidades. Definí la arquitectura: `sumPayments` es una operación de
  pagos, no del dashboard → `IPaymentRepository`/`PaymentRepository` con inyección de
  dependencias; Strategy para la variante (`ExcludeCancelledStrategy` para `DashboardService`,
  `IncludeCancelledStrategy` para un `MonthlyStatementService` nuevo, que reemplaza la
  dependencia del job en `DashboardService`); **sin estrategia por defecto**, porque es
  información contable; el modelo `Payment` tiene scopes y relaciones. Pedí revisar antes cómo
  se representan los cancelados y si el estado de cuenta respeta el período contable.
- **Instrucciones completas de Jose (corrección al plan inicial de la IA).** *Completado el
  28/11 a pedido de Jose: la versión anterior de esta entrada las resumía.*
  1. `sumPayments` no es responsabilidad del Dashboard aunque hoy se use ahí: es una operación
     de pagos → modelo `Payment` o, más limpio y desacoplado, un repositorio de pagos.
  2. `DashboardService` solo para operaciones del dashboard. Es incorrecto que
     `GenerateMonthlyStatementJob` dependa de él: el job tiene su propio `MonthlyStatementService`.
  3. Strategy para el comportamiento distinto: `ExcludeCancelledStrategy` (dashboard) e
     `IncludeCancelledStrategy` (estado de cuenta, CONT-201).
  4. Ambos servicios usan `IPaymentRepository` por inyección de dependencias e indican
     explícitamente la estrategia.
  5. `PaymentRepository` ejecuta la consulta, aplica la estrategia recibida y agrega; el modelo
     `Payment` tiene los scopes, relaciones y comportamientos propios.
  6. Objetivo: no duplicar consultas ni crear un método por cada variante nueva del cálculo;
     poder agregar comportamientos **sin modificar los consumidores existentes** ni afectar las
     reglas de negocio de otros servicios.
  7. **Sin estrategia por defecto** en el repositorio: cada consumidor declara la suya, porque es
     información contable.
  8. Antes de implementar: revisar cómo se representan los cancelados en la base (que el bruto
     realmente los incluya) y si el estado de cuenta contempla el período contable.
  9. Agregar y modificar tests para que ambos casos de uso mantengan su comportamiento de forma
     independiente y evitar regresiones.
  10. Respetar las convenciones del proyecto y no introducir abstracciones que no hagan falta.
- **Lo que encontró la revisión (ejecutando):** los cancelados son solo soft delete y conservan
  `status = paid` (no existe un estado "cancelled"); el job **no filtraba por período** (sumaba
  todo el histórico) y nadie lo despacha en el código. La IA propuso período por mes de
  `paid_at`, opcional para no romper jobs ya encolados. **Aceptado.**
- **También decidí:** el agente no commitea en el repo de la prueba; los commits los hago yo.
- **Resultado:** tests primero (14 en rojo), implementación, 18 tests en verde (25 aserciones),
  Pint en verde, endpoint con el seeder → `{"total_cents":120000}`. Verificaciones extra: un job
  serializado con el formato viejo (sin período) se procesa bien; una mutación que cambia la
  estrategia del dashboard hace fallar 3 tests.
- **Detalle de la IA que vale registrar:** la propiedad `period` del job se declaró con valor por
  defecto y no promovida en el constructor; promovida, un job viejo deserializado la dejaría sin
  inicializar y fallaría al leerla.

### #11 · 2026-11-28 · Revisión de la Tarea 1 contra el evaluador
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** analizar si la Tarea 1 cumple todo lo que pide el evaluador.
- **Qué encontró la IA:** el código cumple, pero faltaban `SOLUCION.md`, rama, PR y bitácora en
  el repo de la prueba; un bug propio (un período `2026-13` se aceptaba en silencio y desbordaba
  al mes siguiente); un comentario desactualizado en el job; `Payment::user()` sin uso; el
  prefijo `I` fuera de la convención de Laravel; el `queue:restart` sin documentar; y 2 archivos
  originales que no pasan Pint.
- **Decisiones mías:**
  - *Aceptada:* corregir el comentario del job y documentar `queue:restart` en "seguro de desplegar".
  - *Rechazada la opción de quitar `Payment::user()`:* la dejo y se explica en el código, porque se
    simula un proyecto real.
  - *Rechazada la opción de renombrar a `PaymentRepositoryInterface`:* mantengo el prefijo `I`;
    es una forma de trabajo que aprendí en un equipo anterior, donde era política.
  - *Pedí* crear `SOLUCION.md` empezando por el link al agente y a Confluence, y dejar la
    bitácora en SOLUCION.md, la rama y el PR como paso final.
- **Error de la IA reconocido:** el comentario del job quedó desactualizado porque al agregar el
  período actualizó el docblock de la propiedad pero no releyó el comentario de `handle()`; la
  autorevisión miró el código y los tests, no los comentarios.

### #12 · 2026-11-28 · Dashboard sin período y estilo con Pint
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** cerrar dos puntos de la revisión de la Tarea 1.
- **Dashboard sin período:** la IA explicó que el bug corregido era contar cancelados y que el
  dashboard nunca tuvo período. **Decisión:** no se implementa; se menciona en SOLUCION.md como
  punto visto, fuera del alcance de la prueba, porque requiere definiciones de negocio.
- **Pint en archivos originales:** la IA propuso aplicar las dos correcciones en un commit aparte
  para no mezclar cambios ajenos al arreglo. **Rechazada:** van en el mismo commit; son
  correcciones de formato que no modifican los flujos. El criterio quedó explicado en SOLUCION.md.
- **Hallazgo de la IA al aplicarlo:** corriendo Pint sobre todo el proyecto aparece un tercer
  detalle en `bootstrap/app.php` (espacios sobrantes). No lo aplicó: no estaba en lo aprobado.
  Lo consultó, lo aprobé con el mismo criterio y se corrigió: Pint queda en verde en todo el proyecto.

### #13 · 2026-11-28 · Tarea 1 lista: validación del período y comentarios
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** volver a revisar la Tarea 1 contra el evaluador, incluyendo los comentarios del
  código, que también se evalúan.
- **Qué encontró la IA:** el bug del período seguía abierto (`2026-13` desbordaba en silencio);
  un comentario **falso** en un test ("cancelado en diciembre": el test cancela en la fecha de
  ejecución); tildes en los comentarios de los tests, cuando el proyecto escribe sin tildes; y
  una afirmación especulativa en el comentario de `Payment::user()`.
- **Decisión:** aceptadas las cuatro correcciones.
- **Resultado:** test del período inválido primero (3 de 5 casos en rojo), validación estricta
  `YYYY-MM` en `MonthlyStatementService`, 23 tests en verde (30 aserciones), Pint en verde en los
  46 archivos. SOLUCION.md actualizada. La Tarea 1 queda lista.
- **Error de la IA reconocido:** el comentario falso lo escribió la IA al crear el test, sin
  contrastarlo con lo que el test hace de verdad.

### #14 · 2026-11-28 · Tarea 2: investigación de las decisiones de negocio
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5) con búsqueda web.
- **Pedido:** dejar asentado en SOLUCION.md que en un proyecto real las ambigüedades las define
  el analista con los responsables del negocio, y que en la prueba las resuelvo yo; e investigar
  D1–D8 una por una: cómo lo resuelven otros sistemas, los estándares de Laravel y, con mayor
  peso, las reglas contables y administrativas de México para 2026.
- **Qué hizo la IA:** escribió el criterio al inicio de la Tarea 2 en SOLUCION.md; investigó con
  fuentes primarias (DOF, Código Civil Federal, LFPC, LFPDPPP, OWASP, Stripe, Laravel) y publicó
  en Confluence una recomendación por decisión, todas marcadas como pendientes de mi decisión.
- **Hallazgos que cambian el análisis:** la reforma al art. 76 Bis de la LFPC (DOF 12/12/2025)
  exige avisar una renovación automática al menos 5 días naturales antes; el Código Civil
  Federal cuenta los días de 24 a 24 horas y exige que el último día sea completo, lo que
  respalda "vence al final del día"; la Zona Centro de México es UTC−6 fijo desde 2022.
- **Supuesto de la IA, señalado:** que LexCore opera en México (textos en español y formato de
  montos); no está dicho en el enunciado.
- **Decisión:** pendiente. Las ocho opciones las elijo yo.

### #15 · 2026-11-28 · Tarea 2: decisiones D1–D8, una por una
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** decidir las ambigüedades de la regla de cobertura con la investigación publicada en
  Confluence ("Tarea 2 · Investigación de decisiones de negocio").
- **Decisiones mías:**
  - *Aceptadas tal cual:* D1 (`created_at` desc, desempate por `id`), D5 (fecha solo si vigente),
    D6 (0 a 7 días naturales inclusive, por el enunciado y la LFPC), D7 (regla literal: "no
    podemos contradecir al negocio; sí avisar") y D8 (documentar, fuera de alcance: "la
    investigación era para responder las definiciones faltantes, no para buscar nuevas").
  - *D3, con contexto mío:* Hora del Centro (UTC−6), porque el empleador está en Morelia,
    Michoacán; por eso también se usaron las reglas de México. Confirma el supuesto de la IA.
  - *D4, corregida dos veces:* acepté el back (`200` + `expired`), pero "no es lo mismo renovar
    que contratar". La IA propuso una bandera `has_plans`; la **rechacé** y propuse devolver la
    fecha de contratación del plan más reciente (`contracted_at`): si nunca contrató, la fecha
    no existe. Dato real en lugar de bandera y sin consulta extra.
- **Error de la IA detectado al ejecutar (D2):** la trampa "el seeder pierde `created_at`" era
  **falsa**. `db:seed` corre los seeders con `Model::unguarded()`, así que el dato se guarda. La IA
  la había marcado CONFIRMED solo leyendo. Además, en el chat afirmó que el desempate por `id` daba
  igual el resultado correcto, y era al revés: el plan viejo se inserta después y tiene el `id`
  mayor. Lo detectó al verificar antes de implementar. D2 queda abierta.

### #16 · 2026-11-28 · D2 cerrada y la regla decidida, documentada como trabajo nuevo
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** cerrar D2 (no tocar la lógica del seeder, corregir la documentación de la trampa
  falsa, agregar un comentario explicativo) y actualizar la documentación principal con las
  decisiones, con un diagrama de flujo nuevo. "No toques el viejo: es trabajo nuevo que se debe
  evidenciar."
- **Qué hizo la IA:** corrigió la trampa falsa en 9 lugares (conocimiento del agente, casos de
  evaluación, análisis técnico, análisis de la tarea, investigación y el diagrama de datos);
  agregó el comentario en `DemoSeeder` y verificó ejecutando lo que afirma (fuera del seeder,
  `Coverage::create()` sí descarta `created_at`); dibujó `t2-regla-decidida` y sumó a "Análisis de
  la tarea" la regla con las decisiones y ejemplos de respuesta.
- **Error de la IA, corregido por la instrucción:** antes de la indicación había editado el diagrama
  de flujo viejo para quitar la línea de D2. Lo restauró desde git: el diagrama del análisis
  inicial queda intacto como evidencia, con una nota que remite al nuevo.
- **Resultado:** 23 tests en verde y Pint en verde (el seeder solo sumó un comentario); páginas
  publicadas sin errores.

### #17 · 2026-11-28 · Tarea 2: diseño antes de implementar
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5).
- **Pedido:** una propuesta de solución para la Tarea 2 coherente con la arquitectura de la Tarea 1,
  la existente, las decisiones D1–D8 y los criterios del evaluador: componentes, funcionamiento y
  pruebas.
- **Sugerencia de la IA:** repositorio con interfaz (como en la Tarea 1) y la regla en un solo
  service; **sin Strategy**, porque hay una sola regla; un objeto de resumen, un enum de estados,
  la zona horaria en configuración y un evento en el botón del badge.
- **Decisiones mías:** aceptados el objeto, la configuración y el evento. Pedí que me explicara el
  enum; lo acepté con una condición: **sin literales innecesarios** en el código, con un archivo de
  constantes también en el front. Pedí documentar el plan con árbol de componentes y de métodos
  antes de tocar código, e interrumpí la implementación: "no implementes hasta que no te indique".
- **Resultado:** página "Tarea 2 · Diseño de la solución" con tres diagramas nuevos; enlazada desde
  "Análisis", "Análisis de la tarea" y SOLUCION.md. Sin cambios en el código del proyecto.

### #18 · 2026-11-28 · Tarea 2 implementada según el diseño
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5), suite en Docker, Node para el badge.
- **Pedido:** "ejecuta el plan".
- **Qué hizo la IA:** tests primero (17 en rojo); después repositorio y scopes, enum, objeto de
  resumen, configuración, service, controller, constantes del front y el badge; SOLUCION.md
  §Tarea 2 con las decisiones, el diseño, los tests y los riesgos avisados.
- **Error de la IA, detectado por los propios tests:** el test del seeder fallaba porque el
  usuario del `setUp` usaba el mismo email que Luis del seeder (email único). Se corrigió el test.
- **Detalle que corrigió sola:** el mensaje de error del badge estaba sin tilde ("mas tarde"); los
  comentarios del proyecto van sin tildes, pero el texto que ve el usuario tiene que estar bien escrito.
- **Verificación:** 46 tests en verde (66 aserciones), Pint en verde, endpoint real con el seeder,
  dos mutaciones atrapadas (ventana de 6 días; zona UTC), ningún literal de estado fuera de los
  archivos de constantes, script del badge ejecutado con Node.

### #19 · 2026-11-28 · Tarea 2 contra el enunciado: el seeder calculaba "hoy" en UTC
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5), suite en Docker.
- **Pedido:** revisar la Tarea 2 contra el README y los comentarios del código, y verificar los entregables.
- **Hallazgo:** el comentario de `CoverageTest` pide cubrir los casos frontera "en los datos del
  seeder". Cargándolo a distintas horas de CDMX, desde las 18:00 Carla aparecía `expiring_soon` en
  lugar de `expired`: el seeder usaba `Carbon::today()` en UTC y la regla cuenta el día en la Hora del Centro.
- **Error de la IA (1):** el diseño no lo había visto; el test del seeder fijaba el reloj a las 12:00,
  justo una hora en la que no se nota.
- **Opciones propuestas:** A, solo documentarlo; B, que el seeder use la zona del negocio.
  **Jose eligió B: "las horas deben coincidir".**
- **Error de la IA (2), atrapado por el test:** usé `Illuminate\Support\Carbon`, que es mutable;
  `addMonths()` cambiaba `$today` para las líneas siguientes y los tres casos del seeder fallaron.
  Se pasó a `CarbonImmutable`.
- **Verificación:** test nuevo a las 12:00, 18:00 y 23:59 de CDMX (rojo con UTC, verde con la zona
  del negocio); 48 tests en verde (74 aserciones), Pint en verde; seeder real: Carla `expired`.
- **Detalles menores del badge** (watch de `userId`, estado desconocido, reintentar): avisados, sin cambios.

### #20 · 2026-11-28 · Tarea 3: el criterio de Jose y el plan de implementación
- **Herramienta:** testLaboral (Claude Code, Claude Opus 5.5); documentación de Laravel 13 y el `vendor` instalado.
- **Qué propuso la IA:** una tabla A/B/C/D con lo que se rompe primero y la recomendación "C con dos
  correcciones" (filtrar candidatos en la base e idempotencia).
- **Qué hizo Jose:** propuso su propio diseño para trabajarlo juntos: C con el filtro de B, **solo IDs**
  con `chunkById(500)` para no hidratar modelos, un job por ID que recibe solo el ID y revalida, cola
  compartida para escalar horizontalmente. Sus argumentos: separación de responsabilidades y aislamiento
  de fallos. Escribió su criterio sobre A (memoria, tiempo, costo de hidratar Eloquent), B (el mismo
  problema postergado) y D (potencial de rendimiento, pero fallos parciales y concurrencia entre N
  servidores sin reserva atómica). Pidió adaptarlo a los componentes de las Tareas 1 y 2.
- **Aportes de la IA aceptados (5):** consulta como superconjunto y regla exacta en el job; idempotencia
  por usuario, vencimiento y noche; `onOneServer()` (sin él, N servidores despachan N veces); rate limit
  global en Redis; distinguir errores temporales de permanentes.
- **Hueco que la IA marcó:** avisar cada noche "a quienes vencen en 7 días" puede mandar hasta 8 correos
  por vencimiento. Jose respondió que el proceso corre cada noche, como dice el enunciado; la IA lo
  documentó como un aviso por noche y dejó la alternativa (uno por vencimiento), pendiente de confirmar.
- **Verificación contra el código instalado:** el atributo `RetryFor` de la documentación **no existe**
  en Laravel 13.24; el plan usa `retryUntil()`. Confirmados en `vendor` los middlewares y la excepción
  SMTP que usa el plan.
- **Entregables:** SOLUCION.md §Tarea 3 (431 palabras, una cuartilla) y la página "Tarea 3 · Plan de
  implementación", escrita para que otra persona o un modelo más económico la ejecute sin volver a decidir.

### #21 · 2026-11-28 · Tarea 3: la respuesta no entraba en una cuartilla
- **Pedido de Jose:** verificar que la Tarea 3 sea una respuesta escrita de máximo una cuartilla.
- **Error de la IA:** había dado por buena una versión de 431 palabras (2.641 caracteres) tomando como
  medida una hoja carta a espacio simple. La convención en español es de ~1.700 caracteres o 200–250 palabras.
- **Corrección:** la IA propuso una versión de ~215 palabras con todos los argumentos de Jose; Jose la
  aprobó y pidió agregar en el punto 3 el link a la Tarea 3 de "Análisis de la tarea". Resultado:
  214 palabras. El link al plan sale de la sección de arriba para no pasar el límite; el plan queda
  enlazado desde esa página.

### #22 · 2026-11-28 · Revisión final de las tres tareas contra el README
- **Pedido de Jose:** revisar si las tareas 1, 2 y 3 cumplen todos los criterios para darlas por resueltas.
- **Qué hizo la IA:** suite (48 en verde), Pint, endpoints reales con el seeder y `coverage:resend`
  con los 4 usuarios; cruce de cada pedido del README y de los comentarios del código.
- **Hallazgos de la IA (4):** la página "Análisis" seguía con el estado del 27/11; faltaban en
  SOLUCION.md los links al plan de la Tarea 3 y a la bitácora; un "Hoy, 23 tests" viejo en la Tarea 1;
  y la constancia de `coverage:resend` le decía a Pedro "vence: sin registro" aunque tiene planes
  (efecto de D5 sobre un texto original).
- **Decisiones de Jose:** D10, "ajustar el comando y justificarlo en un comentario"; frecuencia de la
  Tarea 3, "se avisa todos los días"; corregir los otros tres; **no** empezar todavía el paso final.
- **Verificación:** 3 tests del comando en rojo primero; después 50 tests en verde (80 aserciones),
  Pint en verde. Constancias con el seeder: Ana y Luis vigentes con fecha, Carla y Pedro "vencida".

### #23 · 2026-11-28 · Prueba funcional en local, back y front
- **Pedido de Jose:** correr todo el sistema en local y probarlo a mano, más allá de los tests.
- **Qué hizo la IA:** un banco en `eval/funcional/` (repo del agente) que sirve en el mismo origen la
  API real, los archivos reales del badge y una página de prueba, sin instalar Vue ni tocar el
  proyecto. Back: endpoints, comando, servicio del estado de cuenta y job. Front: el badge en Chrome
  con 7 casos y clics en los botones.
- **Resultado:** todo según lo esperado; sin errores en la consola. Detalle en `eval/funcional/README.md`.
- **Nota:** el 404 trae la traza porque el entorno local tiene `APP_DEBUG=true`; en producción va en `false`.

### #24 · 2026-11-28 · Jobs probados con una cola y un worker reales
- **Pregunta de Jose:** "¿también probaste los jobs?". **Respuesta honesta de la IA:** solo en modo
  `sync`, que no serializa ni pasa por la cola; propuso probarlo con `QUEUE_CONNECTION=database`. Jose dijo que sí.
- **Resultado:** jobs nuevos con y sin período, un job con el payload del código anterior (solo
  `userId`) y `queue:restart` con un worker corriendo: todo DONE, `failed_jobs` vacía.
- **Hallazgo:** Laravel 13 no serializa propiedades con su valor por defecto; un job nuevo sin período
  tiene el mismo payload que uno viejo. Confirma la decisión de `period` no promovido.
- **Errores de la IA en el banco (2):** `tinker` con un archivo queda esperando entrada y colgó el
  contenedor (se paró solo ese contenedor y se usó `--execute`); el script de payload viejo bajaba el
  contador de propiedades sin haber quitado ninguna y el job falló. Se investigó la excepción en
  `failed_jobs` antes de corregir: el error era del banco, no del código.

### #25 · 2026-11-28 · Página "Cómo funciona el agente testLaboral"
- **Pedido de Jose:** una página que explique cómo funciona el agente, entendible para un junior, con
  esquemas, diagramas de flujo y mapa de archivos.
- **Qué hizo la IA:** página nueva bajo "Desarrollo de software" con 4 diagramas (mapa de archivos, flujo
  de un pedido, seis capas con las barreras, publicación en Confluence), tablas de skills, permisos,
  barreras, herramientas y memoria, los errores que atrapó el proceso y un glosario. La sumó al índice
  de "Análisis".
- **Corrección propia:** el primer diagrama de capas salió enredado y se rehízo; al verificar la página
  en Confluence, los saltos de línea dentro de los párrafos se veían como cortes duros. Se unieron las
  líneas en la fuente de esta página.
- **Pendiente de Jose:** el mismo corte afecta a las otras páginas; arreglarlo para todas es cambiar
  `render-confluence.py`, que requiere su aprobación.

### #26 · 2026-11-28 · Cortes de línea en todas las páginas de Confluence
- **Pedido de Jose:** OK para cambiar `render-confluence.py` (herramienta del agente, requiere su aprobación).
- **Qué hizo la IA:** el render une las líneas dentro de párrafos, ítems y celdas, y respeta los
  bloques de código. Test nuevo en `test-herramientas.sh` (párrafo, ítem y código). Se regeneraron y
  publicaron las 8 páginas; 0 párrafos con saltos internos, y se verificaron dos páginas en Chrome.
- **Error de la IA, atrapado por los tests de las herramientas:** la primera versión usaba `\` dentro
  de una f-string, que no compila en Python anterior a 3.12; se reescribió con una función auxiliar.

### #27 · 2026-11-28 · Bitácora dentro de SOLUCION.md y push del agente
- **Pedido de Jose:** completar los entregables. Primero, OK para subir el repo del agente (21 commits
  sin subir: GitHub mostraba el agente del 27/11). Después, la bitácora en SOLUCION.md: "una tabla
  con las entradas más importantes más un link al inicio a la bitácora completa" en Confluence.
- **Qué hizo la IA:** antes del push revisó contenido e historial (sin datos del empleador actual ni
  credenciales) y que la cuenta fuera `eJme1992`. En SOLUCION.md, sección "Bitácora de IA" con el link
  y 14 filas: rechazos, correcciones, aceptaciones con condición y los errores de la IA.
- **Pendiente:** verificar permisos en el repo de la prueba, rama, commits (Jose), PR y push final.

### #28 · 2026-11-28 · Paso final: rama, commits y descripción del PR
- **Pedido de Jose:** "arma todo el paso 4 vos" (rama, commits y descripción del PR).
- **Qué hizo la IA:** `salidas/entrega/commits.sh` crea la rama `solucion/edwin-mogollon` con 9 commits,
  uno por cambio y en el orden del trabajo (setup, Tarea 1 en dos, Tarea 2 en cinco, documentación),
  con un mensaje que explica el porqué; no hace push. `AppServiceProvider` cambió en las dos tareas: el
  commit de la Tarea 1 lleva solo su binding. Descripción del PR en `salidas/entrega/pr.md`.
- **Verificación:** el script se corrió en una copia descartable dentro del contenedor (el repo real
  quedó en `main`, intacto). La suite queda en verde en los 9 commits (5 → 11 → 23 → 28 → 50 tests);
  el árbol final es idéntico al de trabajo; autor Edwin Mogollón en todos.
- **Nota:** los dos primeros commits heredan los 3 archivos originales que no pasan Pint; se corrigen
  en el commit del arreglo de SOP-114, como decidió Jose (#12).
- **Pendiente de Jose:** quién ejecuta los commits (la regla vigente dice que los hace él) y el push.

### #29 · 2026-11-28 · Commits en el repo real y verificación de la rama
- **Decisión de Jose:** "los commits los indico yo, más los corres vos"; dejar la coautoría de la IA en
  los mensajes.
- **Qué hizo la IA:** corrió `commits.sh` en el repo real: rama `solucion/edwin-mogollon`, 9 commits,
  árbol limpio, sin push. Verificación final sobre la rama: 50 tests en verde (80 aserciones), Pint en
  verde en 51 archivos, dashboard 120.000 y cobertura de los 4 usuarios del seeder como se esperaba.
- **Pendiente:** push único y PR, solo con la aprobación explícita de Jose.

### #30 · 2026-11-28 · Push único y Pull Request
- **Aprobación de Jose:** "sí, te doy mi ok".
- **Qué hizo la IA:** push de la rama `solucion/edwin-mogollon` a `pjvgit/prueba-lexcore-edwin-mogollon`
  con `git-personal.sh` (cuenta `eJme1992`) y PR #1 contra `main`: abierto, 9 commits, sin conflictos.
- **Tropiezo:** `git-personal.sh pr` corre `gh` dentro del repo de la prueba, así que la ruta relativa
  del cuerpo del PR no existía; se reintentó con la ruta absoluta. Queda propuesto (cambio de
  herramienta, requiere OK de Jose) resolver la ruta en el script.
