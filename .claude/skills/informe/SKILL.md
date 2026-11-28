---
name: informe
description: Escribir y publicar un informe o documento para personas (análisis, solución, decisión, estado) en Confluence u otro destino. Usar siempre que el resultado lo vaya a leer alguien más que el agente.
---
# Informes visuales (regla de Jose, 2026-11-27)

**Todo informe es visual.** Lo entiende fácil un junior y le sirve a un senior.

## Reglas
1. **Primero el dibujo, después el texto.** Cada sección importante abre con un diagrama, una
   tabla o un esquema, y sigue con 2–4 frases que lo explican. Nada de muros de texto.
2. **Tres capas por sección:**
   - *Resumen* (1–3 líneas, lenguaje simple: qué es y por qué importa).
   - *Detalle* (tabla o lista con la evidencia).
   - *Para seniors* dentro de un desplegable (`> [!EXPAND] Para seniors`): trade-offs,
     riesgos de despliegue, alternativas, referencias al código.
3. **Glosario al final** con ancla por término (`**SoftDeletes** {#g-softdeletes}`). La primera
   vez que aparece un término técnico en el texto, enlaza al glosario: `[SoftDeletes](#g-softdeletes)`.
4. **Links:** a otras páginas (`[texto](confluence:Título)`), a archivos del código y a fuentes.
   Un informe sin links obliga a buscar.
5. **Íconos con significado fijo** (leyenda al inicio del informe):
   ✅ funciona / hecho · ⚠️ riesgo o trampa · 🔴 bug · 🧩 decisión pendiente · 🧪 test ·
   📌 dato clave · 🔒 seguridad · 🚀 despliegue.
6. **Estado de la evidencia con etiquetas de color:** `{{estado:CONFIRMED}}` `{{estado:LIKELY}}`
   `{{estado:ASSUMPTION}}` `{{estado:UNKNOWN}}` `{{estado:PENDIENTE}}`.
7. **Paneles con función fija:** `[!INFO]` contexto · `[!TIP]` recomendación · `[!NOTE]`
   decisión pendiente de Jose · `[!WARNING]` riesgo o trampa.
8. **Resumen ejecutivo al abrir cada problema o tarea** (panel `[!INFO] 📌 Resumen ejecutivo`):
   problema · impacto · causa · solución posible · riesgo si se hace mal · decisión pendiente.
9. **Honesto:** lo que no se verificó se dice; lo que decide Jose no se presenta como decidido.

## Diagramas
- Fuente en Graphviz (`.dot`) junto al informe, en `diagramas/`, para poder editarlos y revisarlos
  en git. Se exportan a PNG: `dot -Tpng -Gdpi=150 x.dot -o x.png`.
- Paleta: azul `#DEEBFF` (componentes), verde `#E3FCEF` (correcto), ámbar `#FFF0B3`
  (riesgo), rojo `#FFEBE6` (bug), violeta `#EAE6FF` (decisión). Fuente DejaVu Sans.
- **Sin emojis de color dentro de los diagramas** (Graphviz los dibuja como cuadrados). Usar
  los símbolos de la fuente: ◆ decisión pendiente · ✘ bug · ✔ correcto · ⚠ riesgo.
- Un diagrama, una idea. Si necesita más de ~12 cajas, partirlo en dos.

## Flujo
1. Escribí en `salidas/<informe>/<pagina>.md` con la sintaxis de
   `herramientas/render-confluence.py` (ver su encabezado).
2. Diagramas en `salidas/<informe>/diagramas/` (`.dot` + `.png`).
3. `herramientas/render-confluence.py <pagina>.html <pagina>.md` (valida XHTML y lista los adjuntos).
4. Publicá con `herramientas/confluence.py publicar` **en la Mac de Jose** (Desktop Commander):
   el proxy del agente bloquea `atlassian.net`. Las imágenes se suben solas como adjuntos.
5. Verificá en Confluence que la página abre, las imágenes se ven y los links funcionan.
