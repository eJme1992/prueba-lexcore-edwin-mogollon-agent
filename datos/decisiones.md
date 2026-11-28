# Decisiones de Jose

Una línea por decisión: fecha · qué · por qué (palabras de Jose cuando las haya). Fuente para
la sección de supuestos de SOLUCION.md.

- 2026-11-27 · Agente nuevo `testLaboral` en Developer/Personal, no extensión de AsistenteLaboral.
- 2026-11-27 · El agente resuelve, documenta, corre el proyecto en local y llena la bitácora; la entrada #1 de la bitácora es la construcción de este agente con Constructor.
- 2026-11-27 · Repos personales con la cuenta GitHub personal (eJme1992), no la laboral.
- 2026-11-27 · Tres objetivos: tareas 1–3 · SOLUCION.md + bitácora · el agente como entregable propio, prolijo para que la empresa lo analice. Rol del agente: soporte de este código, bugs complejos y desarrollos nuevos sobre la estructura existente con buenas prácticas.
- 2026-11-27 · Orden: primero políticas, restricciones y skills del agente; no se avanza a la solución hasta que Jose lo pida. "No se puede codear sin tener el entorno correctamente configurado y tú eres parte de mi entorno de desarrollo."
- 2026-11-27 · Consultar no es modificar: mientras Jose pide información o repregunta, el agente responde sin modificar nada; solo cambia ante una instrucción explícita (politicas/autonomia.md).
- 2026-11-27 · Se respeta el versionado del sistema: si `composer.lock` fija PHP ≥ 8.4.1, se usa esa versión; `composer update` e `--ignore-platform-reqs` prohibidos. "En los sistemas legacy se debe mantener la estructura. No sabemos los recursos que tiene el servidor y si es factible actualizar sin romper nada."
- 2026-11-27 · Repo de la prueba: varios commits locales y un único push a GitHub al terminar todo, unificado, con aprobación explícita de Jose (regla de la prueba). Solo para el repo de la prueba.
- 2026-11-27 · El proyecto corre en Docker con PHP 8.4 (la versión que exige composer.lock), sin modificar el proyecto ni el lock: se esquiva la trampa de la versión adaptando el entorno.
- 2026-11-28 · T1: arquitectura Repository + Strategy + DI. `IPaymentRepository`/`PaymentRepository` hace la consulta y la agregación; `ExcludeCancelledStrategy` (DashboardService) e `IncludeCancelledStrategy` (MonthlyStatementService, CONT-201); sin estrategia por defecto; el job deja de depender de DashboardService. Rechazada la propuesta de la IA de dos métodos en el servicio: "eficaz, pero poco elegante, poco escalable y no alineada con la separación de responsabilidades".
- 2026-11-28 · T1: período del estado de cuenta = mes por `paid_at` (YYYY-MM, UTC), opcional; sin período, el job conserva el cálculo histórico para no romper jobs ya encolados.
- 2026-11-28 · El agente solo commitea su propio repo, nunca el del proyecto de la prueba.
- 2026-11-28 · Prefijo `I` en interfaces (`IPaymentRepository`): se mantiene aunque no es convención de Laravel; "es una forma de trabajo que aprendí en Wayni y era una política de la empresa".
- 2026-11-28 · `Payment::user()` se deja aunque no se use: el proyecto simula uno real; se explica en el código.
- 2026-11-28 · SOLUCION.md empieza con el link al repo del agente (que lo vean) y a Confluence. La bitácora en SOLUCION.md, la rama y los commits del proyecto son el **paso final**: no se listan a Jose hasta que las tres tareas estén listas.
- 2026-11-28 · Pint: se corrigen `Controller.php` y `User.php` (originales) **en el mismo commit** del arreglo de la Tarea 1, no en uno aparte como propuso la IA. Criterio: "son correcciones, no modifican los flujos si se aplican". Se explica en SOLUCION.md.
- 2026-11-28 · Dashboard sin período: no se implementa; se menciona en SOLUCION.md como punto visto, fuera del alcance, que requiere definiciones de negocio.
- 2026-11-28 · Pint también en `bootstrap/app.php` (espacios sobrantes), mismo criterio y mismo commit. Pint queda en verde en todo el proyecto.
