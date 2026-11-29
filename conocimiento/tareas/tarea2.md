# Tarea 2 · cobertura — decisiones y casos

Método: skills `decidir` y `desarrollar`. Trampas: `conocimiento/prueba.md` §Tarea 2 y
`conocimiento/arquitectura.md` R6–R10.

## 1. Decisiones (las toma Jose, antes de implementar)
Se presentan con la skill `decidir`; la respuesta va a `datos/decisiones.md`.
| # | Ambigüedad | Opciones |
|---|---|---|
| D1 | "plan más reciente" | por `created_at` (+ desempate por `id`) · por `id` · por `expires_at` |
| D10 | Constancia de `coverage:resend` sin fecha vigente | **"vencida" sin fecha; "sin registro" solo si nunca contrató** (Jose: ajustar el comando y justificarlo en un comentario) |
| D9 | Zona del "hoy" del seeder | **zona del negocio** (Jose: "las horas deben coincidir"); antes usaba UTC y desde las 18:00 de CDMX corría las fechas un día |
| D2 | ~~`created_at` descartado por el seeder~~ | **no aplica (falso positivo):** `db:seed` corre sin protección de asignación masiva y guarda el dato. Decisión de Jose: no tocar la lógica del seeder; comentario explicativo |
| D3 | zona horaria del "final del día" | `config('app.timezone')` · zona del usuario (no existe en el modelo) |
| D4 | usuario sin planes | `expired` · `none` · 404 |
| D5 | `currentExpiration()` | fecha del plan más reciente siempre · solo si está activo · null si impago |
| D6 | ventana de `expiring_soon` | ≤ 7 días inclusive (hoy cuenta) · < 7 |
| D7 | plan más reciente impago pero hay uno anterior pagado vigente | no activo (regla literal) · activo |
| D8 | endpoint sin auth (IDOR) | documentar · agregar middleware (cambia el alcance) |

## 2. Implementación
- `CoverageService`: un solo punto que resuelve "el plan más reciente" y la comparación de
  fechas, usando `Carbon::today()` / `endOfDay()` según D3. Inyectable el reloj vía
  `Carbon::setTestNow()` en tests.
- `CoverageController::status`: `status` ∈ active | expiring_soon | expired (+ lo que diga
  D4) y `expires_at` `YYYY-MM-DD` o null. Si cambiás el formato sugerido, justificarlo.
- `CoverageBadge.vue`: los 5 estados; `fetch` con manejo de `!response.ok` y de error de red;
  `loading` verdadero hasta terminar (hoy se pone en false sin pedir nada); el botón
  "Renovar" en expired; fecha formateada sin corrimiento de zona (una fecha `YYYY-MM-DD`
  parseada con `new Date()` se interpreta en UTC y puede mostrarse un día antes).
- `CoverageTest.php`: con `Carbon::setTestNow()`: vence hoy (activo), venció ayer, a 7 y a 8
  días, 23:59:59 vs 00:00 del día siguiente, impago más reciente, sin planes, varios planes,
  endpoint (formato y 404 de usuario inexistente). Crear usuarios con `User::create`:
  `User` no usa `HasFactory` y la factory usa columnas que no existen (R8, ejecutado).

## 3. SOLUCION.md §Tarea 2
Cada decisión D1–D8 con: qué se eligió, alternativas y por qué. Es parte de la evaluación.

## Secuencia de commits propuesta a Jose (los commits los hace él)
1. `Coverage` (scopes, relación), `app/Repositories/*Coverage*`, binding — repositorio de coberturas (D1).
2. `CoverageStatus`, `CoverageSummary`, `config/app.php` (`business_timezone`) — piezas del dominio.
3. Tests de la Tarea 2 (`CoverageRepositoryTest`, `CoverageTest`) — en rojo hasta el 4, o unir 3 y 4.
4. `CoverageService`, `CoverageController` — la regla y el endpoint.
5. `resources/js/constants/coverage.js`, `CoverageBadge.vue` — el front.
6. `DemoSeeder` (comentario de D2 y fechas en la zona del negocio, D9), el test del seeder por hora y `SOLUCION.md` §Tarea 2.
7. `ResendCoverageNotice` (D10) con sus 3 tests.
