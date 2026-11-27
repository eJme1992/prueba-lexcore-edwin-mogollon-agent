# Flujo · levantar el proyecto en local

1. `herramientas/setup-local.sh` (idempotente): verifica PHP ≥ 8.3 y composer, corre
   `composer install`, crea `.env` y la llave si faltan, crea `database/database.sqlite`,
   `migrate:fresh --seed` y `php artisan test`.
2. Reproducí el bug: `php artisan serve` y `curl -s localhost:8000/api/dashboard/revenue`
   (o `php artisan tinker --execute` sobre `DashboardService`). Antes del arreglo: 150000.
3. Si algo falla, el problema es del entorno, no del proyecto: arreglá el entorno y anotalo.
   Si hubo que cambiar el setup del proyecto, va a la descripción del PR (lo pide el README).
4. Anotá en la bitácora solo si la IA intervino de forma relevante (p. ej. diagnosticar un
   error de composer).
