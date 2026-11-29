# STATE — testLaboral

Actualizado: 2026-11-27

## En qué estamos
- Agente construido con Constructor (Fase 1, sin entrenar). Bitácora en la entrada #6.
- **Fase actual (decisión de Jose): estructura del agente** — políticas, restricciones y skills. No se pasa a la solución hasta que Jose lo pida.
- Hecho el 2026-11-27: `flujos/` → 9 skills en `.claude/skills/`; `politicas/` (autonomía y código); `conocimiento/arquitectura.md` (análisis completo del sistema); datos de tareas en `conocimiento/tareas/`.
- Repo de la prueba clonado con la cuenta personal en `prueba-lexcore-edwin-mogollon/`, rama `main`, sin cambios.
- Plazo: ASSUMPTION entrega ≤ 2026-12-01 (5 días naturales desde el commit inicial del 2026-11-26).
- Agente publicado en github.com/eJme1992/prueba-lexcore-edwin-mogollon-agent (público).

## Tareas
| Tarea | Estado |
|---|---|
| Proyecto corriendo en local | HECHO en Docker (PHP 8.4.28, receta en el proyecto): suite en verde (5), bug reproducido (150000). `herramientas/lexcore.sh` |
| Tarea 1 · SOP-114 ingresos | LISTA (sin commit; los commits los hace Jose): Repository + Strategy + DI, período validado; 23 tests en verde, Pint en verde en todo el proyecto; SOLUCION.md §Tarea 1 completa |
| Tarea 2 · cobertura | IMPLEMENTADA sin commit (los commits los hace Jose): D1–D10; 50 tests en verde (80 aserciones); SOLUCION.md §Tarea 2 completa |
| Tarea 3 · criterio | HECHA: C + filtro de B (Jose); respuesta de 214 palabras; plan de implementación publicado (no se implementa); aviso diario confirmado |
| SOLUCION.md | creada: intro (agente + Confluence), cómo correr, Tarea 1 completa; T2 y T3 "en curso" |
| PR | pendiente (paso final) |
| Defensa | pendiente |

## Abierto (lo decide Jose)
- Hook de suite en verde antes de cada commit del repo de la prueba (explicado, sin decidir).
- `composer update`: de "preguntar" a "prohibido" (explicado, sin decidir).
- Commitear y publicar la reestructura del agente (cambios en disco, sin commit).
- PHP 8.4: Homebrew `php@8.4` solo para el proyecto (antes `sudo xcodebuild -license accept`) o Docker.
- Supuestos de la Tarea 2 → `conocimiento/tareas/tarea2.md` §Decisiones.
- Opción de la Tarea 3.
- Trailer `Co-Authored-By` en commits asistidos (propuesta: sí, coherente con la bitácora).

## Paso final (no listarlo a Jose hasta que T1–T3 estén listas)
- Bitácora consolidada en SOLUCION.md y resumida en el PR.
- Rama propia, commits del proyecto (los hace Jose) y PR con los cambios de setup (Docker, PHP del lock).

## Próxima acción
Entorno listo. Pendiente: hook de suite antes de commit (Jose dijo sí, sin aplicar), commit del repo del agente, decisiones D1–D8 y opción de la Tarea 3. Después, Tarea 1 con la skill `depurar`.

## Siguiente
Las tres tareas están resueltas. Paso final en curso: agente subido a GitHub y bitácora en SOLUCION.md (hecho); permisos verificados (eJme1992 con push); rama solucion/edwin-mogollon con 9 commits, verificada. Push y PR hechos con aprobación de Jose: https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/pull/1. Siguiente: preparar la defensa en vivo (skill defensa) cuando Jose lo pida.
