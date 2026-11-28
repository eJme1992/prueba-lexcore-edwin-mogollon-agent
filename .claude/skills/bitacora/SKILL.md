---
name: bitacora
description: Registrar en datos/bitacora-ia.md un intercambio real con una IA (qué se pidió, qué sugirió, qué se aceptó, modificó o rechazó y por qué). Usar apenas ocurre, nunca al final ni de memoria.
---
# Bitácora de IA

Es un entregable evaluado. Lo que la hace buena: **rechazos justificados** y trazabilidad.

## Cuándo se escribe
Durante, apenas pasa algo que la cumple: Jose (o el agente en su nombre) le pide algo a una
IA y la sugerencia se acepta, se modifica o se rechaza. No al final, no de memoria.

## Formato (en `datos/bitacora-ia.md`, append-only, numerado)
```
### #N · AAAA-MM-DD · <tarea o tema>
- **Herramienta:** <Claude Code / Constructor / testLaboral / ChatGPT / Copilot…>
- **Pedido:** qué se le pidió, en una o dos líneas.
- **Sugerencia:** qué propuso.
- **Decisión:** aceptada | modificada | rechazada.
- **Por qué:** el criterio, con la evidencia (test, línea de código, regla del README).
```

## Reglas
- Solo intercambios reales. Si no pasó, no se escribe. Si no te acordás del detalle, no lo
  inventes: escribí lo que sí sabés.
- Registrá también lo que propuso el agente y Jose rechazó, y lo que el agente descartó
  verificando (p. ej. un arreglo que un test demostró incorrecto).
- Al consolidar en SOLUCION.md podés agrupar entradas menores, sin cambiar decisiones ni
  motivos. Al PR va un resumen (5–8 líneas).

## Publicación en Confluence (página "Bitácora de IA", hija de "Desarrollo de software")
Cada entrada nueva se refleja en la página:
1. En `salidas/confluence/bitacora-cabecera.md`, agregar la fila de la entrada a la tabla
   "Cómo va" y, si cambian los conteos, actualizar `diagramas/bitacora.py` y regenerar el PNG.
2. `sed '1d' datos/bitacora-ia.md > salidas/confluence/bitacora-cuerpo.md`
3. Render: `herramientas/render-confluence.py bitacora.html bitacora-cabecera.md bitacora-cuerpo.md`
   (desde `salidas/confluence/`).
4. Publicar desde la Mac (skill `informe`):
   `herramientas/confluence.py publicar "Bitácora de IA" salidas/confluence/bitacora.html --padre "Desarrollo de software"`
