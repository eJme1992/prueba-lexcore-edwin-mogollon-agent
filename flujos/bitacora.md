# Flujo · bitácora de IA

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
