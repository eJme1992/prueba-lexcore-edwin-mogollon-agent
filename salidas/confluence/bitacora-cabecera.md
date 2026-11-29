# Bitácora de IA

> [!INFO] Qué es
> El registro de cómo trabajé con IA en la prueba técnica de LexCore: **qué le pedí, qué
> sugirió, qué acepté, qué corregí y qué rechacé, con el porqué**. Se escribe mientras se
> trabaja, nunca al final, y solo con intercambios reales. Fuente:
> [`datos/bitacora-ia.md`](https://github.com/eJme1992/prueba-lexcore-edwin-mogollon-agent/blob/main/datos/bitacora-ia.md)
> en el repo del agente.

## Cómo va

![Decisiones por tipo](diagramas/bitacora.png)

La mayor parte del valor está en los **rechazos justificados** (en rojo): son los momentos en
que la IA propuso algo y decidí otra cosa, con un motivo. El conteo es manual, por entrada.

| # | Fecha | Tema | Qué pasó | Resultado |
|---|---|---|---|---|
| 1 | 27/11 | Construir un agente experto antes de tocar código | 2 rechazos, 1 corrección, 3 aceptadas | {{estado:DECIDIDO}} |
| 2 | 27/11 | Primer análisis del código | T1 confirmada ejecutando en la #9; T2 sigue como hipótesis | {{estado:LIKELY}} |
| 3 | 27/11 | Setup: el lock exige PHP 8.4.1 | la IA descartó `composer update`; se resolvió en la #7 | {{estado:DECIDIDO}} |
| 4 | 27/11 | Publicar el agente | rechacé hacerlo privado; error de la IA detectado por las pruebas | {{estado:DECIDIDO}} |
| 5 | 27/11 | El agente primero: es mi entorno de desarrollo | rechacé saltar directo al código | {{estado:DECIDIDO}} |
| 6 | 27/11 | Políticas, skills y análisis del sistema | 2 aceptadas, 1 modificada, premisa corregida | {{estado:DECIDIDO}} |
| 7 | 27/11 | PHP: se respeta el versionado del sistema | descarté tocar `composer.json`; política nueva | {{estado:DECIDIDO}} |
| 8 | 27/11 | Herramientas y documentación: Confluence | 2 rechazos, 1 corrección, 3 errores de la IA corregidos | {{estado:DECIDIDO}} |
| 9 | 27/11 | El proyecto corre en Docker con PHP 8.4 | Docker aceptado; corregí dónde va la receta; 2 errores de la IA | {{estado:HECHO}} |
| 10 | 28/11 | Tarea 1: Repository + Strategy | rechacé los dos métodos; definí la arquitectura; acepté el período por mes | {{estado:HECHO}} |
| 11 | 28/11 | Revisión de la Tarea 1 contra el evaluador | 2 rechazos (mantener `user()` y el prefijo `I`), 1 aceptada, 1 error de la IA | {{estado:HECHO}} |
| 12 | 28/11 | Dashboard sin período y Pint | 1 rechazo (Pint en el mismo commit), 1 aceptada (no implementar período) | {{estado:HECHO}} |
| 13 | 28/11 | Tarea 1 lista: período validado y comentarios | 1 aceptada (4 correcciones), 1 error de la IA | {{estado:HECHO}} |
| 14 | 28/11 | Tarea 2: investigación de D1–D8 (México 2026) | 8 recomendaciones con fuentes | {{estado:HECHO}} |
| 15 | 28/11 | Tarea 2: decisiones D1–D8 | 6 aceptadas, D4 corregida (rechacé la bandera), D2 era una trampa falsa (error de la IA) | {{estado:HECHO}} |
| 16 | 28/11 | D2 cerrada y regla decidida como trabajo nuevo | 1 aceptada, 1 error de la IA (había tocado el diagrama viejo) | {{estado:HECHO}} |
| 17 | 28/11 | Tarea 2: diseño antes de implementar | 3 aceptadas, enum con condición (sin literales), implementación frenada hasta su indicación | {{estado:HECHO}} |
| 18 | 28/11 | Tarea 2 implementada según el diseño | 46 tests en verde; 1 error de la IA atrapado por los tests | {{estado:HECHO}} |
| 19 | 28/11 | Tarea 2 contra el enunciado: seeder en UTC | Jose elige B ("las horas deben coincidir"); 2 errores de la IA, uno atrapado por el test | {{estado:HECHO}} |
| 20 | 28/11 | Tarea 3: criterio de Jose y plan de implementación | Jose elige C + filtro de B con argumento propio; 5 aportes de la IA aceptados | {{estado:HECHO}} |
| 21 | 28/11 | Tarea 3: la respuesta no entraba en una cuartilla | 1 error de la IA (medida de cuartilla); versión de 214 palabras aprobada | {{estado:HECHO}} |
| 22 | 28/11 | Revisión final de las tres tareas | 4 hallazgos de la IA; Jose decide D10 y confirma el aviso diario | {{estado:HECHO}} |
| 23 | 28/11 | Prueba funcional en local, back y front | todo según lo esperado; el badge real probado en Chrome | {{estado:HECHO}} |
| 24 | 28/11 | Jobs con una cola y un worker reales | todo DONE, incluido un job del código anterior; 2 errores del banco de la IA | {{estado:HECHO}} |
| 25 | 28/11 | Página "Cómo funciona el agente testLaboral" | 4 diagramas; corte de línea en Confluence detectado al verificar | {{estado:HECHO}} |
| 26 | 28/11 | Cortes de línea en todas las páginas | render corregido con OK de Jose; 1 error de la IA atrapado por los tests | {{estado:HECHO}} |
| 27 | 28/11 | Bitácora dentro de SOLUCION.md y push del agente | tabla de 14 entradas con link a la completa; agente al día en GitHub | {{estado:HECHO}} |
| 28 | 28/11 | Paso final: rama, commits y descripción del PR | 9 commits verificados en una copia, suite en verde en cada uno | {{estado:HECHO}} |
| 29 | 28/11 | Commits en el repo real y verificación de la rama | 9 commits sin push; suite, Pint y endpoints en verde | {{estado:HECHO}} |
| 30 | 28/11 | Push único y Pull Request | PR #1 abierto contra main con 9 commits | {{estado:HECHO}} |

> [!TIP] Por qué hay tantas entradas antes del código
> Primero quise que el agente manejara herramientas y documentara con claridad: si se puede
> escribir el problema, se tiene más de la mitad del trabajo para resolverlo. Desde la #9 el
> proyecto corre; la #10 es la primera tarea resuelta.

## Registro completo

