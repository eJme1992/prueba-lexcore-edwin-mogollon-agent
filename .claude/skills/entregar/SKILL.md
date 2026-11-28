---
name: entregar
description: Commits, push y Pull Request del repo de la prueba con la cuenta personal eJme1992. Usar al commitear, subir una rama o abrir el PR.
---
# Entregar: commits, push y PR

> **El agente no commitea en el repo de la prueba** (`politicas/autonomia.md`): prepara el cambio,
> lo verifica y propone la secuencia y los mensajes de commit; los commits los hace Jose.

1. Identidad y cuenta **solo en el repo de la prueba**: `herramientas/git-personal.sh configurar`
   (user.name/email personales y helper de credenciales que usa el token de `eJme1992` del
   keyring de gh). No toca la config global ni la cuenta activa de gh.
2. Rama propia (p. ej. `fix/sop-114-revenue` + `feat/coverage-status`, o una sola
   `solucion/edwin-mogollon`; decidirlo con Jose).
3. Commits atómicos, en imperativo, con el porqué en el cuerpo y el ticket cuando aplica. Un
   commit no mezcla la Tarea 1 con la 2. Antes de cada commit, la skill `revisar`.
4. **Un único push, al terminar todo** (`politicas/autonomia.md`): hasta entonces solo commits
   locales. Para ese push, OK explícito de Jose, y que decida si va unificado en un commit o
   con la historia de la rama. `herramientas/git-personal.sh push <rama>`.
5. Antes de **abrir el PR**: mostrale a Jose título y descripción (resumen, cambios de setup,
   bitácora resumida) y esperá OK. `herramientas/git-personal.sh pr`.
6. Nunca: merge, push a main, force push.
