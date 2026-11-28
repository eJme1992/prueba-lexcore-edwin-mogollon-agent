#!/usr/bin/env bash
# Corre LexCore con la receta Docker del proyecto (Dockerfile + docker-compose.yml, PHP 8.4,
# el que exige composer.lock). Atajos sobre `docker compose`, con los bloqueos de la política.
# Uso: lexcore.sh setup | test | serve | php ... | artisan ... | composer install | shell
set -euo pipefail
AQUI="$(cd "$(dirname "$0")" && pwd)"
P="${REPO_PRUEBA:-$AQUI/../prueba-lexcore-edwin-mogollon}"
DC=(docker compose -f "$P/docker-compose.yml" --project-directory "$P")
run() { "${DC[@]}" run --rm "$@"; }
case "${1:-}" in
  # setup-local.sh vive en el agente: se le pasa al contenedor por stdin y corre sobre /app.
  setup)   run -T app bash -s /app < "$AQUI/setup-local.sh" ;;
  test)    run app php artisan test ;;
  serve)   run --service-ports app php artisan serve --host=0.0.0.0 --port=8000 ;;
  php)     shift; run app php "$@" ;;
  artisan) shift; run app php artisan "$@" ;;
  composer)
    case "${2:-}" in
      update|require|remove) echo "BLOQUEADO: composer $2 reescribe el lock (politicas/codigo.md §Versionado)"; exit 3;; esac
    case " $* " in *" --ignore-platform-req"*) echo "BLOQUEADO: --ignore-platform-reqs"; exit 3;; esac
    shift; run app composer "$@" ;;
  shell)   shift; run app bash "$@" ;;
  build)   "${DC[@]}" build ;;
  *) echo "uso: $0 build|setup|test|serve|php|artisan|composer install|shell"; exit 64 ;;
esac
