# Tarea 1 · SOP-114 — datos del bug

Método: skill `depurar`. Análisis y trampas: `conocimiento/prueba.md` §Tarea 1 y
`conocimiento/arquitectura.md` R2–R5.

- **Síntoma:** dashboard 150000 centavos ($1,500) vs contabilidad 120000 ($1,200).
- **Reproducción esperada:** `curl -s localhost:8000/api/dashboard/revenue` →
  `{"total_cents":150000}` con el seeder, antes del arreglo.
- **Consumidores de `DashboardService::sumPayments()`:** `DashboardController::revenue`
  (necesita **neto**) y `GenerateMonthlyStatementJob::handle` (necesita **bruto**, CONT-201).
- **Tests a fijar antes del arreglo:**
  - dashboard / neto excluye cancelados: 120000;
  - estado de cuenta / bruto los incluye: 150000, a través del job o del método que use;
  - el endpoint devuelve el valor, no solo `total_cents` en la estructura;
  - `DashboardTest::test_dashboard_shows_total_revenue` hoy afirma 150000: se corrige.
- **Forma del arreglo (decisión de Jose, 2026-11-28):** Repository + Strategy + DI.
  `IPaymentRepository::sumPaidAmount(IPaymentQueryStrategy, ?userId, ?CarbonPeriod)` sin
  estrategia por defecto; `ExcludeCancelledStrategy` (DashboardService::totalRevenue) e
  `IncludeCancelledStrategy` (MonthlyStatementService::grossTotal, CONT-201). El job usa
  MonthlyStatementService; recibe `userId` y un período `YYYY-MM` opcional (por `paid_at`).
  La propuesta de "dos métodos" fue rechazada (bitácora #10).
- **Commits sugeridos:** test que expone el bug → arreglo → ajustes. Si el primero va en rojo
  a propósito, lo decide Jose.
- **SOLUCION.md §Tarea 1:** síntoma · reproducción · causa raíz · por qué filtrar en
  `sumPayments()` rompe CONT-201 · arreglo · tests · riesgos de despliegue (job en cola,
  periodo no filtrado).

## Secuencia de commits propuesta a Jose (los commits los hace él)
1. `Dockerfile`, `docker-compose.yml`, `.dockerignore` — receta con PHP 8.4 que respeta el lock.
2. `Payment`, `app/Repositories/*`, `AppServiceProvider` — repositorio de pagos con estrategias.
3. Tests de la Tarea 1 (en rojo hasta el 4; o unir 3 y 4 si se prefiere que ninguno quede en rojo).
4. `DashboardService`, `MonthlyStatementService`, job, controller **+ Pint en `Controller.php`,
   `User.php` y `bootstrap/app.php`** (decisión de Jose: mismo commit; ver SOLUCION.md §Estilo).
5. `SOLUCION.md`.
