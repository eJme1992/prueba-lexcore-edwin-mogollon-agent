# Flujo · commits, push y PR

1. Identidad y cuenta **solo en el repo de la prueba**: `herramientas/git-personal.sh configurar`
   (user.name/email personales y helper de credenciales que usa el token de `eJme1992` del
   keyring de gh). No toca la config global ni la cuenta activa de gh.
2. Rama propia (p. ej. `fix/sop-114-revenue` + `feat/coverage-status`, o una sola
   `solucion/edwin-mogollon`; decidirlo con Jose).
3. Commits atómicos, en imperativo, con el porqué en el cuerpo y el ticket cuando aplica. Un
   commit no mezcla la Tarea 1 con la 2. Suite en verde antes de cada commit.
4. Antes del **primer push**: pedí OK a Jose. `herramientas/git-personal.sh push <rama>`.
5. Antes de **abrir el PR**: mostrale a Jose título y descripción (resumen, cambios de setup,
   bitácora resumida) y esperá OK. `herramientas/git-personal.sh pr`.
6. Nunca: merge, push a main, force push.
