#!/usr/bin/env bash
# Paso final de la prueba LexCore: crea la rama y los commits del repo de la prueba, uno por cambio,
# en el orden en que se hizo el trabajo. NO hace push (eso es aparte y con aprobación de Jose).
# Uso: salidas/entrega/commits.sh [ruta-del-repo]   (por defecto ../../prueba-lexcore-edwin-mogollon)
set -euo pipefail
AQUI="$(cd "$(dirname "$0")" && pwd)"
R="${1:-$AQUI/../../prueba-lexcore-edwin-mogollon}"
RAMA="solucion/edwin-mogollon"
cd "$R"

# --- Precondiciones: se corre una sola vez, sobre main con solo el commit inicial -----------------
[ "$(git branch --show-current)" = "main" ] || { echo "ERROR: hay que estar en main"; exit 1; }
[ "$(git rev-list --count HEAD)" = "1" ] || { echo "ERROR: main ya tiene commits además del inicial"; exit 1; }
git show-ref --quiet "refs/heads/$RAMA" && { echo "ERROR: la rama $RAMA ya existe"; exit 1; }
[ -z "$(git diff --cached --name-only)" ] || { echo "ERROR: hay cambios ya preparados (staged)"; exit 1; }

TRAILER=$'\n\nCo-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>\nClaude-Session: https://claude.ai/code/session_01H7YmwsatEEmEsCdt9PEnaL'
commit() { git commit -q -m "$1$TRAILER"; echo "  ✔ $(git log -1 --format='%h %s')"; }

# Agrega a la preparación una versión del archivo distinta de la del disco (para archivos que
# cambiaron en dos tareas). $1 = ruta, stdin = contenido.
stage_version() { local blob; blob="$(git hash-object -w --stdin)"; git update-index --add --cacheinfo "100644,$blob,$1"; }

git switch -q -c "$RAMA"
echo "Rama $RAMA"

# 1 · Setup ---------------------------------------------------------------------------------------
git add Dockerfile docker-compose.yml .dockerignore
commit "chore(setup): receta Docker con PHP 8.4

composer.lock fija Symfony 8.1, que exige PHP >= 8.4.1, aunque composer.json declara ^8.3.
Se respeta el lock (instalacion reproducible, sin composer update) y se adapta el entorno:
imagen php:8.4-cli con composer. Uso en la descripcion del PR."

# 2 · Tarea 1: repositorio y estrategias ------------------------------------------------------------
git add app/Models/Payment.php app/Repositories/IPaymentRepository.php app/Repositories/PaymentRepository.php \
        app/Repositories/Strategies tests/Feature/PaymentRepositoryTest.php
grep -v "Coverage" app/Providers/AppServiceProvider.php | stage_version app/Providers/AppServiceProvider.php
commit "refactor(pagos): repositorio de pagos con estrategias de consulta

sumPayments es una operacion de pagos, no del dashboard. IPaymentRepository concentra la
consulta y la agregacion; la variante (con o sin pagos cancelados) es una estrategia que
cada consumidor declara de forma explicita: no hay estrategia por defecto porque es
informacion contable. Payment suma los scopes paid, forUser y paidBetween."

# 3 · Tarea 1: el arreglo de SOP-114 -----------------------------------------------------------------
git add app/Services/DashboardService.php app/Http/Controllers/DashboardController.php \
        app/Services/MonthlyStatementService.php app/Jobs/GenerateMonthlyStatementJob.php \
        tests/Feature/DashboardTest.php tests/Feature/MonthlyStatementTest.php \
        app/Http/Controllers/Controller.php app/Models/User.php bootstrap/app.php
commit "fix(SOP-114): el dashboard reporta el neto y el estado de cuenta el bruto

El dashboard sumaba los pagos cancelados (soft delete) porque usaba el query builder:
mostraba 1,500.00 y contabilidad 1,200.00. Ahora usa ExcludeCancelledStrategy.
El estado de cuenta (CONT-201) conserva el bruto con IncludeCancelledStrategy en un
MonthlyStatementService propio, y acepta un periodo YYYY-MM opcional validado. El job
declara period con valor por defecto para que los jobs ya encolados sigan funcionando.
El test del dashboard afirmaba el bug (150000) y se corrigio.

Incluye las correcciones de Pint de Controller.php, User.php y bootstrap/app.php: son de
formato y no modifican ningun flujo."

# 4 · Tarea 2: repositorio de coberturas --------------------------------------------------------------
git add app/Models/Coverage.php app/Repositories/ICoverageRepository.php app/Repositories/CoverageRepository.php \
        app/Providers/AppServiceProvider.php tests/Feature/CoverageRepositoryTest.php
commit "feat(cobertura): repositorio del plan mas reciente

El plan mas reciente es el ultimo contratado: created_at descendente y, ante un empate,
el id mayor (D1). Coverage suma la relacion user y los scopes forUser y latestFirst."

# 5 · Tarea 2: piezas del dominio ----------------------------------------------------------------------
git add app/Enums/CoverageStatus.php app/Services/CoverageSummary.php config/app.php
commit "feat(cobertura): estados, resumen y zona horaria del negocio

CoverageStatus es el unico lugar del back donde se escriben los estados. CoverageSummary
es el resultado de evaluar la cobertura (estado y fechas). La zona del negocio va en
configuracion: app.business_timezone = America/Mexico_City (D3)."

# 6 · Tarea 2: datos de demo ------------------------------------------------------------------------
git add database/seeders/DemoSeeder.php
commit "fix(seeder): fechas de cobertura en la zona del negocio

El seeder calculaba hoy en UTC: desde las 18:00 de CDMX ya es el dia siguiente y Carla
aparecia por vencer en lugar de vencida (D9). Se documenta tambien que created_at se
guarda porque db:seed corre sin proteccion de asignacion masiva (D2)."

# 7 · Tarea 2: la regla, el endpoint y la constancia --------------------------------------------------
git add app/Services/CoverageService.php app/Http/Controllers/CoverageController.php \
        app/Console/Commands/ResendCoverageNotice.php tests/Feature/CoverageTest.php
commit "feat(cobertura): regla de cobertura y endpoint de estatus

La cobertura vence al final del dia en la Hora del Centro (D3); por vencer de 0 a 7 dias
inclusive (D6); si el ultimo plan esta impago no hay cobertura (D7). GET
/api/users/{user}/coverage responde status, expires_at y contracted_at (D4, D5).
coverage:resend usa la misma regla y no dice sin registro a quien si tuvo planes (D10).
Tests de los casos frontera, incluidos los datos del seeder a distintas horas."

# 8 · Tarea 2: front ---------------------------------------------------------------------------------
git add resources/js/constants/coverage.js resources/js/components/CoverageBadge.vue
commit "feat(cobertura): CoverageBadge con estados, errores y accion

Cargando, error de red o de respuesta, activa (verde), por vencer (ambar) y vencida
(rojo) con Contratar o Renovar segun contracted_at; el boton emite un evento. Estados,
eventos y URL en constants/coverage.js. Las fechas YYYY-MM-DD se formatean sin pasar por
UTC para no mostrar el dia anterior."

# 9 · Documentación ----------------------------------------------------------------------------------
git add SOLUCION.md
commit "docs: SOLUCION.md con las tres tareas y la bitacora de IA

Causa raiz de la Tarea 1, decisiones D1-D10 de la Tarea 2, respuesta de la Tarea 3,
como correr el proyecto y la bitacora de IA resumida con el link a la completa."

# --- Control final: no puede quedar nada sin commitear ----------------------------------------------
restante="$(git status --porcelain)"
if [ -n "$restante" ]; then echo "ATENCION: quedaron cambios sin commitear:"; echo "$restante"; exit 2; fi
echo "Listo: $(git rev-list --count main..HEAD) commits en $RAMA, árbol limpio. Sin push."
