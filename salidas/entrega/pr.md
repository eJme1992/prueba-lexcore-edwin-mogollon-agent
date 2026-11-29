## Resumen

Resolví las tres tareas. El razonamiento completo está en [`SOLUCION.md`](SOLUCION.md), y el análisis,
los diagramas y las decisiones en [Confluence](https://prueba-lexcore-edwin-mogollon.atlassian.net/wiki/spaces/DDS/pages/425985).
Trabajé con mi agente de IA [`testLaboral`](https://github.com/eJme1992/prueba-lexcore-edwin-mogollon-agent),
que forma parte de la entrega: sus reglas, procedimientos y bitácora están en ese repo.

| Tarea | Resultado |
|---|---|
| **1 · SOP-114** | El dashboard sumaba los pagos cancelados (soft delete) porque usaba el query builder. Ahora reporta el **neto** (120.000, igual que contabilidad) y el estado de cuenta conserva el **bruto** que pide CONT-201. Repository + Strategy + inyección de dependencias; período contable `YYYY-MM` opcional y validado; los jobs ya encolados siguen funcionando. |
| **2 · Cobertura** | `isCoverageActive()`, `currentExpiration()`, `GET /api/users/{user}/coverage` y `CoverageBadge.vue`. Diez decisiones documentadas (D1–D10): plan más reciente, fin del día en la Hora del Centro, ventana de 0 a 7 días, último plan impago, Contratar vs. Renovar, entre otras. |
| **3 · Criterio** | Opción C con el filtro en la base de B: la consulta trae solo IDs con `chunkById(500)` y cada ID es un job que revalida y envía. Respuesta en una cuartilla y un plan de implementación completo. |

## Commits

Un commit por cambio, en el orden en que se hizo el trabajo. La suite queda en verde en cada uno.

1. `chore(setup)`: receta Docker con PHP 8.4.
2. `refactor(pagos)`: repositorio de pagos con estrategias.
3. `fix(SOP-114)`: neto en el dashboard, bruto en el estado de cuenta, e incluye el formato de Pint de 3 archivos originales.
4. a 8. `feat(cobertura)` y `fix(seeder)`: repositorio, dominio, datos de demo, regla y endpoint, y front.
9. `docs`: `SOLUCION.md`.

## Cambios de setup ⚠️

- **PHP 8.4:** `composer.json` declara `^8.3`, pero el `composer.lock` fija Symfony 8.1, que exige
  **PHP ≥ 8.4.1**. Se respeta el lock (instalación reproducible) y **no se usó `composer update`**: se
  adaptó el entorno, no el proyecto.
- **Docker:** se agregaron `Dockerfile`, `docker-compose.yml` y `.dockerignore` (imagen `php:8.4-cli`
  con composer). El `.env` y el resto del setup del README no cambian.
- **Configuración nueva:** `app.business_timezone` (`APP_BUSINESS_TIMEZONE`), con valor por defecto
  `America/Mexico_City`.
- Sin migraciones nuevas ni dependencias nuevas.

## Cómo probarlo

```bash
docker compose build
docker compose run --rm app composer install
docker compose run --rm app cp -n .env.example .env
docker compose run --rm app php artisan key:generate
docker compose run --rm app touch database/database.sqlite
docker compose run --rm app php artisan migrate --seed
docker compose run --rm app php artisan test        # 50 tests, 80 aserciones
docker compose up                                    # http://localhost:8000
curl localhost:8000/api/dashboard/revenue            # {"total_cents":120000}
curl localhost:8000/api/users/2/coverage             # Luis: expiring_soon
```

Además de los tests automáticos, se verificó a mano: los endpoints con el seeder, `coverage:resend`,
el job pasando por una cola y un worker reales (incluido un job guardado con el formato anterior al
cambio) y el badge real en el navegador (los siete casos, los errores y los eventos).

## Para desplegar

Correr `php artisan queue:restart` después del deploy, para que los workers carguen el código nuevo
del job.

## Bitácora de IA (resumen)

La bitácora completa tiene 27 entradas escritas durante el trabajo:
[Bitácora de IA en Confluence](https://prueba-lexcore-edwin-mogollon.atlassian.net/wiki/spaces/DDS/pages/622599).
La tabla con las más importantes está en `SOLUCION.md`.

- **Rechacé:** dos métodos en el servicio para la Tarea 1 (elegí Repository + Strategy), "corregir"
  el `composer.lock`, una bandera `has_plans` (elegí `contracted_at`), quitar `Payment::user()` y un
  commit aparte para Pint.
- **Decidí yo:** las diez ambigüedades de la Tarea 2, con una investigación previa, y el diseño de la
  Tarea 3, que propuse y trabajé con la IA.
- **Errores de la IA que se atraparon:** un período `2026-13` aceptado en silencio, un falso positivo
  sobre el seeder, el seeder calculando "hoy" en UTC, una fecha mutable, una respuesta que no entraba
  en una cuartilla y jobs probados solo en modo `sync`.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

https://claude.ai/code/session_01H7YmwsatEEmEsCdt9PEnaL
