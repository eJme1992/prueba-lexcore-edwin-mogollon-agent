# Tarea 3 · Plan de implementación del aviso de vencimiento

> [!INFO] 📌 Resumen ejecutivo
> | Tema | Resumen |
> |---|---|
> | **Qué se construye** | Un proceso nocturno que avisa por correo a los clientes cuya cobertura vence en los próximos 7 días, preparado para 50.000 usuarios hoy y 500.000 mañana. |
> | **Decisión de Jose** | **Opción C con el filtro de B**: la base devuelve solo los IDs de los candidatos, paginados con `chunkById(500)`; un job por ID valida y envía. Ver [Análisis de la tarea → Tarea 3](confluence:Análisis de la tarea). |
> | **Por qué** | Separa la identificación de los destinatarios del envío, aísla los fallos (se reintenta solo el usuario que falló) y escala sumando workers, con lo que Laravel ya trae. |
> | **Sobre lo que ya existe** | Reutiliza la regla de la Tarea 2 (`CoverageService`, `CoverageStatus`, zona del negocio) y el patrón repositorio + interfaz + inyección de la Tarea 1. |
> | **Estado** | {{estado:PENDIENTE}} **Plan, no implementado.** El alcance acordado es documentar; la implementación se hace solo si Jose lo pide. |

{{toc}}

> [!WARNING] 🤖 Cómo ejecutar este plan (persona o modelo de IA)
> 1. Seguí las fases **en orden** (sección 13). No saltees la de tests: cada fase empieza con sus tests en rojo.
> 2. **No tomes decisiones de arquitectura.** Todas están cerradas en la sección 1. Si algo del código real no coincide con lo que dice este plan, **pará y preguntá** a Jose antes de improvisar.
> 3. Nunca `composer update` ni `composer require`: el `composer.lock` no se toca (política del proyecto). Por eso Redis se usa con la extensión `phpredis` y no se instala Horizon.
> 4. No cambies la regla de cobertura de la Tarea 2. Los únicos cambios permitidos en `CoverageService` son los de la sección 4.4.
> 5. Comentarios del código **sin tildes** (estilo del proyecto); textos que lee el cliente **con tildes**.
> 6. Sin literales repetidos: estados, métricas y nombres de cola viven en un enum o en configuración.
> 7. Al cerrar cada fase: suite completa en verde y `vendor/bin/pint --test` en verde. Los commits los hace Jose.

**Cómo leer los diagramas:** verde = **nuevo** · azul = **se modifica o se reutiliza** · amarillo = infraestructura de colas · gris = sin cambios.

## 1. Decisiones cerradas {#decisiones}

| # | Decisión | Quién | Por qué |
|---|---|---|---|
| T3-1 | **Opción C con el filtro en la base de B** | Jose | separación de responsabilidades y aislamiento de fallos; usa la cola de Laravel en lugar de construir mecanismos distribuidos |
| T3-2 | La consulta trae **solo IDs**, en bloques de 500 con `chunkById`, sin hidratar modelos | Jose | traer el usuario completo es memoria y transferencia que no se usan |
| T3-3 | **Un job por usuario** que recibe **solo el ID**; el job busca sus datos, revalida y envía | Jose | cada fallo se reintenta solo; el job decide con datos frescos |
| T3-4 | Cola **compartida** consumida por workers de cualquier servidor | Jose | escalar = sumar servidores o workers, sin tocar la lógica |
| T3-5 | El proceso **corre cada noche** y **avisa todos los días** a quienes están en la ventana de 7 días | Jose ("tal como lo establece el enunciado"; confirmado: "se avisa todos los días") | lectura literal del enunciado: un cliente en la ventana recibe un aviso por noche, como máximo **uno por noche** |
| T3-6 | La consulta es un **superconjunto barato** (algún plan pagado que vence en la ventana); la regla exacta la confirma `CoverageService::summarize()` en el job | IA, aceptada | la regla vive en un solo lugar; B y D la copiaban en SQL |
| T3-7 | Idempotencia con tabla `coverage_notices`, clave única `(user_id, expires_at, notice_date)` + lock atómico por usuario y noche + `ShouldBeUnique` | IA, sobre T3-5 | un reintento o una segunda corrida en la misma noche no duplican el correo |
| T3-8 | Redis para cola, caché, locks, rate limit y métricas; **MySQL 8.4** como base compartida | IA (técnica) | varios servidores necesitan estado compartido; SQLite es un archivo local y no se comparte |
| T3-9 | Límite de envíos **global** con `RateLimitedWithRedis` | IA (técnica) | más workers no deben significar más rechazos del proveedor |
| T3-10 | Semántica **al menos una vez** | IA (técnica) | con un proveedor externo no existe "exactamente una vez": si el proceso muere entre el envío y el registro, ese usuario puede recibir un segundo correo. Se acota a los jobs en vuelo |
| T3-11 | Horario: **03:00 Hora del Centro** | IA (técnica, configurable) | México no tiene horario de verano desde 2022, así que no hay horas que se repitan o se salteen |

> [!NOTE] 🔁 Si negocio quisiera un solo aviso por vencimiento
> Cambia una sola cosa: la clave única pasa a `(user_id, expires_at)` y el job consulta sin `notice_date`. El resto del plan no cambia.

## 2. Arquitectura

![Flujo del aviso nocturno](diagramas/t3-plan-flujo.png)

| Paso | Componente | Responsabilidad |
|---|---|---|
| 1 | Scheduler | dispara el comando a las 03:00 de la zona del negocio, **en un solo servidor** y sin superponerse |
| 2 | `coverage:notify-expiring` | calcula la ventana, recorre los IDs candidatos en bloques de 500 y **solo despacha jobs** |
| 3 | `ICoverageRepository::chunkCandidateUserIds()` | la consulta de IDs, con `chunkById` y sin hidratar modelos |
| 4 | Cola `notifications` en Redis | reparte los jobs entre todos los workers de todos los servidores |
| 5 | `SendExpiryEmailJob` | busca al usuario, **revalida** con `CoverageService`, toma el lock, verifica que no se haya avisado esta noche, envía y registra |
| 6 | `coverage_notices` | registro de avisos enviados (idempotencia y auditoría) |
| 7 | Métricas y alertas | conteos por noche, heartbeat, `queue:monitor` y verificación de cierre a las 07:00 |

## 3. Archivos

| | Archivo | Tipo | Responsabilidad |
|---|---|---|---|
| 🟢 | `config/coverage.php` | nuevo | toda la configuración del aviso (cola, tamaño de bloque, límite, horario, alertas) |
| 🟢 | `database/migrations/2026_12_01_000001_create_coverage_notices_table.php` | nuevo | tabla de avisos con la clave única |
| 🟢 | `app/Models/CoverageNotice.php` | nuevo | modelo de la tabla de avisos |
| 🟢 | `app/Repositories/ICoverageNoticeRepository.php` | nuevo | contrato: ¿ya se avisó? / registrar aviso |
| 🟢 | `app/Repositories/CoverageNoticeRepository.php` | nuevo | implementación con Eloquent |
| 🔵 | `app/Repositories/ICoverageRepository.php` | se amplía | método `chunkCandidateUserIds()` |
| 🔵 | `app/Repositories/CoverageRepository.php` | se amplía | implementación del método |
| 🔵 | `app/Models/Coverage.php` | se amplía | scopes `paid()` y `expiringBetween()` |
| 🔵 | `app/Services/CoverageService.php` | cambio mínimo | `today()` pasa a público y se agrega `expiringSoonWindow()` |
| 🟢 | `app/Enums/CoverageNoticeMetric.php` | nuevo | nombres de las métricas (sin literales sueltos) |
| 🟢 | `app/Services/CoverageNoticeMetrics.php` | nuevo | incrementa y lee las métricas por noche |
| 🟢 | `app/Mail/CoverageExpiringMail.php` | nuevo | el correo |
| 🟢 | `resources/views/mail/coverage-expiring.blade.php` | nuevo | plantilla Markdown del correo |
| 🟢 | `app/Jobs/SendExpiryEmailJob.php` | nuevo | validar y enviar el aviso de **un** usuario |
| 🟢 | `app/Console/Commands/NotifyExpiringCoverages.php` | nuevo | `coverage:notify-expiring`: identificar y despachar |
| 🟢 | `app/Console/Commands/CoverageNoticesReport.php` | nuevo | `coverage:notices-report`: métricas de una noche y alerta de cierre |
| 🔵 | `routes/console.php` | se amplía | programación del comando, del monitor de cola y del reporte |
| 🔵 | `app/Providers/AppServiceProvider.php` | se amplía | binding del repositorio nuevo, limitador `coverage-notices`, listener de `QueueBusy` |
| 🔵 | `Dockerfile` | se amplía | extensiones `pdo_mysql`, `pcntl` y `redis` |
| 🔵 | `docker-compose.yml` | se amplía | servicios `mysql`, `redis`, `worker`, `scheduler` y `mailpit` en el perfil `colas` |
| 🔵 | `.env.example` | se amplía | bloque comentado con las variables del aviso |
| 🟢 | `deploy/supervisor/coverage-notices-worker.conf` | nuevo | workers en producción |
| 🟢 | `database/seeders/CoverageLoadSeeder.php` | nuevo | datos de carga para 50.000 y 500.000 usuarios |
| 🟢 | `tests/Feature/CoverageNotices/*.php` | nuevos | tests (sección 11) |
| 🔵 | `phpunit.xml` | se amplía | grupo `integration` excluido por defecto |
| 🔵 | `SOLUCION.md` | se amplía | si se implementa: sección con lo hecho y cómo operarlo |

## 4. Especificación de cada archivo {#especificacion}

### 4.1 `config/coverage.php`

```php
<?php

return [
    // Aviso nocturno de vencimiento (Tarea 3). Ver plan de implementacion en Confluence.
    'notices' => [
        'queue' => env('COVERAGE_NOTICES_QUEUE', 'notifications'),
        'chunk_size' => (int) env('COVERAGE_NOTICES_CHUNK', 500),
        'rate_per_second' => (int) env('COVERAGE_NOTICES_RATE', 10),
        'schedule_at' => env('COVERAGE_NOTICES_AT', '03:00'),
        'retry_hours' => (int) env('COVERAGE_NOTICES_RETRY_HOURS', 6),
        'heartbeat_url' => env('COVERAGE_NOTICES_HEARTBEAT_URL'),
        'alert_channel' => env('COVERAGE_NOTICES_ALERT_CHANNEL', 'stack'),
        'failed_alert_threshold' => (int) env('COVERAGE_NOTICES_FAILED_ALERT', 50),
        'queue_busy_max' => (int) env('COVERAGE_NOTICES_QUEUE_MAX', 100000),
        'metrics_ttl_days' => (int) env('COVERAGE_NOTICES_METRICS_DAYS', 30),
    ],
];
```

**Cómo elegir `rate_per_second`:** es el límite que acepte el proveedor de correo contratado. Con 10 por segundo, 50.000 avisos tardan unos 83 minutos. La ventana nocturna de 03:00 a 07:00 permite hasta 144.000 avisos a ese ritmo. Si los candidatos superan eso, se sube el límite con el proveedor; no se agregan workers.

### 4.2 Migración `create_coverage_notices_table`

| Columna | Tipo | Notas |
|---|---|---|
| `id` | `id()` | |
| `user_id` | `foreignId()->constrained()->cascadeOnDelete()` | |
| `expires_at` | `date` | vencimiento avisado |
| `notice_date` | `date` | noche del aviso, en la zona del negocio |
| `sent_at` | `timestamp` | momento del envío |
| timestamps | `timestamps()` | |

Índices: `unique(['user_id', 'expires_at', 'notice_date'], 'coverage_notices_unique_notice')` y `index('notice_date')` (reporte y limpieza). `down()` hace `dropIfExists`.

### 4.3 Modelo y repositorio de avisos

- `CoverageNotice`: `$fillable = ['user_id', 'expires_at', 'notice_date', 'sent_at']`; casts `expires_at` y `notice_date` a `date`, `sent_at` a `datetime`.
- `ICoverageNoticeRepository` (prefijo `I`, convención del proyecto):
  - `wasSent(int $userId, string $expiresAt, string $noticeDate): bool`
  - `record(int $userId, string $expiresAt, string $noticeDate): void`
- `CoverageNoticeRepository`: `wasSent` con `exists()`; `record` con `CoverageNotice::query()->insertOrIgnore([...])` (si la fila ya existe, no falla: la clave única la protege). Fechas en `YYYY-MM-DD`; `sent_at = now()`.
- Binding en `AppServiceProvider::register()`, igual que los otros dos repositorios.

### 4.4 Cambios en la regla existente (Tarea 2)

`CoverageService` — **solo esto:**
1. `today()` pasa de `private` a `public` (la usa el job para la fecha del aviso). Docblock: "Hoy, a medianoche, en la zona horaria del negocio (D3)".
2. Método nuevo, debajo de `currentExpiration()`:

```php
/**
 * Ventana de "por vencer" (D6): de hoy a hoy + EXPIRING_SOON_DAYS, inclusive,
 * en la zona del negocio. La usa el aviso nocturno para elegir candidatos.
 *
 * @return array{from: string, to: string} Fechas YYYY-MM-DD.
 */
public function expiringSoonWindow(): array
{
    $today = $this->today();

    return [
        'from' => $today->toDateString(),
        'to' => $today->addDays(self::EXPIRING_SOON_DAYS)->toDateString(),
    ];
}
```

`Coverage` — scopes nuevos:

```php
public function scopePaid(Builder $query): Builder
{
    return $query->where('paid', true);
}

/** Planes que vencen entre dos fechas YYYY-MM-DD, inclusive. */
public function scopeExpiringBetween(Builder $query, string $from, string $to): Builder
{
    return $query->whereBetween('expires_at', [$from, $to]);
}
```

`ICoverageRepository` / `CoverageRepository` — método nuevo:

```php
/**
 * Recorre en bloques los IDs de los usuarios con al menos un plan pagado que
 * vence entre $from y $to. Es un superconjunto: la regla exacta (plan mas
 * reciente, D7) la confirma CoverageService en cada job.
 *
 * @param  callable(array<int, int>): void  $callback
 */
public function chunkCandidateUserIds(string $from, string $to, int $size, callable $callback): void
{
    User::query()
        ->select('id')
        ->whereHas('coverages', fn (Builder $q) => $q->paid()->expiringBetween($from, $to))
        ->toBase() // sin hidratar modelos: solo se necesitan los IDs
        ->chunkById($size, fn (Collection $rows) => $callback($rows->pluck('id')->map(fn ($id) => (int) $id)->all()));
}
```

`User::coverages()` ya existe. `whereHas` genera un `EXISTS`, así que un usuario con dos planes en la ventana aparece **una sola vez**. `toBase()` devuelve filas planas en lugar de modelos.

### 4.5 Métricas

`CoverageNoticeMetric` (enum string): `Candidates = 'candidates'`, `Sent = 'sent'`, `SkippedNotEligible = 'skipped_not_eligible'`, `SkippedAlreadySent = 'skipped_already_sent'`, `SkippedMissingUser = 'skipped_missing_user'`, `FailedPermanent = 'failed_permanent'`, `Failed = 'failed'`.

`CoverageNoticeMetrics`:
- `increment(CoverageNoticeMetric $metric, string $noticeDate, int $by = 1): void` → clave `coverage-notices:{fecha}:{metrica}`. Primero `Cache::add($clave, 0, now()->plus(days: ttl))` y después `Cache::increment($clave, $by)`: es atómico en Redis y funciona con el store `array` en los tests.
- `snapshot(string $noticeDate): array<string, int>` → un valor por cada caso del enum (0 si no existe).

### 4.6 El correo

- `CoverageExpiringMail extends Mailable` (**sin** `ShouldQueue`: ya corre dentro del job). Constructor `public function __construct(public readonly string $name, public readonly string $expiresAt)`.
- Asunto: `Tu cobertura de LexCore vence el {fecha}`. Fecha: `CarbonImmutable::parse($expiresAt)->locale('es')->isoFormat('D [de] MMMM [de] YYYY')` → "3 de diciembre de 2026".
- Plantilla `mail.coverage-expiring` (Markdown). Texto inicial, **editable por negocio**:

> Hola {nombre}: tu cobertura de monitoreo de expedientes vence el {fecha}. Renuévala antes de esa fecha para no perder el seguimiento de tus asuntos.

### 4.7 `SendExpiryEmailJob`

```php
#[MaxExceptions(3)]
#[Backoff([60, 300, 900])]
#[Timeout(30)]
#[UniqueFor(72000)] // 20 h: cubre la noche y se libera antes de la siguiente corrida
class SendExpiryEmailJob implements ShouldQueue, ShouldBeUnique
{
    use Queueable;

    public function __construct(public readonly int $userId)
    {
        $this->onQueue(config('coverage.notices.queue'));
    }

    public function uniqueId(): string { return (string) $this->userId; }

    public function retryUntil(): DateTimeInterface
    {
        return now()->plus(hours: config('coverage.notices.retry_hours'));
    }

    public function middleware(): array
    {
        return [
            new RateLimitedWithRedis('coverage-notices'),
            (new ThrottlesExceptionsWithRedis(10, 5 * 60))->by('coverage-notices-provider'),
        ];
    }
}
```

Attributes de Laravel 13 verificados en `vendor/laravel/framework/src/Illuminate/Queue/Attributes/`: `MaxExceptions`, `Backoff`, `Timeout`, `UniqueFor`. **No existe `RetryFor` en la versión instalada (13.24)**: por eso `retryUntil()` es un método. Se usa `retryUntil` y no `Tries` porque cada vez que el limitador devuelve el job a la cola suma un intento; con `Tries` un job sano podría fallar solo por esperar turno. `MaxExceptions(3)` corta los errores reales.

**`handle(CoverageService $coverage, ICoverageNoticeRepository $notices, CoverageNoticeMetrics $metrics)`**, paso a paso:

1. `$noticeDate = $coverage->today()->toDateString()`.
2. `$user = User::find($this->userId)`. Si es `null`: métrica `SkippedMissingUser` y `return`.
3. `$summary = $coverage->summarize($user)`. Si `$summary->status !== CoverageStatus::ExpiringSoon`: métrica `SkippedNotEligible` y `return` (renovó, último plan impago, ya venció).
4. Si `filter_var($user->email, FILTER_VALIDATE_EMAIL) === false`: métrica `FailedPermanent`, `$this->fail(new InvalidArgumentException("Email invalido para el usuario {$user->id}"))` y `return`.
5. `$lock = Cache::lock("coverage-notice:{$user->id}:{$noticeDate}", 60)`. Si `! $lock->get()`: `$this->release(30)` y `return` (otro worker está avisando a este usuario).
6. Dentro de `try { … } finally { $lock->release(); }`:
   1. Si `$notices->wasSent($user->id, $summary->expiresAt, $noticeDate)`: métrica `SkippedAlreadySent` y `return`.
   2. `Mail::to($user->email)->send(new CoverageExpiringMail($user->name, $summary->expiresAt))`.
   3. `$notices->record($user->id, $summary->expiresAt, $noticeDate)`.
   4. Métrica `Sent`.
7. Errores del envío (`catch` alrededor del paso 6.2):
   - `Symfony\Component\Mailer\Exception\UnexpectedResponseException` con `getCode()` entre 500 y 599 (rechazo permanente SMTP): métrica `FailedPermanent` y `$this->fail($e)`. **No se reintenta.**
   - Cualquier otro error (código 4xx, caída de conexión, timeout): se relanza. Laravel reintenta con el backoff y `ThrottlesExceptionsWithRedis` frena a todos los workers si el proveedor está caído.

`failed(?Throwable $e)`: métrica `Failed` y `Log::channel(config('coverage.notices.alert_channel'))->error('Aviso de vencimiento fallido', ['user_id' => $this->userId, 'error' => $e?->getMessage()])`.

### 4.8 `coverage:notify-expiring`

- Firma: `coverage:notify-expiring {--dry-run : Cuenta los candidatos sin despachar jobs}`.
- `handle(CoverageService $coverage, ICoverageRepository $coverages, CoverageNoticeMetrics $metrics): int`:
  1. `['from' => $from, 'to' => $to] = $coverage->expiringSoonWindow()` y `$noticeDate = $from`.
  2. `$coverages->chunkCandidateUserIds($from, $to, config('coverage.notices.chunk_size'), function (array $ids) use (…) { … })`: suma `count($ids)`; si no es `--dry-run`, `SendExpiryEmailJob::dispatch($id)` por cada ID.
  3. Sin `--dry-run`: métrica `Candidates` con el total.
  4. Salida: `Ventana {from} a {to}: {n} candidatos[, {n} jobs despachados]. Memoria pico: {MB} MB.` (`memory_get_peak_usage(true)`), y un `Log::info` con los mismos datos.
  5. Devuelve `self::SUCCESS`.
- Correrlo dos veces en la misma noche es seguro: `ShouldBeUnique` descarta los jobs de usuarios que todavía están en cola, y el registro de avisos descarta los ya enviados.

### 4.9 `coverage:notices-report`

- Firma: `coverage:notices-report {date? : YYYY-MM-DD, por defecto hoy en la zona del negocio} {--alert : Avisa si la noche no cerró bien}`.
- Imprime una tabla con `CoverageNoticeMetrics::snapshot()`.
- Con `--alert`, escribe `critical` en el canal de alertas si: `Candidates` es 0 o no existe (el proceso no corrió); enviados + omitidos + fallidos < candidatos (la cola no terminó); o fallidos ≥ `failed_alert_threshold`.

### 4.10 Scheduler y proveedor de servicios

`routes/console.php`:

```php
$notices = config('coverage.notices');

Schedule::command('coverage:notify-expiring')
    ->dailyAt($notices['schedule_at'])
    ->timezone(config('app.business_timezone'))
    ->withoutOverlapping(120)
    ->onOneServer()
    ->pingOnSuccessIf(filled($notices['heartbeat_url']), (string) $notices['heartbeat_url'])
    ->onFailure(fn () => Log::channel($notices['alert_channel'])->critical('coverage:notify-expiring fallo'));

Schedule::command('queue:monitor', ["redis:{$notices['queue']}", '--max' => $notices['queue_busy_max']])
    ->everyFiveMinutes()
    ->onOneServer();

Schedule::command('coverage:notices-report', ['--alert'])
    ->dailyAt('07:00')
    ->timezone(config('app.business_timezone'))
    ->onOneServer();
```

`AppServiceProvider::boot()`:
- `RateLimiter::for('coverage-notices', fn () => Limit::perSecond(config('coverage.notices.rate_per_second')))`.
- `Event::listen(QueueBusy::class, fn (QueueBusy $e) => Log::channel(config('coverage.notices.alert_channel'))->critical('Cola ocupada', ['queue' => $e->queue, 'size' => $e->size]))`.

## 5. Infraestructura {#infraestructura}

![Infraestructura](diagramas/t3-plan-infra.png)

### 5.1 Dockerfile

Agregar **después** del `apt-get` existente, en un solo `RUN`:

```dockerfile
# Aviso nocturno (Tarea 3): MySQL compartido, workers con señales (pcntl) y Redis con phpredis
# (extension de PHP: no modifica composer.lock).
RUN apt-get update \
 && apt-get install -y --no-install-recommends $PHPIZE_DEPS \
 && docker-php-ext-install pdo_mysql pcntl \
 && pecl install redis \
 && docker-php-ext-enable redis \
 && apt-get purge -y --auto-remove $PHPIZE_DEPS \
 && rm -rf /var/lib/apt/lists/* /tmp/pear
```

Verificación: `docker compose run --rm app php -m | grep -E "pdo_mysql|pcntl|redis"` muestra los tres. Anotar en el PR la versión de `php --ri redis`.

### 5.2 docker-compose.yml

Los servicios nuevos van en el **perfil `colas`**: `docker compose run --rm app php artisan test` sigue funcionando igual, con SQLite y sin levantar nada más.

```yaml
x-colas-env: &colas-env
  DB_CONNECTION: mysql
  DB_HOST: mysql
  DB_PORT: 3306
  DB_DATABASE: lexcore
  DB_USERNAME: lexcore
  DB_PASSWORD: lexcore
  REDIS_HOST: redis
  QUEUE_CONNECTION: redis
  CACHE_STORE: redis
  MAIL_MAILER: smtp
  MAIL_HOST: mailpit
  MAIL_PORT: 1025

services:
  app: { … sin cambios … }

  mysql:
    image: mysql:8.4
    profiles: [colas]
    environment:
      MYSQL_DATABASE: lexcore
      MYSQL_USER: lexcore
      MYSQL_PASSWORD: lexcore
      MYSQL_ROOT_PASSWORD: root
    volumes: [mysql-data:/var/lib/mysql]
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "127.0.0.1", "-plexcore", "-ulexcore"]
      interval: 5s
      retries: 20

  redis:
    image: redis:7.4-alpine
    profiles: [colas]
    healthcheck: { test: ["CMD", "redis-cli", "ping"], interval: 5s, retries: 20 }

  mailpit:
    image: axllent/mailpit
    profiles: [colas]
    ports: ["8025:8025"]   # bandeja web: http://localhost:8025

  worker:
    image: lexcore-php84
    profiles: [colas]
    volumes: [.:/app]
    environment: *colas-env
    command: php artisan queue:work redis --queue=notifications --sleep=1 --timeout=30 --max-time=3600 --memory=128
    depends_on: { mysql: { condition: service_healthy }, redis: { condition: service_healthy } }

  app-colas:               # para correr comandos contra MySQL y Redis
    image: lexcore-php84
    profiles: [colas]
    volumes: [.:/app]
    environment: *colas-env
    command: sleep infinity
    depends_on: { mysql: { condition: service_healthy }, redis: { condition: service_healthy } }

  scheduler:
    image: lexcore-php84
    profiles: [colas]
    volumes: [.:/app]
    environment: *colas-env
    command: php artisan schedule:work
    depends_on: { mysql: { condition: service_healthy }, redis: { condition: service_healthy } }

volumes:
  mysql-data:
```

Los comandos contra este entorno se corren con el servicio `app-colas`, que comparte el bloque `environment` con `worker` y `scheduler` para no repetir variables.

### 5.3 Variables de entorno

Las variables del perfil `colas` llegan por `environment` del compose: el `.env` de desarrollo no cambia. En `.env.example` se agrega un bloque **comentado** que documenta las claves `COVERAGE_NOTICES_*` de la sección 4.1 y las de producción (`DB_*` de MySQL, `REDIS_*`, `QUEUE_CONNECTION=redis`, `CACHE_STORE=redis`, `MAIL_*` del proveedor, `REDIS_QUEUE_RETRY_AFTER=90`).

**Regla de tiempos:** `--timeout` del worker (30) < `#[Timeout]` del job (30) ≤ `retry_after` de la conexión (90). Si un job tarda más que `retry_after`, otro worker lo toma y el correo puede duplicarse.

### 5.4 Producción: Supervisor y cron

`deploy/supervisor/coverage-notices-worker.conf`:

```ini
[program:coverage-notices-worker]
process_name=%(program_name)s_%(process_num)02d
command=php /var/www/lexcore/artisan queue:work redis --queue=notifications --sleep=1 --timeout=30 --max-time=3600 --memory=128
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=www-data
numprocs=4
redirect_stderr=true
stdout_logfile=/var/www/lexcore/storage/logs/coverage-notices-worker.log
stopwaitsecs=60
```

Cron en **cada** servidor: `* * * * * cd /var/www/lexcore && php artisan schedule:run >> /dev/null 2>&1`. `onOneServer()` garantiza que el comando corra en uno solo. En cada despliegue: `php artisan queue:restart`.

## 6. Consultas, índices y paginación {#consultas}

SQL esperado por bloque (MySQL; `?` = fechas de la ventana y último ID del bloque anterior):

```sql
select id from users
where exists (
  select * from coverages
  where users.id = coverages.user_id and paid = 1 and expires_at between ? and ?
)
and id > ?
order by id asc
limit 500;
```

| Pieza | Índice | Estado |
|---|---|---|
| Paginación por `users.id` | clave primaria | ya existe |
| `EXISTS` por usuario y fecha | `coverages (user_id, expires_at)` | **ya existe** en la migración original |
| Búsqueda de aviso enviado | `coverage_notices_unique_notice` | nuevo (4.2) |

- `chunkById` pagina con `id > último`, no con `OFFSET`: cada bloque cuesta lo mismo aunque haya 500.000 usuarios.
- Verificación obligatoria: `EXPLAIN` de la consulta en MySQL con 500.000 usuarios. **No puede aparecer `type: ALL` sobre `coverages`.** Si aparece, parar y avisar antes de crear índices nuevos.
- No se usa `OFFSET`, ni `User::all()`, ni `get()` sin paginar.

## 7. Procesamiento distribuido {#distribuido}

| Riesgo | Mecanismo | Dónde |
|---|---|---|
| Dos servidores lanzan el comando a la vez | `onOneServer()` (lock atómico en Redis) | scheduler |
| Una corrida larga se superpone con la siguiente | `withoutOverlapping(120)` | scheduler |
| Dos workers toman el mismo job | la cola Redis de Laravel reserva cada job de forma atómica | Laravel |
| El mismo usuario encolado dos veces | `ShouldBeUnique` con `uniqueId = userId` | job |
| Dos jobs del mismo usuario procesándose a la vez | `Cache::lock("coverage-notice:{user}:{fecha}")` | job, paso 5 |
| Correo ya enviado esa noche | `wasSent()` + clave única en la base | job, paso 6 |
| El proveedor rechaza por exceso | `RateLimitedWithRedis`, límite **global** | job |
| El proveedor está caído | `ThrottlesExceptionsWithRedis`: tras 10 errores frena 5 minutos a todos | job |

**Cuántos workers:** workers ≈ límite por segundo × segundos que tarda un envío. Con 10 por segundo y 0,5 s por envío alcanzan 5; se dejan 4 por servidor en 2 servidores (8) para tener margen y tolerar la caída de uno. Más workers no aceleran el proceso: el techo lo pone el proveedor.

## 8. Reintentos y recuperación ante fallos {#fallos}

| Escenario | Qué pasa | Acción manual |
|---|---|---|
| Error temporal del proveedor (4xx, timeout, conexión) | reintento a los 60 s, 5 min y 15 min, hasta 3 excepciones o 6 h | ninguna |
| Proveedor caído | `ThrottlesExceptions` frena a todos 5 min; los jobs esperan | revisar el proveedor si la alerta de cierre dispara |
| Rechazo permanente (5xx) o email inválido | `fail()` sin reintento → `failed_jobs` + métrica | corregir el email y `php artisan queue:retry --queue=notifications` |
| Muere un worker a mitad de un job | a los 90 s (`retry_after`) otro worker lo toma; el registro evita repetir si ya se había registrado | ninguna |
| Muere el comando a mitad del recorrido | se vuelve a correr `coverage:notify-expiring`: los ya encolados y los ya avisados se descartan solos | correrlo a mano |
| Redis se reinicia y pierde la cola | volver a correr el comando (mismo motivo) | correrlo a mano |
| El proceso no corrió | alerta del heartbeat y del reporte de las 07:00 | correrlo a mano |
| Usuario renovó entre la consulta y el envío | el job revalida y lo omite | ninguna |

Limpieza: programar `queue:prune-failed --hours=720` (30 días) y borrar filas de `coverage_notices` de más de 180 días si negocio no pide conservarlas más.

## 9. Observabilidad y alertas {#observabilidad}

| Señal | Cómo | Alerta |
|---|---|---|
| ¿Corrió esta noche? | `pingOnSuccessIf()` a un monitor externo (Healthchecks.io, Better Stack, etc.) | el monitor avisa si no recibe el ping |
| ¿Terminó? | `coverage:notices-report --alert` a las 07:00 | `critical` si quedan avisos sin procesar |
| ¿Cuántos fallaron? | métricas `failed` y `failed_permanent` | `critical` si superan `failed_alert_threshold` |
| ¿La cola se atasca? | `queue:monitor` cada 5 min | evento `QueueBusy` → `critical` |
| Detalle por usuario | `failed_jobs` y log del job | — |
| Rendimiento | salida del comando (candidatos, memoria pico) en el log | — |

El canal `alert_channel` es `stack` por defecto y `slack` en producción (la configuración de Slack ya viene en `config/logging.php`).

## 10. Seguridad y datos personales

- El job recibe solo el ID: en Redis no quedan nombres ni emails.
- Los logs registran `user_id`, nunca el email (LFPDPPP).
- `coverage_notices` guarda solo IDs y fechas.

## 11. Pruebas {#pruebas}

Todas con PHPUnit, en `tests/Feature/CoverageNotices/`, con el reloj fijo en la Hora del Centro (`travelTo`), como en `CoverageTest`.

### 11.1 Unitarias y de feature (SQLite, `Queue::fake`, `Mail::fake`)

| Test | Qué verifica |
|---|---|
| `CandidateUserIdsTest` | entran los que vencen hoy y en 7 días; quedan fuera los de 8 días y los vencidos ayer; los impagos no entran; un usuario con dos planes en la ventana sale una vez; con 3 candidatos y bloque de 2 hay 2 llamadas; el callback recibe enteros |
| `ExpiringSoonWindowTest` | a las 23:30 de CDMX la ventana empieza en la fecha de México, no en la de UTC; `to` = `from` + 7 |
| `NotifyExpiringCoveragesTest` | un job por candidato en la cola `notifications`; ninguno para los no candidatos; `--dry-run` no despacha nada; métrica `candidates` |
| `SendExpiryEmailJobTest` | envía si está por vencer (destinatario y fecha en el asunto); omite si renovó, si el último plan está impago (D7) o si el usuario no existe; no envía dos veces la misma noche; **sí envía la noche siguiente** (T3-5); email inválido → `assertFailed` sin correo; error 550 → `assertFailed`; error 421 o de conexión → la excepción sube y no se registra aviso; `uniqueId()` = ID; `middleware()` contiene `RateLimitedWithRedis` y `ThrottlesExceptionsWithRedis`; `failed()` suma la métrica |
| `CoverageExpiringMailTest` | asunto y cuerpo con "3 de diciembre de 2026" |
| `CoverageNoticeMetricsTest` | incrementa y lee por noche; `snapshot()` trae todas las métricas en 0 al empezar |
| `CoverageNoticesReportTest` | con `--alert`: `critical` si no hubo candidatos, si la noche no cerró o si los fallidos superan el umbral |
| `CoverageNoticesScheduleTest` | el evento existe, a las 03:00, zona del negocio, `onOneServer` y `withoutOverlapping` (inspeccionando `app(Schedule::class)->events()`) |

Para simular errores del proveedor se reemplaza el mailer con un transport de prueba que lanza `UnexpectedResponseException` con el código deseado.

### 11.2 Integración (grupo `integration`, perfil `colas`: MySQL, Redis y Mailpit)

1. Base con 1.000 usuarios del `CoverageLoadSeeder` → `coverage:notify-expiring` → workers hasta vaciar la cola → la cantidad de correos en Mailpit (API `GET http://mailpit:8025/api/v1/messages`) y las filas de `coverage_notices` son iguales a los usuarios en `expiring_soon` según `CoverageService`.
2. `EXPLAIN` de la consulta de candidatos: sin `type: ALL` en `coverages`.

### 11.3 Concurrencia (grupo `integration`)

1. **Comando duplicado:** dos `coverage:notify-expiring` en paralelo con 4 workers → un aviso por usuario.
2. **Worker que muere:** `docker compose kill` de un worker a mitad del proceso → al terminar, ningún usuario elegible sin aviso; duplicados como máximo iguales a los jobs que ese worker tenía en vuelo (T3-10). Se documenta el número observado.
3. **Rate limit:** `COVERAGE_NOTICES_RATE=5` con 100 candidatos → el vaciado tarda al menos 20 s.

### 11.4 Rendimiento (manual, perfil `colas`)

`CoverageLoadSeeder`: lee `LOAD_USERS` (por defecto 50.000), inserta con `DB::table()->insert()` en lotes de 1.000 (no Eloquent) y reparte así: 10 % con un plan pagado que vence en la ventana, 3 % con el último plan impago y uno anterior pagado en la ventana (D7), 2 % con dos planes en la ventana y el resto fuera. Emails `carga{n}@example.com`.

| Medición | 50.000 | 500.000 |
|---|---|---|
| Memoria pico del comando | < 64 MB | < 64 MB (**no debe crecer** con los usuarios) |
| Tiempo del comando (`--dry-run`) | < 30 s | < 5 min |
| Tiempo por bloque de la consulta | < 100 ms | < 100 ms |
| Vaciado de la cola con `MAIL_MAILER=log` y `MAIL_LOG_CHANNEL=null` | lo marca el límite (≈ candidatos / rate) | ídem |

Son objetivos iniciales. Si alguno no se cumple, **se reporta con los números antes de cambiar el diseño.**

## 12. Comandos {#comandos}

```bash
# Construir la imagen con las extensiones nuevas
docker compose build

# Levantar el entorno de colas
docker compose --profile colas up -d mysql redis mailpit
docker compose --profile colas run --rm app-colas php artisan migrate --force

# Datos de carga
docker compose --profile colas run --rm -e LOAD_USERS=50000 app-colas php artisan db:seed --class=CoverageLoadSeeder

# Workers (escalar a 4) y scheduler
docker compose --profile colas up -d --scale worker=4 worker scheduler

# Ejecutar el proceso a mano
docker compose --profile colas run --rm app-colas php artisan coverage:notify-expiring --dry-run
docker compose --profile colas run --rm app-colas php artisan coverage:notify-expiring

# Verificar
docker compose --profile colas run --rm app-colas php artisan coverage:notices-report
docker compose --profile colas run --rm app-colas php artisan queue:failed
docker compose --profile colas run --rm app-colas php artisan schedule:list
open http://localhost:8025   # correos recibidos en Mailpit

# Tests
docker compose run --rm app php artisan test                                   # unitarias y feature (SQLite)
docker compose --profile colas run --rm app-colas php artisan test --group=integration
```

## 13. Fases y commits {#fases}

| Fase | Contenido | Tests que la cierran | Commit sugerido |
|---|---|---|---|
| 0 | Dockerfile, compose (perfil `colas`), `.env.example` | `php -m` con las 3 extensiones; `docker compose run --rm app php artisan test` sigue en verde | `chore: entorno de colas con MySQL, Redis y Mailpit` |
| 1 | `config/coverage.php`, migración, `CoverageNotice`, repositorio de avisos, binding | repositorio de avisos | `feat: registro de avisos de vencimiento` |
| 2 | scopes, `chunkCandidateUserIds()`, `today()` público, `expiringSoonWindow()` | `CandidateUserIdsTest`, `ExpiringSoonWindowTest`; **suite de la Tarea 2 sin cambios y en verde** | `feat: candidatos del aviso de vencimiento` |
| 3 | enum y servicio de métricas, Mailable y plantilla | `CoverageNoticeMetricsTest`, `CoverageExpiringMailTest` | `feat: correo y metricas del aviso` |
| 4 | `SendExpiryEmailJob`, limitador en el provider | `SendExpiryEmailJobTest` | `feat: job de aviso de vencimiento` |
| 5 | los dos comandos | `NotifyExpiringCoveragesTest`, `CoverageNoticesReportTest` | `feat: comandos del aviso nocturno` |
| 6 | scheduler, `QueueBusy`, Supervisor | `CoverageNoticesScheduleTest` | `feat: programacion y alertas del aviso` |
| 7 | `CoverageLoadSeeder`, grupo `integration` en `phpunit.xml`, tests de integración y concurrencia | 11.2 y 11.3 | `test: integracion y concurrencia del aviso` |
| 8 | mediciones 11.4 y documentación | tabla de rendimiento completa | `docs: resultados de rendimiento del aviso` |

## 14. Criterios de aceptación {#aceptacion}

- [ ] Suite completa en verde (incluidos los 28 tests de la Tarea 2 sin modificarlos) y `pint --test` en verde.
- [ ] Ningún archivo de la sección 3 queda sin hacer; ninguno fuera de esa lista fue modificado.
- [ ] `composer.lock` sin cambios.
- [ ] Sin literales repetidos: cola, métricas y estados salen de configuración o enums.
- [ ] El comando solo despacha jobs; nunca envía correos.
- [ ] Un usuario elegible recibe **exactamente un** correo por noche, también con el comando corrido dos veces y 4 workers (11.3.1).
- [ ] Un usuario que renovó o cuyo último plan está impago no recibe correo (revalidación en el job).
- [ ] Un fallo permanente no se reintenta y queda en `failed_jobs`; uno temporal se reintenta solo para ese usuario.
- [ ] La memoria pico del comando con 500.000 usuarios es < 64 MB y no crece respecto de 50.000.
- [ ] `EXPLAIN` sin `type: ALL` sobre `coverages`.
- [ ] `schedule:list` muestra el comando a las 03:00 en `America/Mexico_City`, el monitor cada 5 minutos y el reporte a las 07:00.
- [ ] Las alertas se probaron: sin ping, cola sin terminar y fallidos sobre el umbral.
- [ ] Los logs no contienen emails.
- [ ] `SOLUCION.md` documenta lo implementado, las mediciones y cómo operarlo.

## 15. Riesgos y fuera de alcance

- **Al menos una vez (T3-10):** si el proceso muere entre el envío y el registro, ese usuario puede recibir dos correos. Si el proveedor acepta una clave de idempotencia por mensaje, usar `"{user_id}:{expires_at}:{notice_date}"` y el riesgo desaparece.
- **Hasta ocho avisos por vencimiento (T3-5):** decisión confirmada por Jose (aviso diario, como el enunciado). Si negocio cambiara de criterio, ver la nota de la sección 1.
- **Horizon** daría panel y métricas de colas, pero exige `composer require`: queda como propuesta que necesita aprobar el cambio del lock.
- **Opción D** queda como optimización futura (envío por lotes con la API del proveedor) si el volumen supera lo que permite el límite por mensaje.
- El endpoint sin autenticación (D8 de la Tarea 2) no tiene relación con este proceso.

## Glosario

- **Backoff:** espera creciente entre reintentos.
- **chunkById:** paginación por ID (`id > último`), de costo constante aunque la tabla crezca.
- **Heartbeat:** ping a un servicio externo; si no llega a tiempo, el servicio avisa que el proceso no corrió.
- **Hidratar:** convertir una fila de la base en un modelo de Eloquent; tiene costo de memoria y CPU.
- **Idempotencia:** correr el proceso dos veces no produce efectos dobles.
- **Lock atómico:** candado en Redis que solo un proceso puede tomar a la vez.
- **Rate limiting:** límite de operaciones por unidad de tiempo, acá compartido por todos los workers.
- **Worker:** proceso que toma jobs de la cola y los ejecuta.
