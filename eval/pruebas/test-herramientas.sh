#!/usr/bin/env bash
# Prueba de las herramientas (F4). Rompe a propósito lo que dicen impedir.
set -uo pipefail
H="$(cd "$(dirname "$0")/../../herramientas" && pwd)"
fallos=0; ok(){ echo "  ok  $1"; }; ko(){ echo "  FALLA $1"; fallos=$((fallos+1)); }

bash -n "$H/setup-local.sh" && ok "setup-local.sh sintaxis" || ko "setup-local.sh sintaxis"
bash -n "$H/git-personal.sh" && ok "git-personal.sh sintaxis" || ko "git-personal.sh sintaxis"

T="$(mktemp -d)"; git init -q "$T/repo"
export REPO_PRUEBA="$T/repo"
"$H/git-personal.sh" configurar >/dev/null
[ "$(git -C "$T/repo" config user.email)" = "edwin.jme@hotmail.com" ] && ok "configurar fija el email personal en el repo" || ko "email del repo"
n="$(git -C "$T/repo" config --get-all credential.https://github.com.helper | wc -l | tr -d ' ')"
[ "$n" = "2" ] && ok "helper: reset + cuenta personal" || ko "helper ($n entradas)"
"$H/git-personal.sh" configurar >/dev/null
n2="$(git -C "$T/repo" config --get-all credential.https://github.com.helper | wc -l | tr -d ' ')"
[ "$n2" = "2" ] && ok "configurar es idempotente" || ko "configurar duplica helpers ($n2)"
git -C "$T/repo" config --get-all credential.https://github.com.helper | grep -qE 'gho_|ghp_|github_pat_' && ko "hay un token escrito en la config" || ok "ningún token escrito en la config"

"$H/git-personal.sh" push main >/dev/null 2>&1; [ $? -eq 3 ] && ok "push a main bloqueado" || ko "push a main NO bloqueado"
"$H/git-personal.sh" pr master t /dev/null >/dev/null 2>&1; [ $? -eq 3 ] && ok "PR desde master bloqueado" || ko "PR desde master NO bloqueado"
rm -rf "$T"
echo "fallos: $fallos"; exit $fallos
