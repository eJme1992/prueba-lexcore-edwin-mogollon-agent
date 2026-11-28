---
name: analisis
description: Analizar un sistema o un área del código antes de tocarla (arquitectura, datos, infraestructura, frontend, riesgos). Usar al recibir un proyecto, al empezar una tarea en una zona desconocida o cuando Jose pide entender cómo funciona algo.
---
# Análisis de sistema

Objetivo: un mapa con evidencia que permita cambiar el código sin sorpresas. El resultado
vive en `conocimiento/arquitectura.md` (sistema) o en `conocimiento/tareas/<tarea>.md`.

1. **Inventario.** Listá todos los archivos versionados. Leé el README del proyecto primero:
   es la fuente de mayor autoridad.
2. **Recorré por capas**, en este orden: dependencias y versiones reales (el lock, no el
   manifiesto) · infraestructura y configuración (`.env.example`, `config/`, Docker, CI) ·
   rutas → controllers → services → modelos → migraciones → seeders · jobs, comandos y
   scheduler · frontend (build, componentes, cómo se montan) · tests y qué verifican de verdad.
3. **Convenciones.** Anotá cómo resuelve el código lo que ya resuelve (capas, nombres,
   unidades, formatos de respuesta). Son la base de `politicas/codigo.md`.
4. **Consumidores.** Para cada pieza que vaya a cambiar, buscá quién la usa (`grep -rn`).
   Un método compartido es un riesgo hasta que se demuestre lo contrario.
5. **Riesgos y deuda**, en tabla: hallazgo · impacto · tarea afectada · evidencia.
6. **Etiquetá todo:** CONFIRMED (leído o ejecutado, decí cuál) · LIKELY · ASSUMPTION ·
   UNKNOWN. Lo que no existe también es un hallazgo ("no hay Docker", "no hay CI").

No proponer arreglos en el análisis: se describen el sistema y los riesgos. Las soluciones
van por `depurar`, `desarrollar` o `decidir`.
