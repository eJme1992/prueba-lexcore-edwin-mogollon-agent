# Análisis — prueba técnica LexCore

> [!INFO] Qué es esta documentación
> El análisis que se hizo **antes de escribir una línea de código** de la prueba técnica de
> LexCore (Laravel 13 + Vue). Lo preparó el agente **testLaboral** (Claude Code) y lo revisó
> y decidió Jose. Sirve para entender el sistema recibido y qué pide la prueba, y deja a la
> vista las decisiones que faltan.

## Cómo leer estas páginas

| Ícono | Significa | | Etiqueta | Significa |
|---|---|---|---|---|
| ✅ | funciona / hecho | | {{estado:CONFIRMED}} | leído en el código o ejecutado |
| ⚠️ | riesgo o trampa | | {{estado:LIKELY}} | muy probable, sin verificar |
| 🔴 | bug | | {{estado:ASSUMPTION}} | supuesto nuestro |
| 🧩 | decisión pendiente | | {{estado:PENDIENTE}} | lo decide Jose |
| 🧪 | test | | {{estado:DECIDIDO}} | ya decidido |
| 🔒 | seguridad | | | |

Cada sección abre con un dibujo o una tabla y un resumen corto. El detalle técnico para
seniors está en los bloques desplegables **"Para seniors"**. Los términos técnicos enlazan al
glosario al pie de cada página.

## El camino completo

![Mapa del proceso, de análisis a defensa](diagramas/mapa.png)

La prueba se resuelve en siete pasos. **Al 28/11 las tres tareas están resueltas**: análisis,
decisiones de negocio, entorno e implementación hechos. La entrega está hecha: rama, commits y Pull Request. El estado al 27/11 se conserva más abajo como registro.

## Las partes del análisis

| Página | Responde | Para quién |
|---|---|---|
| 🛠️ [Análisis técnico del repo](confluence:Análisis técnico del repo) | ¿Qué sistema nos dieron? Stack, entorno, capas, datos, frontend y 12 riesgos | quien vaya a tocar el código |
| 📋 [Análisis de la tarea](confluence:Análisis de la tarea) | ¿Qué pide la prueba? Las 3 tareas, sus trampas y las decisiones pendientes | quien vaya a resolver o evaluar la prueba |
| 🔎 [Tarea 2 · Investigación de decisiones de negocio](confluence:Tarea 2 · Investigación de decisiones de negocio) | ¿Por qué se decidió cada ambigüedad de la Tarea 2? Otros sistemas, Laravel y marco de México 2026 | quien quiera revisar o cambiar una decisión de negocio |
| 🧩 [Tarea 2 · Diseño de la solución](confluence:Tarea 2 · Diseño de la solución) | ¿Cómo se construye la Tarea 2? Árbol de componentes, árbol de métodos, contrato, front y pruebas | quien vaya a implementar o revisar el código |
| 📐 [Tarea 3 · Plan de implementación](confluence:Tarea 3 · Plan de implementación) | ¿Cómo se implementaría la opción elegida? Archivos, infraestructura, colas, concurrencia, pruebas de carga y criterios de aceptación | quien vaya a implementar el aviso nocturno |
| 🤖 [Bitácora de IA](confluence:Bitácora de IA) | ¿Qué se le pidió a la IA y qué se aceptó, corrigió o rechazó? | quien evalúe el criterio con el que se usó la IA |
| ⚙️ [Cómo funciona el agente testLaboral](confluence:Cómo funciona el agente testLaboral) | ¿Cómo trabaja el agente? Reglas, skills, permisos, barreras, memoria y mapa de archivos | quien quiera entender o reutilizar el agente |

## Estado al 28/11/2026

| Frente | Estado | Nota |
|---|---|---|
| Tarea 1 · bug de ingresos | {{estado:HECHO}} | el dashboard devuelve 120.000 (neto); el estado de cuenta conserva el bruto (CONT-201); 23 tests |
| Tarea 2 · cobertura | {{estado:HECHO}} | decisiones D1–D10 de Jose; back, endpoint, badge y 28 tests |
| Tarea 3 · pregunta de criterio | {{estado:HECHO}} | Jose eligió C con el filtro de B; respuesta en una cuartilla y plan de implementación |
| Suite completa | {{estado:HECHO}} | 50 tests en verde (80 aserciones), Pint en verde |
| Entrega | {{estado:HECHO}} | rama `solucion/edwin-mogollon`, 9 commits y [Pull Request #1](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/pull/1) |

## Estado al 27/11/2026 (registro)

| Frente | Estado | Nota |
|---|---|---|
| Análisis técnico y de la tarea | {{estado:HECHO}} | estas páginas |
| Proyecto corriendo en local | {{estado:HECHO}} | en Docker con PHP 8.4.28, sin tocar el lock |
| Tarea 1 · bug de ingresos | {{estado:TODO}} | causa confirmada ejecutando (150.000), sin corregir |
| Tarea 2 · cobertura | {{estado:PENDIENTE}} | 8 decisiones de negocio (D1–D8) |
| Tarea 3 · pregunta de criterio | {{estado:PENDIENTE}} | la opción la elige Jose |

> [!NOTE] Decisiones
> Las decisiones de la Tarea 2 (D1–D10) y la opción de la Tarea 3 las tomó Jose: el análisis las
> preparó con opciones y consecuencias. Detalle en [Análisis de la tarea](confluence:Análisis de la tarea).

## Links

- Repo de la prueba: https://github.com/pjvgit/prueba-lexcore-edwin-mogollon
- Repo del agente (reglas, skills, bitácora de IA): https://github.com/eJme1992/prueba-lexcore-edwin-mogollon-agent
