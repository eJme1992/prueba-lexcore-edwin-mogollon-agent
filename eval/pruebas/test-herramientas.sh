#!/usr/bin/env bash
# Prueba de las herramientas (F4). Rompe a propósito lo que dicen impedir.
set -uo pipefail
H="$(cd "$(dirname "$0")/../../herramientas" && pwd)"
fallos=0; ok(){ echo "  ok  $1"; }; ko(){ echo "  FALLA $1"; fallos=$((fallos+1)); }

bash -n "$H/setup-local.sh" && ok "setup-local.sh sintaxis" || ko "setup-local.sh sintaxis"
bash -n "$H/git-personal.sh" && ok "git-personal.sh sintaxis" || ko "git-personal.sh sintaxis"

bash -n "$H/lexcore.sh" && ok "lexcore.sh sintaxis" || ko "lexcore.sh sintaxis"
for f in setup-local.sh git-personal.sh lexcore.sh confluence.py render-confluence.py; do
  [ -x "$H/$f" ] && ok "$f es ejecutable" || ko "$f perdió el bit de ejecución"
done
"$H/lexcore.sh" composer update >/dev/null 2>&1; [ $? -eq 3 ] && ok "lexcore.sh bloquea composer update" || ko "lexcore.sh NO bloquea composer update"
"$H/lexcore.sh" composer install --ignore-platform-reqs >/dev/null 2>&1; [ $? -eq 3 ] && ok "lexcore.sh bloquea --ignore-platform-reqs" || ko "lexcore.sh NO bloquea --ignore-platform-reqs"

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

python3 -m py_compile "$H/confluence.py" "$H/render-confluence.py" && ok "confluence.py y render-confluence.py compilan" || ko "scripts de Confluence no compilan"
python3 "$H/confluence.py" >/dev/null 2>&1; [ $? -ne 0 ] && ok "confluence.py sin argumentos no publica nada" || ko "confluence.py sin argumentos no falla"
if python3 -c "import markdown" 2>/dev/null; then
  printf 'texto\n- uno\n- dos\n\n| a | b |\n|---|---|\n| 1 | 2 |\n' > "$T.md"
  python3 "$H/render-confluence.py" "$T.html" "$T.md" >/dev/null
  python3 -c "import sys,xml.dom.minidom;h=open(sys.argv[1]).read();xml.dom.minidom.parseString('<r>'+h+'</r>');assert '<li>' in h and '<table>' in h" "$T.html" \
    && ok "render: XHTML válido, lista pegada a párrafo y tabla" || ko "render de Confluence"
  rm -f "$T.md" "$T.html" "$T.html.adjuntos"
  printf '> [!WARNING] Ojo\n> uno\n> [!EXPAND] Para seniors\n> dos\n\n{{estado:CONFIRMED}} [ir](#a) **x** {#a}\n' > "$T.md"
  python3 "$H/render-confluence.py" "$T.html" "$T.md" >/dev/null
  python3 -c "import sys;h=open(sys.argv[1]).read();assert h.count('ac:name=\"warning\"')==1 and h.count('ac:name=\"expand\"')==1 and 'ac:name=\"status\"' in h and 'ac:anchor=\"a\"' in h and '@@' not in h" "$T.html" \
    && ok "render: paneles seguidos separados, estados y anclas" || ko "render: macros de Confluence"
  rm -f "$T.md" "$T.html" "$T.html.adjuntos"
  printf 'una linea\nque sigue\n\n- item\n  que sigue\n\n```\ncodigo\nen dos\n```\n' > "$T.md"
  python3 "$H/render-confluence.py" "$T.html" "$T.md" >/dev/null
  python3 -c "import sys;h=open(sys.argv[1]).read();assert '<p>una linea que sigue</p>' in h and 'item que sigue' in h and 'codigo\nen dos' in h" "$T.html" \
    && ok "render: une las lineas de un parrafo y respeta el codigo" || ko "render: saltos de linea en parrafos"
  rm -f "$T.md" "$T.html" "$T.html.adjuntos"
fi
rm -rf "$T"
echo "fallos: $fallos"; exit $fallos
