---
name: entorno
description: Levantar, verificar o reparar el entorno local del proyecto LexCore (composer install, .env, SQLite, migraciones, suite). Usar al abrir el proyecto por primera vez, cuando algo no arranca o antes de reproducir un bug.
---
# Entorno

Objetivo: el proyecto corre como dice su README, la suite está en verde y el síntoma que se
va a trabajar se reproduce. Datos del entorno de este proyecto: `conocimiento/tareas/setup.md`
y `conocimiento/arquitectura.md` §3.

1. Corré `herramientas/setup-local.sh` (idempotente). Con un PHP alternativo:
   `PHP_BIN_DIR=<carpeta> herramientas/setup-local.sh`.
2. Si falla, el problema es del entorno, no del proyecto: diagnosticá con el mensaje real,
   no con suposiciones. Se arregla el entorno; **nunca** el lock (`composer update`,
   `--ignore-platform-reqs`): el README pide una instalación reproducible.
3. Confirmá la suite (`php artisan test`) y anotá cuántos tests pasan.
4. Reproducí el síntoma con un comando concreto (`curl`, `tinker --execute`) y anotá el valor.
5. Si cambiaste algo del setup del proyecto, va a la descripción del PR (lo pide el README) y
   a `datos/decisiones.md`. Si la IA intervino de forma relevante, va a la bitácora.

Cambiar el setup del proyecto o instalar herramientas en la máquina de Jose: pedile OK antes.
