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

## PHP: el lock exige 8.4.1 (hallazgo del 2026-11-27)
`composer.json` declara `"php": "^8.3"`, pero `composer.lock` fija Symfony 8.1.x (16 paquetes
con `php >= 8.4.1`). Con PHP 8.3, `composer install` falla. **No** se arregla con
`composer update` ni con `--ignore-platform-reqs`: el README pide una instalación
reproducible del lock. Se arregla el entorno:
- PHP 8.4 de Homebrew solo para este proyecto: `brew install php@8.4` (keg-only, no cambia el
  `php` del sistema) y `PHP_BIN_DIR=/opt/homebrew/opt/php@8.4/bin herramientas/setup-local.sh`.
  Homebrew pide antes aceptar la licencia de Xcode (`sudo xcodebuild -license accept`, lo hace Jose).
- o un contenedor `php:8.4-cli` con Docker Desktop encendido.
La inconsistencia de `composer.json` va a SOLUCION.md y a la descripción del PR (cambio de
setup), con la propuesta `"php": "^8.4.1"` o `config.platform`. La decide Jose.
