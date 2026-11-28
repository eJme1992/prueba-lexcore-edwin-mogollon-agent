#!/usr/bin/env python3
"""Publica páginas en el Confluence personal de Jose (API v2), creando o actualizando por título.

Credenciales: fila `confluence` de credenciales.local.md (local, ignorado por git):
user = email, token = API token, otros = "clave=valor; ..." con api_v2, wiki, space_id.
Solo biblioteca estándar. El token nunca se imprime.

Uso:
  confluence.py publicar <titulo> <archivo.html> [--padre <titulo>] [--si-no-existe] [--dry-run]
  (--si-no-existe: si la página ya existe no la toca; sirve para no pisar una página padre)
  confluence.py verificar
El archivo es HTML en formato storage de Confluence (lo genera herramientas/render-confluence.py).
Si existe <archivo.html>.adjuntos (lista JSON de rutas), sube esas imágenes como adjuntos de la
página (crea o reemplaza por nombre; API v1). Si el adjunto ya existe con el mismo tamaño, no se
vuelve a subir (evita versiones inútiles y errores 500 del servidor al resubir).

Rutas de red (2026-11-27): el proxy del entorno del agente (contenedor y VM) bloquea
atlassian.net (403). El agente corre este script en la Mac de Jose con Desktop Commander
(red de la Mac, sin proxy, sin tomar el navegador); verificado con `verificar` y `publicar`.
"""
import base64, json, mimetypes, sys, urllib.error, urllib.parse, urllib.request, uuid
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
CRED = RAIZ / "credenciales.local.md"


def credenciales():
    if not CRED.exists():
        sys.exit(f"ERROR: falta {CRED.name} (ver politicas/autonomia.md §Credenciales)")
    for linea in CRED.read_text().splitlines():
        celdas = [c.strip() for c in linea.strip().strip("|").split("|")]
        if len(celdas) >= 5 and celdas[0] == "confluence":
            otros = dict(kv.strip().split("=", 1) for kv in celdas[4].split(";") if "=" in kv)
            return {"user": celdas[1], "token": celdas[3], **otros}
    sys.exit("ERROR: no hay fila 'confluence' en credenciales.local.md")


class Confluence:
    def __init__(self, c):
        self.api, self.wiki, self.space = c["api_v2"].rstrip("/"), c["wiki"].rstrip("/"), c["space_id"]
        self.api_v1 = c["api_v1"].rstrip("/")
        self.auth = "Basic " + base64.b64encode(f"{c['user']}:{c['token']}".encode()).decode()

    def _req(self, metodo, ruta, datos=None):
        req = urllib.request.Request(self.api + ruta, method=metodo,
                                     data=json.dumps(datos).encode() if datos is not None else None,
                                     headers={"Authorization": self.auth, "Accept": "application/json",
                                              "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=30) as r:
                return json.loads(r.read() or b"{}")
        except urllib.error.HTTPError as e:
            sys.exit(f"ERROR {e.code} en {metodo} {ruta}: {e.read().decode(errors='ignore')[:300]}")

    def adjuntar(self, page_id, ruta):
        limite = uuid.uuid4().hex
        tipo = mimetypes.guess_type(ruta.name)[0] or "application/octet-stream"
        cuerpo = (f"--{limite}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"{ruta.name}\"\r\n"
                  f"Content-Type: {tipo}\r\n\r\n").encode() + ruta.read_bytes() + (
                  f"\r\n--{limite}\r\nContent-Disposition: form-data; name=\"minorEdit\"\r\n\r\ntrue"
                  f"\r\n--{limite}--\r\n").encode()
        req = urllib.request.Request(f"{self.api_v1}/content/{page_id}/child/attachment", method="PUT", data=cuerpo,
                                     headers={"Authorization": self.auth, "X-Atlassian-Token": "no-check",
                                              "Content-Type": f"multipart/form-data; boundary={limite}"})
        try:
            with urllib.request.urlopen(req, timeout=60):
                print(f"   adjunto: {ruta.name}")
        except urllib.error.HTTPError as e:
            sys.exit(f"ERROR {e.code} al adjuntar {ruta.name}: {e.read().decode(errors='ignore')[:300]}")

    def buscar(self, titulo):
        q = urllib.parse.urlencode({"space-id": self.space, "title": titulo, "status": "current"})
        res = self._req("GET", f"/pages?{q}").get("results", [])
        return res[0] if res else None

    def publicar(self, titulo, html, padre=None, si_no_existe=False, adjuntos=()):
        padre_id = None
        if padre:
            p = self.buscar(padre)
            if not p:
                sys.exit(f"ERROR: no existe la página padre '{padre}' en el espacio {self.space}")
            padre_id = p["id"]
        cuerpo = {"representation": "storage", "value": html}
        actual = self.buscar(titulo)
        if actual and si_no_existe:
            print(f"ok: '{titulo}' ya existe, no se modifica (id {actual['id']})")
            return
        if actual:
            pag = self._req("GET", f"/pages/{actual['id']}")
            datos = {"id": actual["id"], "status": "current", "title": titulo, "body": cuerpo,
                     "version": {"number": pag["version"]["number"] + 1, "message": "testLaboral"}}
            if padre_id:
                datos["parentId"] = padre_id
            r, accion = self._req("PUT", f"/pages/{actual['id']}", datos), "actualizada"
        else:
            datos = {"spaceId": self.space, "status": "current", "title": titulo, "body": cuerpo}
            if padre_id:
                datos["parentId"] = padre_id
            r, accion = self._req("POST", "/pages", datos), "creada"
        existentes = {a["title"]: a.get("fileSize") for a in
                      self._req("GET", f"/pages/{r['id']}/attachments?limit=250").get("results", [])}
        for ruta in adjuntos:
            if existentes.get(ruta.name) == ruta.stat().st_size:
                print(f"   adjunto sin cambios: {ruta.name}")
                continue
            self.adjuntar(r["id"], ruta)
        print(f"ok: '{titulo}' {accion} → {self.wiki}{r.get('_links', {}).get('webui', '')}")


def main(a):
    if not a or a[0] not in ("publicar", "verificar"):
        sys.exit(__doc__)
    c = credenciales()
    if a[0] == "verificar":
        print("ok:", Confluence(c)._req("GET", f"/spaces/{c['space_id']}").get("name"))
        return
    if len(a) < 3:
        sys.exit(__doc__)
    titulo, archivo = a[1], Path(a[2])
    padre = a[a.index("--padre") + 1] if "--padre" in a else None
    html = archivo.read_text()
    manifiesto = Path(str(archivo) + ".adjuntos")
    adjuntos = [archivo.parent / r for r in json.loads(manifiesto.read_text())] if manifiesto.exists() else []
    faltan = [str(r) for r in adjuntos if not r.exists()]
    if faltan:
        sys.exit(f"ERROR: faltan adjuntos: {faltan}")
    if "--dry-run" in a:
        print(f"dry-run: publicaría '{titulo}' ({len(html)} caracteres, {len(adjuntos)} adjuntos)"
              + (f" bajo '{padre}'" if padre else "") + f" en el espacio {c['space_id']}")
        return
    Confluence(c).publicar(titulo, html, padre, "--si-no-existe" in a, adjuntos)


if __name__ == "__main__":
    main(sys.argv[1:])
