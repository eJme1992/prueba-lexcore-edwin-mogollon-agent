# Setup de LexCore — estado y hallazgos

Método: skill `entorno`. Infraestructura del proyecto: `conocimiento/arquitectura.md` §3.
El repo **no trae Docker**: usarlo sería un cambio de setup nuestro, documentado en el PR.

- Reproducción del bug con el entorno arriba: `curl -s localhost:8000/api/dashboard/revenue`
  (tras `php artisan serve`) → 150000 antes del arreglo.

## Cómo corre (2026-11-27, decisión de Jose)
En Docker, con la receta **dentro del proyecto** (`Dockerfile` php:8.4-cli + composer 2,
`docker-compose.yml`, `.dockerignore`). Atajo: `herramientas/lexcore.sh build|setup|test|serve|artisan|shell`.
Verificado: PHP 8.4.28, lock intacto, suite en verde, `GET /api/dashboard/revenue` → 150000.
Es un cambio de setup: va en la descripción del PR.

## PHP: el lock exige 8.4.1 (hallazgo del 2026-11-27)
`composer.json` declara `"php": "^8.3"`, pero `composer.lock` fija Symfony 8.1.x (16 paquetes
con `php >= 8.4.1`). Con PHP 8.3, `composer install` falla. **No** se arregla con
`composer update` ni con `--ignore-platform-reqs`: el README pide una instalación
reproducible del lock. Se arregla el entorno:
- PHP 8.4 de Homebrew solo para este proyecto: `brew install php@8.4` (keg-only, no cambia el
  `php` del sistema) y `PHP_BIN_DIR=/opt/homebrew/opt/php@8.4/bin herramientas/setup-local.sh`.
  Homebrew pide antes aceptar la licencia de Xcode (`sudo xcodebuild -license accept`, lo hace Jose).
- o un contenedor `php:8.4-cli` con Docker Desktop encendido.
Política (`politicas/codigo.md` §Versionado): el lock manda y el entorno se adapta. La
inconsistencia de `composer.json` (`^8.3`) se documenta en SOLUCION.md y en el PR; no se toca
el manifiesto ni el lock. Probablemente sea una trampa deliberada de la prueba (ASSUMPTION).
