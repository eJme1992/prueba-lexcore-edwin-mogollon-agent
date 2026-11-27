#!/usr/bin/env bash
# Git/GitHub de la prueba con la cuenta PERSONAL (eJme1992), sin tocar la config global ni la
# cuenta activa de gh (que en esta Mac es la laboral). El token se lee del keyring de gh en cada
# uso y no se escribe en ningún fichero.
# Uso: git-personal.sh configurar|verificar|push <rama>|pr <rama> <titulo> <fichero-cuerpo>
set -euo pipefail
CUENTA="eJme1992"
NOMBRE="Edwin Mogollón"
EMAIL="edwin.jme@hotmail.com"
AQUI="$(cd "$(dirname "$0")/.." && pwd)"
P="${REPO_PRUEBA:-$AQUI/prueba-lexcore-edwin-mogollon}"
HELPER="!f() { echo username=x-access-token; echo \"password=\$(gh auth token --user $CUENTA)\"; }; f"

token() { gh auth token --user "$CUENTA"; }

case "${1:-}" in
  configurar)
    git -C "$P" config user.name "$NOMBRE"
    git -C "$P" config user.email "$EMAIL"
    # el valor vacío vacía la lista de helpers heredada (store/osxkeychain con la cuenta laboral)
    git -C "$P" config --unset-all credential.https://github.com.helper 2>/dev/null || true
    git -C "$P" config --add credential.https://github.com.helper ""
    git -C "$P" config --add credential.https://github.com.helper "$HELPER"
    echo "ok: $P usa $NOMBRE <$EMAIL> y la cuenta $CUENTA"
    ;;
  verificar)
    login="$(GH_TOKEN="$(token)" gh api user --jq .login)"
    [ "$login" = "$CUENTA" ] || { echo "ERROR: la cuenta es $login, se esperaba $CUENTA"; exit 1; }
    [ "$(git -C "$P" config user.email)" = "$EMAIL" ] || { echo "ERROR: user.email del repo no es $EMAIL (corré configurar)"; exit 1; }
    echo "ok: cuenta $login, autor $(git -C "$P" config user.name) <$(git -C "$P" config user.email)>"
    ;;
  push)
    rama="${2:?falta la rama}"
    case "$rama" in main|master) echo "BLOQUEADO: no se hace push a $rama"; exit 3;; esac
    "$0" verificar
    git -C "$P" push -u origin "$rama"
    ;;
  pr)
    rama="${2:?falta la rama}"; titulo="${3:?falta el título}"; cuerpo="${4:?falta el fichero del cuerpo}"
    case "$rama" in main|master) echo "BLOQUEADO: el PR sale de una rama propia, no de $rama"; exit 3;; esac
    "$0" verificar
    (cd "$P" && GH_TOKEN="$(token)" gh pr create --base main --head "$rama" --title "$titulo" --body-file "$cuerpo")
    ;;
  *) echo "uso: $0 configurar|verificar|push <rama>|pr <rama> <titulo> <fichero-cuerpo>"; exit 64;;
esac
