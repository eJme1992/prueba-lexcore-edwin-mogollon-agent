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

La prueba se resuelve en siete pasos. **El análisis (1) y el entorno (3) están hechos**; ahora
faltan las decisiones de negocio (2), que se toman antes de programar porque cambian qué se
construye y cómo se prueba.

## Las partes del análisis

| Página | Responde | Para quién |
|---|---|---|
| 🛠️ [Análisis técnico del repo](confluence:Análisis técnico del repo) | ¿Qué sistema nos dieron? Stack, entorno, capas, datos, frontend y 12 riesgos | quien vaya a tocar el código |
| 📋 [Análisis de la tarea](confluence:Análisis de la tarea) | ¿Qué pide la prueba? Las 3 tareas, sus trampas y las decisiones pendientes | quien vaya a resolver o evaluar la prueba |
| 🔎 [Tarea 2 · Investigación de decisiones de negocio](confluence:Tarea 2 · Investigación de decisiones de negocio) | ¿Por qué se decidió cada ambigüedad de la Tarea 2? Otros sistemas, Laravel y marco de México 2026 | quien quiera revisar o cambiar una decisión de negocio |
| 🧩 [Tarea 2 · Diseño de la solución](confluence:Tarea 2 · Diseño de la solución) | ¿Cómo se construye la Tarea 2? Árbol de componentes, árbol de métodos, contrato, front y pruebas | quien vaya a implementar o revisar el código |

## Estado al 27/11/2026 (actualizado)

| Frente | Estado | Nota |
|---|---|---|
| Análisis técnico y de la tarea | {{estado:HECHO}} | estas páginas |
| Proyecto corriendo en local | {{estado:HECHO}} | en Docker con PHP 8.4.28, sin tocar el lock |
| Tarea 1 · bug de ingresos | {{estado:TODO}} | causa confirmada ejecutando (150.000), sin corregir |
| Tarea 2 · cobertura | {{estado:PENDIENTE}} | 8 decisiones de negocio (D1–D8) |
| Tarea 3 · pregunta de criterio | {{estado:PENDIENTE}} | la opción la elige Jose |

> [!NOTE] Lo que falta decidir
> Las decisiones D1–D8 de la Tarea 2 y la opción de la Tarea 3 son de Jose: el análisis las
> prepara con opciones y consecuencias, pero no las toma. Detalle en
> [Análisis de la tarea](confluence:Análisis de la tarea).

## Links

- Repo de la prueba: https://github.com/pjvgit/prueba-lexcore-edwin-mogollon
- Repo del agente (reglas, skills, bitácora de IA): https://github.com/eJme1992/prueba-lexcore-edwin-mogollon-agent
