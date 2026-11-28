# Análisis técnico del repo

> [!INFO] En tres líneas
> LexCore es un SaaS legal en miniatura: usuarios que **pagan** por **planes de cobertura**
> para monitorear expedientes. Es una API en Laravel 13 con un componente Vue suelto. El código
> está ordenado y es chico, pero tiene **un bug real en ingresos** (confirmado ejecutando), una
> **feature a medio hacer** y un **entorno que exige PHP 8.4** (resuelto con Docker).

{{toc}}

Fuente: repo de la prueba, commit `e3df609` (26/11/2026), leído completo el 27/11/2026.
Desde el 27/11 el proyecto **corre en Docker** (PHP 8.4.28). Las etiquetas {{estado:CONFIRMED}}
indican si se verificó **ejecutando** o **leyendo** el código.

## 1. Con qué está hecho

| | Pieza | Versión | Evidencia |
|---|---|---|---|
| 🐘 | PHP | el [lock](#g-lock) exige **≥ 8.4.1** (`composer.json` dice `^8.3`) → corre con **8.4.28** en Docker | {{estado:CONFIRMED}} ejecutado |
| 🧱 | Laravel | 13.24.0 | {{estado:CONFIRMED}} |
| 🧪 | PHPUnit | 12.5 (no Pest) | {{estado:CONFIRMED}} |
| 🎨 | [Pint](#g-pint) (estilo de código) | 1.30, sin configuración propia | {{estado:CONFIRMED}} |
| 🖼️ | Front | Vite 8 + Tailwind 4 · **Vue no está instalado** | {{estado:CONFIRMED}} |
| 🗄️ | Base de datos | SQLite (un archivo) | {{estado:CONFIRMED}} |

## 2. Entorno e infraestructura

![Entorno: versiones de PHP y lo que corre en local](diagramas/entorno.png)

El proyecto pide una versión de PHP más nueva que la de la máquina de desarrollo. **No se
"arregla" el proyecto: se adapta el entorno** ({{estado:DECIDIDO}} por Jose) con un contenedor
Docker de PHP 8.4. Todo lo demás es
local y simple: SQLite, correo a un log, cola que ejecuta los jobs al instante.

> [!TIP] ✅ Cómo se corre ahora
> El repo original no traía Docker ni CI. Agregamos la receta **dentro del proyecto**
> (`Dockerfile` con `php:8.4-cli` + composer 2, `docker-compose.yml`, `.dockerignore`). Es un
> cambio de setup y va en la descripción del PR. Verificado: `composer install` con el lock
> intacto, migraciones y seeder OK, suite en verde (5 tests).
>
> ```
> docker compose build
> docker compose run --rm app composer install
> docker compose run --rm app php artisan test
> docker compose up        # http://localhost:8000
> ```

> [!EXPAND] Para seniors: por qué importa la cola y la zona horaria
> - **Cola `sync`** en `.env.example`: en local el [job](#g-job) corre dentro del request, así
>   que nunca se ve un job serializado. En producción, con cola `database` o Redis, sí: cambiar
>   la firma o el nombre de algo que usa un job ya encolado puede romperlo al procesarse.
> - **Zona horaria fija en UTC** en `config/app.php` (no lee del .env). "Vence al final del
>   día" depende de en qué zona es ese día: para un cliente en UTC-3 el día termina 3 horas
>   después que en UTC.
> - Un usuario inexistente en `/api/users/{user}/coverage` devuelve **404 en JSON** sin código
>   extra, por el [route model binding](#g-binding) y `shouldRenderJsonWhen` en `bootstrap/app.php`.
> - `.npmrc` con `ignore-scripts=true`: endurecido contra scripts maliciosos al instalar.

## 3. Arquitectura en capas

![Capas del backend y quién llama a quién](diagramas/capas.png)

Un pedido entra por una ruta, el **controller** (fino) llama a un **service** (donde vive la
lógica) y el service lee la base. El rojo marca el problema: `DashboardService::sumPayments()`
lo usan **dos** consumidores que necesitan números distintos.

| Pieza | Qué hace | Estado | Código |
|---|---|---|---|
| `DashboardController::revenue` | devuelve el total de ingresos | 🔴 bug SOP-114 (ejecutado: 150.000) | [ver](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Http/Controllers/DashboardController.php) |
| `DashboardService::sumPayments()` | suma pagos `paid` | 🔴 usa [query builder](#g-qb) y no excluye cancelados | [ver](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Services/DashboardService.php) |
| `GenerateMonthlyStatementJob` | estado de cuenta para contabilidad | ✅ necesita el **bruto** (CONT-201) | [ver](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Jobs/GenerateMonthlyStatementJob.php) |
| `CoverageController::status` | estatus de cobertura | 🧩 TODO (Tarea 2) | [ver](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Http/Controllers/CoverageController.php) |
| `CoverageService` | regla de cobertura | 🧩 TODO (Tarea 2) | [ver](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Services/CoverageService.php) |
| `coverage:resend` | soporte: reenvía la constancia | depende de la Tarea 2 | [ver](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Console/Commands/ResendCoverageNotice.php) |

**Convenciones que el código ya sigue** (y que respetamos):
- ✅ Controllers finos; el service llega por inyección en el método.
- ✅ La lógica vive en `app/Services`, sin interfaces ni repositorios: no se agregan capas sin motivo.
- ✅ Dinero en **centavos enteros** (`amount_cents`), nunca decimales.
- ✅ Pago cancelado = [SoftDeletes](#g-softdeletes) (borrado lógico).
- ✅ Respuestas JSON planas, claves en `snake_case`; tests de tipo [Feature](#g-feature).

> [!EXPAND] Para seniors: el punto de acoplamiento
> `sumPayments()` es un método compartido con dos contratos implícitos distintos: el dashboard
> espera **neto** y el job espera **bruto**. Hoy coinciden por accidente (ambos reciben el
> bruto). Cualquier cambio dentro del método altera a los dos consumidores. Antes de tocar una
> función compartida: `grep -rn sumPayments` (dos usos) y `grep -rn CoverageService` (dos usos).

## 4. Datos

![Tablas y relaciones](diagramas/datos.png)

Tres tablas: un usuario tiene muchos pagos y muchos planes de cobertura. En amarillo, lo que
hay que tener en cuenta; en rojo, lo que origina el bug.

| Dato del seeder | Valor | Por qué importa |
|---|---|---|
| Pagos de Ana + Luis | 50.000 + 70.000 | ✅ cuentan como ingreso |
| Pago de Carla | 30.000, **cancelado** | 🔴 se suma igual en el dashboard |
| Neto / bruto | 120.000 / 150.000 | 📌 contabilidad reporta 120.000 |
| Planes de cobertura | 4 usuarios con fechas límite | ver [Análisis de la tarea](confluence:Análisis de la tarea) |

> [!EXPAND] Para seniors: detalles del esquema
> - `expires_at` es **date** (sin hora) y el [cast](#g-cast) lo carga a las 00:00.
> - `Coverage::$fillable` no incluye `created_at`, pero el seeder **sí** lo guarda: `db:seed` corre
>   los seeders con `Model::unguarded()`. El análisis inicial lo marcó como trampa; fue un
>   **falso positivo**, detectado al ejecutar {{estado:CONFIRMED}} ejecutado.
> - `User` no usa el trait `HasFactory`: `User::factory()` no existe. Y `UserFactory` usa
>   `password`, `remember_token` y `email_verified_at`, que la tabla no tiene
>   {{estado:CONFIRMED}} ejecutado.
> - Ni `Payment` ni `Coverage` tienen la relación inversa `user()`. Sin índice en `deleted_at`.

## 5. Frontend

| | Hallazgo | Consecuencia |
|---|---|---|
| ⚠️ | `package.json` **no tiene `vue`** ni su plugin; `app.js` está vacío | el componente no se puede compilar ni montar |
| ✅ | El README dice que el componente se evalúa **por lectura de código** | se escribe bien, no se integra al build |
| 🔴 | `CoverageBadge.vue` pone `loading = false` sin pedir nada | bug del esqueleto, se corrige en la Tarea 2 |
| 📌 | Usa Options API (`data`, `mounted`) | se mantiene ese estilo |

## 6. Riesgos y deuda

No todo se arregla; **todo se documenta**.

| # | Hallazgo | Impacto | Tarea | Evidencia |
|---|---|---|---|---|
| R1 | PHP: `composer.json` `^8.3` vs lock ≥ 8.4.1 | {{estado:HECHO}} resuelto con Docker PHP 8.4 | setup | {{estado:CONFIRMED}} ejecutado |
| R2 | `sumPayments` ignora cancelados y el job lo comparte | {{estado:ALTO}} ingresos inflados | T1 | {{estado:CONFIRMED}} ejecutado |
| R3 | El test afirma el valor con bug (150.000) | {{estado:ALTO}} la suite verde oculta el bug | T1 | {{estado:CONFIRMED}} ejecutado |
| R4 | Job encolado depende de un método compartido | {{estado:MEDIO}} romper jobs en cola | T1 | {{estado:LIKELY}} |
| R5 | El dashboard no filtra por periodo | {{estado:MEDIO}} total histórico vs corte contable | T1 | {{estado:CONFIRMED}} |
| R6 | Fecha a las 00:00 y UTC fijo. (Que `created_at` se perdiera en el seeder fue un **falso positivo**: `db:seed` corre sin protección) | {{estado:ALTO}} "vence hoy" se lee vencido | T2 | {{estado:CONFIRMED}} |
| R7 | 🔒 API sin autenticación ([IDOR](#g-idor)) | {{estado:ALTO}} cualquiera ve la cobertura de otro | T2 | {{estado:CONFIRMED}} |
| R8 | `User` sin `HasFactory` y `UserFactory` no coincide con la tabla | {{estado:MEDIO}} tests que fallan al crear usuarios | T2 | {{estado:CONFIRMED}} ejecutado |
| R9 | `coverage:resend` y mayúsculas en el email | {{estado:BAJO}} no encuentra al usuario | T2 | {{estado:CONFIRMED}} |
| R10 | Vue no instalado | {{estado:BAJO}} se evalúa por lectura | T2 | {{estado:CONFIRMED}} |
| R11 | Sin CI ni Pint configurado | {{estado:MEDIO}} calidad depende de disciplina | todas | {{estado:CONFIRMED}} |
| R12 | Sin `user()` inversa ni índice en `deleted_at` | {{estado:BAJO}} relevante a escala ([N+1](#g-n1)) | T3 | {{estado:CONFIRMED}} |

## Glosario

- **Binding de rutas (route model binding)** {#g-binding}: Laravel convierte el `{user}` de la URL en el usuario de la base; si no existe, responde 404.
- **Cast** {#g-cast}: regla que convierte una columna al leerla (p. ej. `date` → objeto fecha a las 00:00).
- **Eloquent** {#g-eloquent}: la capa de modelos de Laravel. Aplica reglas del modelo, como excluir los borrados lógicos.
- **Feature test** {#g-feature}: test que prueba un flujo completo (ruta → base), no una función aislada.
- **IDOR** {#g-idor}: falla de seguridad: se accede a datos de otro cambiando un id en la URL.
- **Job encolado** {#g-job}: tarea que se guarda en una cola y se ejecuta después, en otro proceso.
- **Lock (`composer.lock`)** {#g-lock}: archivo que fija la versión exacta de cada dependencia para que todos instalen lo mismo.
- **N+1** {#g-n1}: hacer una consulta por cada fila en vez de una sola; con miles de filas, se vuelve lento.
- **Pint** {#g-pint}: herramienta que formatea el código PHP con el estilo estándar de Laravel.
- **Query builder** {#g-qb}: constructor de consultas SQL de Laravel. **No** aplica las reglas de los modelos.
- **SoftDeletes** {#g-softdeletes}: borrado lógico: la fila queda en la base con fecha en `deleted_at` y Eloquent la oculta.
