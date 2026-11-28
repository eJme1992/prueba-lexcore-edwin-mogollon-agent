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
- 2026-11-28 · T2 D1: plan más reciente = `created_at` descendente, desempate por `id` (recomendación aceptada: "sigue la recomendación, pon ok").
- 2026-11-28 · T2 D3: el fin del día se evalúa en la Hora del Centro (UTC−6, `America/Mexico_City`) porque es la zona del empleador (Morelia, Michoacán); por la misma razón se usan las reglas contables y administrativas de México.
- 2026-11-28 · T2 D4: usuario sin planes → `200` con `status: expired` y `expires_at: null` (recomendación aceptada en el back). Corrección de Jose en el front: "no es lo mismo renovar que contratar". La IA propuso una bandera `has_plans`; Jose la reemplazó por la fecha de contratación del plan más reciente (`contracted_at`): "si el plan nunca se contrató esta fecha no existe", sin bandera ni if innecesario en el back. `null` → Contratar; con fecha → Renovar.
- 2026-11-28 · T2 D5: `currentExpiration()` devuelve la fecha solo si la cobertura está vigente (incluye expiring_soon); si no, `null` (recomendación aceptada).
- 2026-11-28 · T2 D6: `expiring_soon` = de 0 a 7 días naturales inclusive, en la Hora del Centro, "para cumplir el enunciado y la ley mexicana" (LFPC art. 76 Bis VIII: aviso ≥ 5 días naturales).
- 2026-11-28 · T2 D7: regla literal (si el plan más reciente está impago no hay cobertura, aunque uno anterior pagado siga vigente). "No podemos contradecir al negocio; sí avisar": el riesgo LFPC art. 7 se documenta en SOLUCION.md.
- 2026-11-28 · T2 D8: el endpoint sin autenticación se documenta como riesgo alto fuera de alcance (propuesta: Sanctum + Policy). "La investigación era para responder las definiciones faltantes, no para buscar definiciones nuevas."
- 2026-11-28 · T2 D2: no aplica (falso positivo del análisis: db:seed corre con Model::unguarded() y guarda created_at). No se toca la lógica del seeder; se agrega un comentario que lo explica. Se corrige la documentación que lo presentaba como trampa.
- 2026-11-28 · Documentación de la T2: el diagrama de flujo del análisis inicial se conserva sin cambios; la regla con las decisiones va en un diagrama nuevo (t2-regla-decidida), "es trabajo nuevo que se debe evidenciar".
- 2026-11-28 · T2 diseño: `CoverageService::summarize()` devuelve un objeto de solo lectura `CoverageSummary` (no un array); la zona horaria del negocio va en configuración (`app.business_timezone` = America/Mexico_City); el botón del badge emite un evento (`contract`/`renew`). Pendiente: enum `CoverageStatus` (Jose pidió explicación).
- 2026-11-28 · T2 diseño: enum `CoverageStatus` aprobado; "en el código no debe haber literales innecesarios": el enum es el único lugar de los estados en el back y el front tiene su archivo de constantes (`resources/js/constants/coverage.js`).
- 2026-11-28 · T2: el plan se documenta primero (página "Tarea 2 · Diseño de la solución", con árbol de componentes y de métodos). "No implementes hasta que no te indique."
