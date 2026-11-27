#!/usr/bin/env python3
"""Guarda de commit de un agente (ADR-013). Copia autónoma: Constructor la instala en
<agente>/.constructor/ y el pre-commit la llama. Sin dependencias.

Bloquea el commit si (1) se prepara un archivo de credenciales del agente o (2) una línea añadida
contiene un VALOR de esas credenciales o un patrón de secreto conocido. Nunca imprime el valor.
"""
import fnmatch, json, re, subprocess, sys
from pathlib import Path

ENV = re.compile(r"^\s*(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*?)\s*$")
GENERICO = re.compile(r"(BEGIN (RSA |OPENSSH |EC )?PRIVATE KEY|gh[pousr]_[A-Za-z0-9_]{20,}|xox[abp]-[A-Za-z0-9-]{10,}|PMAK-[A-Za-z0-9-]{20,})")
CAMPO = re.compile(r"pass|clave|token|key|secret|seed|pwd", re.I)

def valores(repo, globs):
    out = set()
    for g in globs:
        for f in repo.glob(g):
            if not f.is_file():
                continue
            try:
                txt = f.read_text(errors="ignore")
            except OSError:
                continue
            cab = None
            for linea in txt.splitlines():
                m = ENV.match(linea)
                if m and CAMPO.search(m.group(1)):
                    v = m.group(2).strip().strip("'\"")
                    if len(v) >= 8:
                        out.add(v)
                    continue
                if linea.strip().startswith("|"):
                    celdas = [c.strip().strip("`") for c in linea.strip().strip("|").split("|")]
                    if cab is None or set("".join(celdas)) <= set("-: "):
                        cab = cab or celdas
                        continue
                    for nombre, v in zip(cab, celdas):
                        if CAMPO.search(nombre) and len(v) >= 8:
                            out.add(v)
                else:
                    cab = None
    return out

def main():
    repo = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip())
    conf = json.loads((repo / ".constructor" / "credenciales.json").read_text())
    globs = conf.get("credenciales", [])
    preparados = subprocess.check_output(["git", "-C", str(repo), "diff", "--cached", "--name-only", "--diff-filter=ACMR"], text=True).split()
    fallo = False
    for p in preparados:
        if any(fnmatch.fnmatch(p, g) or fnmatch.fnmatch(Path(p).name, g) for g in globs):
            print(f"BLOQUEADO: {p} es un archivo de credenciales del agente (ADR-013)."); fallo = True
    diff = subprocess.check_output(["git", "-C", str(repo), "diff", "--cached", "--no-ext-diff", "--unified=0", "--diff-filter=ACMR"], text=True, errors="ignore")
    añadidas = [l[1:] for l in diff.splitlines() if l.startswith("+") and not l.startswith("+++")]
    secretos = valores(repo, globs)
    for l in añadidas:
        if GENERICO.search(l) or any(s in l for s in secretos):
            print("BLOQUEADO: una línea añadida contiene una credencial (valor no mostrado). Revisa `git diff --cached`.")
            fallo = True
            break
    sys.exit(1 if fallo else 0)

if __name__ == "__main__":
    main()
