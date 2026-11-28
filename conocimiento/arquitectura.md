# Arquitectura de LexCore — análisis del sistema entregado

Fuente: repo de la prueba, commit `e3df609` (2026-11-26), leído completo el 2026-11-27.
Desde el 2026-11-27 el proyecto corre en Docker (PHP 8.4.28): lo marcado "ejecutado" se verificó
corriéndolo; el resto está leído. Al ejecutar algo nuevo, actualizá la etiqueta. Esto describe el sistema; las trampas de cada tarea están en
`conocimiento/tareas/`.

## 1. Qué es
SaaS legal en miniatura: usuarios que contratan **planes de cobertura** para monitorear
expedientes y **pagan** por el servicio. Backend Laravel 13 que expone una API JSON y un
componente Vue suelto que la consume. No hay panel ni páginas propias más allá de `welcome`.

## 2. Stack y versiones (CONFIRMED, `composer.lock` / `package.json`)
| Capa | Pieza | Versión |
|---|---|---|
| Lenguaje | PHP | `composer.json` pide `^8.3`; el lock exige **≥ 8.4.1** (16 paquetes, Symfony 8.1) |
| Framework | laravel/framework | 13.24.0 |
| Tests | phpunit/phpunit | 12.5.33 (no Pest, aunque `allow-plugins` lo menciona) |
| Estilo | laravel/pint | 1.30.5 — sin `pint.json`, usa el preset por defecto (laravel) |
| Dev | laravel/pail, laravel/pao, collision, mockery, faker | pao: UNKNOWN qué hace, no se usa en el código |
| Front | vite 8, laravel-vite-plugin 3, tailwindcss 4 | **Vue no está instalado** (ver §6) |

## 3. Infraestructura y entorno
- El repo original **no traía Docker, Sail ni CI** (CONFIRMED). Decisión de Jose: agregamos la
  receta al proyecto (`Dockerfile` php:8.4-cli + `docker-compose.yml`); es un cambio de setup y
  va en el PR. Atajo: `herramientas/lexcore.sh`.
- Todo es local y por archivos (`.env.example`): base **SQLite** (`database/database.sqlite`),
  sesión, caché y mantenimiento en `file`, correo a `log`, broadcast a `log`.
- **Cola:** `.env.example` fija `QUEUE_CONNECTION=sync`, así que en local los jobs corren en el
  momento, dentro del proceso. `config/queue.php` cae a `database` si la variable falta, y hay
  migración de la tabla `jobs`. Consecuencia: en local nunca se ve un job serializado; en un
  despliegue real con cola `database` o Redis sí, y ahí importa la compatibilidad (§7).
- Tests (`phpunit.xml`): SQLite `:memory:`, caché/sesión `array`, mail `array`, cola `sync`.
- `APP_TIMEZONE`: `config/app.php` fija `'timezone' => 'UTC'` sin leer env. Locale `en`.
- `.npmrc`: `ignore-scripts=true` y `audit=true` (endurecido contra scripts de instalación).
- Rutas de salud: `/up` (bootstrap). `bootstrap/app.php` renderiza errores como JSON para
  `api/*`: un `User` inexistente en `/api/users/{user}/coverage` da **404 JSON** por el route
  model binding, sin código extra.

## 4. Backend: capas y responsabilidades
```
routes/api.php ──► Controller (fino) ──► Service (lógica) ──► Model / DB
                                     ▲
       Job encolado ─────────────────┘   Comando artisan ──► Service
```
| Pieza | Qué hace | Estado |
|---|---|---|
| `DashboardController::revenue` | `{ total_cents }` desde `DashboardService` | completo, con bug SOP-114 |
| `CoverageController::status` | estatus de cobertura para el badge | TODO (Tarea 2) |
| `DashboardService::totalRevenue()` | neto del dashboard vía `IPaymentRepository` + `ExcludeCancelledStrategy` | **T1 resuelta** (antes `sumPayments` con `DB::table`) |
| `MonthlyStatementService::grossTotal(userId, ?YYYY-MM)` | bruto CONT-201 vía `IncludeCancelledStrategy`, filtrado por mes de `paid_at` | nuevo (T1) |
| `PaymentRepository` (`app/Repositories`) | consulta + estrategia + agregación; registrado en `AppServiceProvider` | nuevo (T1) |
| `CoverageService::isCoverageActive / currentExpiration` | regla de cobertura | TODO, devuelven `false` / `null` |
| `GenerateMonthlyStatementJob(userId, ?period)` | estado de cuenta para contabilidad (bruto, CONT-201) | usa `MonthlyStatementService`; compatible con jobs ya encolados |
| `coverage:resend {email}` | soporte: reimprime la constancia de cobertura | depende de los TODO |
| `AppServiceProvider` | vacío: los services se resuelven por autowiring | — |

**Convenciones que el código ya sigue** (base de `politicas/codigo.md`):
- Controllers finos que reciben el service por inyección en el método.
- Lógica de dominio en `app/Services`, sin interfaces ni repositorios: el nivel de
  abstracción del proyecto es "service concreto"; no agregar capas sin motivo.
- Montos en **centavos enteros** (`amount_cents`, `unsignedBigInteger`).
- Cancelación de pago = **soft delete** (`Payment` usa `SoftDeletes`; comentario del modelo).
- Respuestas JSON planas con claves en `snake_case`.
- Tests Feature con `RefreshDatabase` que crean datos con `Model::create`.

## 5. Datos
Migración única `2026_01_01_000001_create_core_tables` (CONFIRMED):
| Tabla | Columnas | Índices | Notas |
|---|---|---|---|
| `users` | id, name, email (unique), timestamps | email | **sin password ni remember_token** |
| `payments` | id, user_id FK, amount_cents, status (paid·pending·failed), paid_at, timestamps, deleted_at | (user_id, status) | `deleted_at` sin índice |
| `coverages` | id, user_id FK, plan_code, paid (bool), expires_at (**date**), timestamps | (user_id, expires_at) | "más reciente" por `created_at` no tiene índice |

Modelos: `User` (hasMany payments, coverages; extiende `Authenticatable` sin columnas de
auth), `Payment` (SoftDeletes, cast `paid_at` datetime), `Coverage` (cast `paid` bool,
`expires_at` date; `$fillable` sin `created_at`). Ni `Payment` ni `Coverage` tienen la
relación inversa `user()`.

Seeder `DemoSeeder` (fechas relativas a "hoy"): 4 usuarios. Pagos: Ana 50000, Luis 70000,
Carla 30000 **borrado** (cancelado) → neto 120000, bruto 150000. Coberturas frontera: Ana +3
meses, Luis vence hoy, Carla venció ayer, Pedro impago +5 días y pagado vencido hace 40
(el `created_at` de 70 días **sí** se guarda: `db:seed` corre sin la protección de `$fillable`).

## 6. Frontend
- `resources/js/app.js` está **vacío** y `vite.config.js` no registra el plugin de Vue.
  `package.json` **no tiene `vue` ni `@vitejs/plugin-vue`** (CONFIRMED). El componente
  `CoverageBadge.vue` no se monta en ningún lado ni puede compilarse tal como está.
- Coincide con el README: "el componente se evalúa por lectura de código, no necesitás montar
  el build". Se escribe bien, no se integra. Si se quisiera integrar, sería un cambio de setup
  (instalar Vue y el plugin) y va documentado; ASSUMPTION: no se pide.
- El componente usa **Options API** (`data`, `mounted`): seguir ese estilo, no pasar a
  `<script setup>` sin motivo. Hoy pone `loading = false` sin pedir nada (bug del esqueleto).
- Estilos: Tailwind 4 vía `@tailwindcss/vite`; la vista `welcome` solo carga assets si existe
  el manifest, por eso `ExampleTest` pasa sin build.

## 7. Riesgos transversales y deuda (no todo se arregla; todo se documenta)
| # | Hallazgo | Impacto | Tarea | Evidencia |
|---|---|---|---|---|
| R1 | `composer.json` `^8.3` vs lock ≥ 8.4.1 | setup roto con PHP 8.3 → **resuelto**: Docker PHP 8.4.28 | setup | CONFIRMED (ejecutado) |
| R2 | `DB::table` en `sumPayments` ignora SoftDeletes; el job reutiliza el método | dashboard infla ingresos; el arreglo ingenuo rompe CONT-201 | T1 | CONFIRMED (ejecutado: HTTP → 150000) |
| R3 | `DashboardTest` afirma 150000; el test del endpoint solo verifica estructura | la suite verde oculta el bug | T1 | CONFIRMED (ejecutado: suite en verde) |
| R4 | Job encolado con dependencia de un método compartido | renombrar o cambiar firma rompe jobs ya en cola | T1 | LIKELY (no hay cola real en local) |
| R5 | Dashboard sin filtro de periodo, el ticket habla de "el periodo" | total histórico vs corte contable | T1 | CONFIRMED por lectura; alcance a documentar |
| R6 | cast `date` a 00:00; zona UTC fija. (Que `$fillable` descartara `created_at` en el seeder era un **falso positivo**: `db:seed` corre sin protección; verificado 28/11) | "vence hoy" se lee vencido | T2 | CONFIRMED (el falso positivo, ejecutando) |
| R7 | API sin autenticación (no hay Sanctum ni middleware) | IDOR: cualquiera consulta la cobertura de cualquier id | T2 | CONFIRMED |
| R8 | `User` no usa `HasFactory` (`User::factory()` no existe) y `UserFactory` usa columnas que la tabla no tiene | en tests, crear usuarios con `User::create` | T2 | CONFIRMED (ejecutado: método indefinido; sin columna `email_verified_at`) |
| R9 | `coverage:resend` busca con `strtolower(email)` y `=` | en SQLite no encuentra emails guardados con mayúsculas | T2 | CONFIRMED por lectura |
| R10 | Vue no instalado; `app.js` vacío | el badge no corre; se evalúa por lectura | T2 | CONFIRMED |
| R11 | Sin CI ni Pint configurado | el estilo y la suite dependen de disciplina | todas | CONFIRMED |
| R12 | Sin relación `user()` en Payment/Coverage; sin índice en `deleted_at` | menor; relevante a escala (T3) | T3 | CONFIRMED |

## 8. Cómo usar este documento
- Antes de cambiar código: ubicá la pieza en §4 y respetá las convenciones de §4 y
  `politicas/codigo.md`.
- Antes de tocar una función compartida: buscá todos sus consumidores (`grep -rn`); hoy
  `sumPayments` tiene dos (controller y job) y `CoverageService` dos (controller y comando).
- Si un hallazgo cambia al ejecutarlo, actualizá la etiqueta y la fila de §7.
