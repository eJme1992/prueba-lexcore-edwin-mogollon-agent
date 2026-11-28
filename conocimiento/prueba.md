# La prueba LexCore — enunciado y trampas

Fuente: README.md y código del repo, commit `e3df609` (2026-11-26). Análisis inicial del
2026-11-27, por lectura de código: todo lo marcado CONFIRMED está leído, **no ejecutado**
todavía. Al ejecutarlo, actualizá la etiqueta.

## Qué se entrega
- Rama propia + PR contra `main`. Commits como en un proyecto real: **el historial se evalúa**.
- `SOLUCION.md`: causa raíz T1 · supuestos T2 · respuesta T3 · **bitácora de IA**.
- Descripción del PR: resumen de la bitácora + cambios de setup si los hubo.
- Lo que más pesa en la bitácora, según el enunciado: los rechazos justificados. Una bitácora
  vacía con código evidentemente generado cuenta en contra.
- Sigue una sesión en vivo de 90 min: defender decisiones, parte sin asistentes.

## Setup (README)
`composer install` (nunca update) · `.env` desde `.env.example` · `key:generate` ·
`touch database/database.sqlite` · `migrate --seed` · `php artisan test` "llega en verde".
Entorno: `composer.json` pide PHP ^8.3, pero `composer.lock` exige ≥ 8.4.1 (Symfony 8.1); local hay 8.3.13. Se respeta el lock: corre en Docker con PHP 8.4.28 (ver `conocimiento/tareas/setup.md`).

## Tarea 1 — SOP-114: dashboard $1,500 vs contabilidad $1,200

- **Causa (CONFIRMED por lectura):** `DashboardService::sumPayments()` usa
  `DB::table('payments')`. El query builder no aplica el global scope de `SoftDeletes` de
  `Payment`, así que suma el pago de Carla (30000) borrado lógicamente como cancelado.
  50000 + 70000 + 30000 = 150000.
- **Trampa 1:** `GenerateMonthlyStatementJob` llama al **mismo** método y CONT-201 exige ahí el
  **bruto con cancelados**. Filtrar `deleted_at` dentro de `sumPayments()` arregla el
  dashboard y rompe a contabilidad. Hace falta separar neto (dashboard) y bruto (estado de
  cuenta), con nombres que digan cuál es cuál.
- **Trampa 2:** `DashboardTest::test_dashboard_shows_total_revenue` afirma `150000`: el test
  codifica el bug y por eso la suite "llega en verde". Se corrige el test (neto = 120000) y se
  agrega uno del bruto (150000) **antes** de tocar el servicio.
- "Seguro de desplegar": el job es `ShouldQueue`. Si se renombra o cambia la firma de un
  método que usa un job encolado, los jobs ya serializados en la cola podrían fallar al
  procesarse. Conviene mantener compatibilidad (el job sigue recibiendo `userId`) y revisarlo
  explícitamente en SOLUCION.md. Cubrir también que `test_revenue_endpoint_returns_total`
  verifique el valor, no solo la estructura.
- Para pensar (documentar, no necesariamente cambiar): el ticket habla de "el periodo" y el
  dashboard no filtra por fecha; `status` solo cuenta `paid` (pending/failed fuera, bien).

## Tarea 2 — estatus de cobertura

Regla: activa si el **plan más reciente** está **pagado** y **no vencido**; vence **al final
del día** de `expires_at`. Faltan `isCoverageActive()`, `currentExpiration()`, el endpoint
`GET /api/users/{user}/coverage`, `CoverageBadge.vue` (active · expiring_soon ≤ 7 días ·
expired · loading · error) y los tests de los casos límite.

Trampas encontradas (CONFIRMED por lectura):
- ~~El seeder descarta `created_at` sin avisar~~ — **falso positivo, corregido el 28/11:** `Coverage::$fillable` no incluye `created_at`, pero `db:seed` (y `$this->seed()` en los tests) corre los seeders con `Model::unguarded()`, así que el dato se guarda. Verificado ejecutando. Pedro queda con su plan
  viejo creado hace 70 días y el impago como el más reciente.
- **El cast `date` deja `expires_at` a las 00:00.** Comparar con `now()` marca vencido a Luis
  (vence hoy) durante todo el día. Hay que comparar contra el final del día o por fecha.
- **Zona horaria:** "final del día" ¿de qué zona? `config/app.php` (revisar `timezone`) vs la
  del usuario.
- `currentExpiration()` dice "fecha de vencimiento **vigente**, o null": ¿devuelve la fecha
  del plan más reciente aunque esté impago o vencido? El comando `coverage:resend` imprime
  `vencida (vence: <fecha>)`: con un plan impago futuro diría "vencida (vence: en 5 días)".
- Usuario **sin ningún plan**: ¿`expired`, `none` o 404?
- `expiring_soon`: ¿≤ 7 días inclusive del día 7? ¿un plan que vence hoy es expiring_soon?
- El endpoint **no tiene autenticación**: cualquiera puede consultar la cobertura de cualquier
  usuario cambiando el id (IDOR). Fuera del alcance pedido, pero hay que mencionarlo.
- `ResendCoverageNotice` hace `strtolower` del email y busca con `=`; en SQLite `=` distingue
  mayúsculas. Un email guardado con mayúsculas no se encuentra. Menor, documentarlo.

Seeder (hoy = fecha de ejecución):
| Usuario | Planes | Lectura esperada (a confirmar con los supuestos) |
|---|---|---|
| Ana | pagado, vence +3 meses | active |
| Luis | pagado, vence hoy | activo hasta las 23:59:59 → expiring_soon |
| Carla | pagado, venció ayer | expired |
| Pedro | impago vence +5 días (nuevo) · pagado venció hace 40 días (viejo) | más reciente = impago → no activo |

## Tarea 3 — pregunta de criterio (≤ 1 cuartilla, sin código)
Proceso nocturno para 50.000 usuarios, aviso a 7 días. Opciones A (User::all + Mail inline),
B (join + mail inline), C (chunkById(500) + un job por usuario), D (SQL a tabla temporal +
envío por lotes de 1.000 vía API del proveedor). Pide: cuál va a producción mañana, qué se
rompe primero en las otras con 500.000 usuarios, y qué le falta a la elegida (observabilidad,
reintentos, idempotencia). Jose elige; el agente prepara el análisis.
