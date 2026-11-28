#!/usr/bin/env bash
# Levanta la prueba LexCore en local siguiendo el README (idempotente).
# Uso: herramientas/setup-local.sh [ruta-del-proyecto]
set -euo pipefail
AQUI="$(cd "$(dirname "$0")/.." && pwd)"
P="${1:-$AQUI/prueba-lexcore-edwin-mogollon}"
cd "$P"
# PHP_BIN_DIR: carpeta de un PHP alternativo (p. ej. /opt/homebrew/opt/php@8.4/bin) sin cambiar el php del sistema.
[ -n "${PHP_BIN_DIR:-}" ] && export PATH="$PHP_BIN_DIR:$PATH"

# composer.json dice ^8.3, pero composer.lock fija Symfony 8.1, que exige PHP >= 8.4.1 (CONFIRMED 2026-11-27).
php -r 'exit(version_compare(PHP_VERSION, "8.4.1", ">=") ? 0 : 1);' \
  || { echo "ERROR: composer.lock exige PHP >= 8.4.1 y hay $(php -r 'echo PHP_VERSION;'). Ver conocimiento/tareas/setup.md"; exit 2; }
command -v composer >/dev/null || { echo "ERROR: falta composer"; exit 2; }

echo "==> composer install (install, NO update: composer.lock reproducible)"
composer install --no-interaction --prefer-dist

[ -f .env ] || { cp .env.example .env; echo "==> .env creado desde .env.example"; }
grep -q '^APP_KEY=base64:' .env || php artisan key:generate --no-interaction
[ -f database/database.sqlite ] || { touch database/database.sqlite; echo "==> database.sqlite creado"; }

echo "==> migrate:fresh --seed"
php artisan migrate:fresh --seed --force --no-interaction

echo "==> revenue del dashboard con el seeder (bug SOP-114: 150000 antes del arreglo, 120000 después)"
php artisan tinker --execute='echo app(App\Services\DashboardService::class)->sumPayments(), PHP_EOL;' 2>/dev/null || true

echo "==> php artisan test"
php artisan test
