# prueba-lexcore-edwin-mogollon-agent

Agente de IA que armé para resolver la prueba técnica de LexCore (Laravel 13 + Vue). La
solución vive en el repo de la prueba; acá está **cómo trabajé con IA**: las reglas que le
puse, los procedimientos que sigue y la bitácora de lo que le pedí, lo que acepté y lo que
rechacé.

## Por qué un agente y no "resolvé la prueba"

La prueba evalúa criterio, no velocidad. Por eso no le pedí a una IA que la resolviera:
construí un agente con reglas explícitas sobre qué puede decidir solo y qué no.

- **Los supuestos de negocio los decido yo.** Ante una ambigüedad (la regla de cobertura
  admite al menos ocho interpretaciones) el agente presenta opciones y consecuencias, y elijo.
- **Nada sin test.** Antes de tocar algo que funciona escribe el test de regresión (p. ej. el
  bruto que necesita contabilidad, antes de arreglar el total del dashboard).
- **La bitácora se escribe mientras se trabaja**, solo con intercambios reales, y registra los
  rechazos con su motivo.
- **No hace merge, ni push a `main` ni force push**; me pide OK antes de publicar.

## Cómo lo construí

Con **Constructor**, mi taller personal para diseñar agentes. Cada agente pasa por el mismo
ciclo: especificación (objetivo verificable, qué NO hace, métricas con umbral numérico,
riesgos) → construcción → entrenamiento con casos reales → evaluación → retro. Esta es la
entrada #1 de la bitácora.

## Estructura

| Ruta | Qué es |
|---|---|
| `AGENT.md` | Instrucciones del agente: rol, tres reglas y mapa. Lo único que carga siempre. `CLAUDE.md`, `AGENTS.md` y `GEMINI.md` apuntan a este archivo, así funciona igual con Claude Code, Codex o Gemini |
| `politicas/` | `autonomia.md` (qué decide solo, qué me pregunta, qué nunca) y `codigo.md` (cómo se escribe código en este proyecto, derivado del código existente) |
| `.claude/skills/` | Procedimientos reutilizables, uno por tipo de trabajo: `entorno`, `analisis`, `depurar`, `desarrollar`, `revisar`, `decidir`, `informe` (informes visuales para Confluence), `bitacora`, `entregar`, `defensa`. Codex los lee por `.agents/skills` |
| `conocimiento/` | Lo que sabe del proyecto: `arquitectura.md` (análisis completo del sistema: stack, infra, capas, datos, front, riesgos), `prueba.md` (enunciado y trampas) y `tareas/` (datos de cada tarea y del setup) |
| `datos/bitacora-ia.md` | **Bitácora de IA viva** (se consolida en `SOLUCION.md` del repo de la prueba) |
| `datos/decisiones.md` | Las decisiones que tomé yo, con su motivo |
| `eval/casos.yaml` | Casos con los que se evalúa al agente, escritos antes de que trabaje |
| `herramientas/` | `setup-local.sh` (levanta el proyecto según el README), `git-personal.sh` (git/PR con mi cuenta personal), `confluence.py` + `render-confluence.py` (publican documentación en mi Confluence personal), con sus pruebas en `eval/pruebas/` |
| `salidas/` | Lo que produce el agente para publicar, p. ej. `salidas/confluence/` (análisis en Markdown y su HTML para Confluence) |
| `STATE.md` | En qué estado está el trabajo y qué sigue |

La separación es deliberada: las **skills** dicen cómo se trabaja y servirían en cualquier
proyecto Laravel; **conocimiento** dice qué es este proyecto; **políticas** fijan los límites.

El repo de la prueba se clona dentro de esta carpeta (`prueba-lexcore-edwin-mogollon/`) y no
se versiona acá.

## Usarlo

```bash
git clone https://github.com/eJme1992/prueba-lexcore-edwin-mogollon-agent.git
cd prueba-lexcore-edwin-mogollon-agent
git clone https://github.com/pjvgit/prueba-lexcore-edwin-mogollon.git
herramientas/setup-local.sh          # necesita PHP >= 8.4.1 (lo exige composer.lock)
eval/pruebas/test-herramientas.sh    # pruebas de las herramientas
```
Después se abre la carpeta en VS Code con Claude Code (o Codex / Gemini) y el agente arranca
leyendo `AGENT.md` y `STATE.md`.

— Edwin Mogollón
