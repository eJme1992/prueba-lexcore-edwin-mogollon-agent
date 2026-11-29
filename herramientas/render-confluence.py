#!/usr/bin/env python3
"""Convierte Markdown extendido en una página de Confluence (formato storage, XHTML).

Uso: render-confluence.py <salida.html> <a.md> [b.md ...]      (requiere el módulo `markdown`)

Además del Markdown normal (tablas, listas, código), entiende (ver la skill `informe`):
  > [!INFO] Título        panel azul    (también TIP verde, NOTE violeta, WARNING rojo)
  > [!EXPAND] Título      sección desplegable (detalle para seniors)
  > texto del panel...    (cada línea del bloque empieza con ">")
  {{toc}}                 índice de la página
  {{estado:CONFIRMED}}    etiqueta de color; {{estado:TEXTO|Red}} fija el color
  {#ancla}                ancla (p. ej. en el glosario); [texto](#ancla) enlaza a ella
  [texto](confluence:Título de otra página)   link a otra página del espacio
  ![alt](diagramas/x.png) imagen adjunta: se lista en <salida.html>.adjuntos para subirla
Confluence ya muestra el título de la página: se quita el primer h1.
"""
import html as H, json, re, sys
from pathlib import Path
try:
    import markdown
except ImportError:
    sys.exit("ERROR: falta el módulo markdown (pip install markdown)")

PANEL = {"INFO": "info", "TIP": "tip", "NOTE": "note", "WARNING": "warning"}
COLOR = {"CONFIRMED": "Green", "LIKELY": "Yellow", "ASSUMPTION": "Blue", "UNKNOWN": "Grey",
         "PENDIENTE": "Purple", "DECIDIDO": "Green", "ALTO": "Red", "MEDIO": "Yellow", "BAJO": "Green",
         "BLOQUEADO": "Red", "HECHO": "Green", "TODO": "Grey"}
macros, adjuntos = [], []
CABECERA = re.compile(r"^>\s*\[!(INFO|TIP|NOTE|WARNING|EXPAND)\]\s*(.*)$")


def guardar(xhtml):
    macros.append(xhtml)
    return f"@@M{len(macros) - 1}@@"


def macro(nombre, params=None, cuerpo=None):
    p = "".join(f'<ac:parameter ac:name="{k}">{H.escape(v)}</ac:parameter>' for k, v in (params or {}).items())
    c = f"<ac:rich-text-body>{cuerpo}</ac:rich-text-body>" if cuerpo is not None else ""
    return f'<ac:structured-macro ac:name="{nombre}">{p}{c}</ac:structured-macro>'


def en_linea(t):
    t = t.replace("{{toc}}", guardar(macro("toc", {"maxLevel": "2"})))

    def estado(m):
        txt, _, col = m.group(1).partition("|")
        return guardar(macro("status", {"colour": col or COLOR.get(txt.upper(), "Grey"), "title": txt}))
    t = re.sub(r"\{\{estado:([^}]+)\}\}", estado, t)
    t = re.sub(r"\{#([\w-]+)\}", lambda m: guardar(macro("anchor", {"": m.group(1)})), t)

    def imagen(m):
        adjuntos.append(m.group(2))
        nombre = Path(m.group(2)).name
        return guardar(f'<ac:image ac:align="center" ac:width="860" ac:alt="{H.escape(m.group(1))}">'
                       f'<ri:attachment ri:filename="{H.escape(nombre)}" /></ac:image>')
    t = re.sub(r"!\[([^\]]*)\]\(([^)\s]+\.(?:png|jpg|jpeg|svg|gif))\)", imagen, t)

    def link(m):
        texto, dest = m.group(1), m.group(2)
        cuerpo = f"<ac:plain-text-link-body><![CDATA[{texto}]]></ac:plain-text-link-body>"
        if dest.startswith("#"):
            return guardar(f'<ac:link ac:anchor="{H.escape(dest[1:])}">{cuerpo}</ac:link>')
        return guardar(f'<ac:link><ri:page ri:content-title="{H.escape(dest[11:])}" />{cuerpo}</ac:link>')
    return re.sub(r"\[([^\]]+)\]\((#[\w-]+|confluence:[^)]+)\)", link, t)


def separar_bloques(texto):
    """Markdown estricto: una lista o tabla pegada a un párrafo no se reconoce; se separa."""
    out, previa = [], ""
    for l in texto.splitlines():
        bloque = re.match(r"\s*([-*] |\d+\. |\|)", l)
        previa_bloque = re.match(r"\s*([-*] |\d+\. |\|)", previa) or previa.startswith("  ")
        if bloque and previa.strip() and not previa_bloque:
            out.append("")
        out.append(l)
        previa = l
    return "\n".join(out)


def unir_lineas(x):
    """Confluence muestra cada salto de linea dentro de un parrafo como un corte duro. El Markdown
    fuente se escribe en lineas de ~100 caracteres: se unen dentro de p, li, td y th (no en pre)."""
    pres = []
    x = re.sub(r"<pre>.*?</pre>", lambda m: pres.append(m.group(0)) or f"@@PRE{len(pres) - 1}@@", x, flags=re.S)
    def una(m):
        return "<" + m.group(1) + ">" + re.sub(r"\s*\n\s*", " ", m.group(2)) + "</" + m.group(1) + ">"
    x = re.sub(r"<(p|li|td|th)>(.*?)</\1>", una, x, flags=re.S)
    return re.sub(r"@@PRE(\d+)@@", lambda m: pres[int(m.group(1))], x)


def render(texto):
    lineas, out, i = texto.splitlines(), [], 0
    while i < len(lineas):
        m = CABECERA.match(lineas[i])
        if not m:
            out.append(lineas[i]); i += 1; continue
        tipo, titulo, cuerpo = m.group(1), m.group(2).strip(), []
        i += 1
        while i < len(lineas) and lineas[i].startswith(">") and not CABECERA.match(lineas[i]):
            cuerpo.append(re.sub(r"^>\s?", "", lineas[i])); i += 1
        interior = render("\n".join(cuerpo))
        if tipo == "EXPAND":
            x = macro("expand", {"title": titulo or "Ver detalle"}, interior)
        else:
            x = macro(PANEL[tipo], {"title": titulo} if titulo else {}, interior)
        out += ["", guardar(x), ""]
    md = en_linea(separar_bloques("\n".join(out)))
    return unir_lineas(markdown.markdown(md, extensions=["tables", "fenced_code", "sane_lists"], output_format="xhtml"))


def restaurar(x):
    for _ in range(5):  # macros anidadas
        x = re.sub(r"<p>(@@M\d+@@)</p>", r"\1", x)
        x = re.sub(r"@@M(\d+)@@", lambda m: macros[int(m.group(1))], x)
    return x


if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    fuentes = [Path(f) for f in sys.argv[2:]]
    texto = re.sub(r"<!--.*?-->", "", "\n\n".join(f.read_text() for f in fuentes), flags=re.S)
    salida = restaurar(render(texto))
    salida = re.sub(r"^\s*<h1>.*?</h1>\s*", "", salida, count=1, flags=re.S)
    dest = Path(sys.argv[1]); dest.write_text(salida)
    base = fuentes[0].parent
    rutas = [str((base / a).resolve().relative_to(dest.parent.resolve())) for a in dict.fromkeys(adjuntos)]
    faltan = [r for r in rutas if not (dest.parent / r).exists()]
    Path(str(dest) + ".adjuntos").write_text(json.dumps(rutas, indent=1) + "\n")
    print(f"ok: {dest} ({len(salida)} caracteres, {len(rutas)} adjuntos)")
    if faltan:
        sys.exit(f"ERROR: faltan imágenes: {faltan}")
