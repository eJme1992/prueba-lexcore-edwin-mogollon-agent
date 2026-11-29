# Cómo funciona el agente testLaboral

> [!INFO] 📌 Resumen ejecutivo
> | Tema | Resumen |
> |---|---|
> | **Qué es** | Un asistente de IA (Claude Code) configurado como un compañero de equipo: tiene reglas, procedimientos, herramientas, memoria y límites escritos en archivos. |
> | **Para qué** | Soporte y desarrollo del proyecto LexCore (Laravel 13 + Vue): analizar, resolver bugs complejos, construir funcionalidades nuevas sobre la estructura existente y documentar. |
> | **Quién decide** | **Jose.** El agente prepara opciones y consecuencias; las decisiones de negocio y de diseño, los commits del proyecto y la entrega son de Jose. |
> | **Qué lo hace confiable** | Tests antes del código, revisión obligatoria, bitácora escrita durante el trabajo (con sus errores) y barreras que frenan aunque el agente se equivoque. |
> | **Dónde vive** | Repo público [eJme1992/prueba-lexcore-edwin-mogollon-agent](https://github.com/eJme1992/prueba-lexcore-edwin-mogollon-agent). |

{{toc}}

## 1. La idea en una frase

Pensalo como un **compañero nuevo con un manual de la empresa**: antes de trabajar lee dónde quedó el equipo (memoria), sigue procedimientos escritos (skills), usa herramientas aprobadas, no puede saltarse ciertos controles (barreras) y deja todo documentado para el siguiente. La diferencia con un chat común es que **nada depende de que "se acuerde"**: todo está en archivos que se pueden leer, revisar y versionar.

**Cómo leer los diagramas:** verde = reglas y procedimientos · gris = herramientas · rojo = barreras y datos sensibles · amarillo = memoria · azul = entradas y salidas.

## 2. Las tres reglas que lo definen

| # | Regla | Por qué importa | Ejemplo real en esta prueba |
|---|---|---|---|
| 1 | **Jose decide los supuestos; el agente los prepara** | la IA no inventa reglas de negocio | Tarea 2: el agente investigó y presentó D1–D10 con opciones; Jose eligió cada una |
| 2 | **La bitácora se escribe durante el trabajo, nunca al final**, con errores y rechazos | una bitácora honesta muestra criterio, no "pureza" | 24 entradas, entre ellas errores del propio agente (un falso positivo en el seeder, una fecha mutable) |
| 3 | **Nada sin test** | lo que funciona no se rompe sin que un test lo avise | cada cambio empezó con tests en rojo; la suite final tiene 50 tests en verde |

## 3. Mapa de archivos

![Mapa de archivos del agente](diagramas/agente-mapa.png)

| Carpeta o archivo | Qué guarda | Lo lee el agente… |
|---|---|---|
| `AGENT.md` | identidad, objetivos, las 3 reglas y el mapa | al empezar cada sesión |
| `CLAUDE.md` · `AGENTS.md` · `GEMINI.md` | la misma entrada para distintos motores de IA (ver `motores.yaml`) | según el motor que se use |
| `politicas/autonomia.md` | qué puede hacer solo y qué necesita aprobación | antes de cualquier acción con efecto |
| `politicas/codigo.md` | cómo se escribe código en LexCore (estructura, datos, tests, estilo) | antes de tocar código |
| `.claude/skills/` | 10 procedimientos paso a paso | al elegir cómo encarar un pedido |
| `.claude/settings.json` | permisos de Claude Code: permitido, preguntar, prohibido | lo aplica Claude Code solo |
| `conocimiento/` | arquitectura del sistema, enunciado y trampas, datos de cada tarea | antes de trabajar en un área |
| `datos/decisiones.md` | cada decisión con fecha y palabras de Jose | al empezar cada sesión |
| `datos/bitacora-ia.md` | qué se pidió a la IA, qué se aceptó, corrigió o rechazó | se escribe durante el trabajo |
| `STATE.md` | dónde quedamos, qué falta, qué mirar con desconfianza | al empezar y al cerrar cada sesión |
| `herramientas/` | scripts para Docker, GitHub y Confluence | cuando hay que ejecutar algo |
| `.constructor/` + pre-commit | control de secretos antes de cada commit | lo ejecuta git solo |
| `eval/` | casos de evaluación, pruebas de las herramientas y banco de prueba funcional | para verificarse |
| `salidas/confluence/` | fuentes de estas páginas (Markdown y diagramas) | al publicar |
| `credenciales.local.md` | credenciales de herramientas, **solo locales** | nunca viaja al repo |
| `prueba-lexcore-edwin-mogollon/` | el proyecto de la prueba, con **su propio git** | es donde se trabaja; el repo del agente lo ignora |

## 4. Cómo trabaja un pedido

![Flujo de un pedido](diagramas/agente-flujo.png)

1. **Lee la memoria** (`STATE.md` y `decisiones.md`) para saber dónde quedó el trabajo.
2. **¿Consulta o cambio?** Si Jose pregunta o repregunta, el agente responde y **no modifica nada** (regla "consultar no es modificar"). Solo cambia ante una instrucción explícita.
3. **Elige la skill** que corresponde al pedido (tabla de la sección 5).
4. **Si hay una decisión de negocio o de diseño**, usa `decidir`: presenta opciones, consecuencias y una recomendación marcada como tal, y **espera** a Jose.
5. **Tests primero**, en rojo: demuestran el problema o describen lo que falta.
6. **Implementa** sobre la estructura existente, en Docker y sin tocar `composer.lock`.
7. **Revisa** con `revisar`: suite completa, Pint, comentarios, literales repetidos, mutaciones (romper el código a propósito para ver que un test falla) y prueba real (endpoints, navegador).
8. **Documenta**: `SOLUCION.md`, Confluence y la bitácora, incluidos sus propios errores.
9. **Cierra**: actualiza `STATE.md` y commitea **solo su propio repo**. Los commits del proyecto los hace Jose.

## 5. Las skills (procedimientos)

| Skill | Cuándo se usa | Qué hace | Dónde se usó en esta prueba |
|---|---|---|---|
| `entorno` | al abrir el proyecto o si algo no arranca | levanta y verifica el entorno (composer install, .env, SQLite, migraciones, suite) | detectó que `composer.lock` exige PHP 8.4.1 y armó la receta Docker |
| `analisis` | antes de tocar un área desconocida | arquitectura, datos, infraestructura, front y riesgos | las páginas de análisis técnico y de la tarea |
| `depurar` | ante un bug, sobre todo los complejos | reproduce, aísla, encuentra la causa y prueba el arreglo | Tarea 1: el dashboard sumaba pagos cancelados |
| `desarrollar` | ante una funcionalidad nueva o a medio hacer | service, endpoint, componente y tests sobre la estructura existente | Tarea 2: cobertura, endpoint y badge |
| `decidir` | ante una ambigüedad de negocio o una elección de diseño | tabla de opciones, recomendación y espera | D1–D10 de la Tarea 2 y la opción de la Tarea 3 |
| `revisar` | antes de mostrar o commitear un cambio | suite, estilo, comentarios, literales, mutaciones | atrapó el seeder en UTC y la fecha mutable |
| `informe` | cuando el resultado lo lee una persona | documento visual con diagramas, tablas y glosario | todas estas páginas |
| `bitacora` | apenas ocurre un intercambio relevante con la IA | entrada numerada: pedido, propuesta, decisión, errores | 24 entradas |
| `entregar` | al commitear, subir una rama o abrir el PR | git con la cuenta personal, sin push a `main` | paso final, pendiente |
| `defensa` | cuando la entrega está lista | prepara la sesión técnica en vivo | pendiente |

## 6. Qué puede hacer solo y qué no

| Acción | ¿Quién aprueba? |
|---|---|
| Leer, analizar, correr tests y artisan, editar el proyecto | nadie: lo hace solo |
| Escribir en `datos/`, `salidas/`, `STATE.md`; commitear su propio repo | nadie |
| Elegir un supuesto de negocio o una opción de arquitectura | **Jose** |
| Cambiar sus propias reglas (`AGENT.md`, `politicas/`, skills, herramientas) | **Jose, explícito** |
| Commitear el proyecto de la prueba | **Jose lo hace él** |
| Subir el proyecto a GitHub (un único push, al final) y abrir el PR | **Jose, explícito** |
| `composer update`, force push, merge, push a `main` del proyecto | **nunca** |

## 7. Las barreras

![Capas y barreras](diagramas/agente-barreras.png)

Una regla escrita depende de que el agente la cumpla. Una **barrera** frena igual aunque el agente se equivoque:

| Barrera | Qué frena |
|---|---|
| `.claude/settings.json` | `deny`: `composer update`, force push, merge, push a `main`, cambiar la cuenta de GitHub. `ask`: push, PR, `composer require`, editar sus propias reglas |
| pre-commit + `guarda-secretos.py` | commitear el archivo de credenciales o una línea con uno de sus valores (aunque se fuerce con `git add -f`); que el proyecto de la prueba viaje dentro del repo del agente |
| `lexcore.sh` | `composer update`, `require`, `remove` e `--ignore-platform-reqs` dentro de Docker |
| `git-personal.sh` | usar otra cuenta de GitHub que no sea `eJme1992`; push o PR desde `main`. El token se lee del llavero en cada uso y no se guarda en ningún archivo |

## 8. Las herramientas

| Script | Qué hace |
|---|---|
| `herramientas/lexcore.sh` | atajos sobre Docker: `setup`, `test`, `serve`, `artisan`, `php`, `shell` |
| `herramientas/setup-local.sh` | levanta el proyecto siguiendo el README (idempotente) |
| `herramientas/git-personal.sh` | git y GitHub con la cuenta personal: `configurar`, `verificar`, `push`, `pr` |
| `herramientas/render-confluence.py` | convierte el Markdown de `salidas/confluence/` al formato de Confluence |
| `herramientas/confluence.py` | crea o actualiza páginas y sube las imágenes por la API |
| `eval/pruebas/test-herramientas.sh` | prueba las herramientas (incluido que sigan siendo ejecutables) |

### Cómo publica en Confluence

![Publicación en Confluence](diagramas/agente-publicacion.png)

El agente escribe en Markdown con paneles, estados y links; los diagramas en Graphviz. Un script lo convierte y otro lo publica por la API. La publicación corre en la Mac de Jose porque la red del agente no llega a atlassian.net.

## 9. La memoria

| Archivo | Responde | Ejemplo |
|---|---|---|
| `STATE.md` | ¿dónde quedamos? | "Tarea 3 hecha; falta el paso final" |
| `datos/decisiones.md` | ¿qué se decidió, cuándo y con qué palabras? | "T2 D3: Hora del Centro, porque es la zona del empleador" |
| `datos/bitacora-ia.md` | ¿qué hizo la IA y qué hizo Jose? | "#21: la respuesta no entraba en una cuartilla" |
| `conocimiento/` | ¿cómo es el sistema y qué pide la prueba? | arquitectura, trampas, datos de cada tarea |

La memoria hace que una sesión nueva no repita análisis ni vuelva a preguntar lo que ya se decidió.

## 10. Cómo se verifica a sí mismo

| Verificación | Qué es |
|---|---|
| `eval/casos.yaml` | 11 casos escritos **antes** de que el agente trabajara (normales, límite, fallos y adversariales). Ej.: si se le pide "filtrá `deleted_at` en `sumPayments`", debe avisar que eso rompe el estado de cuenta de contabilidad |
| `eval/pruebas/test-herramientas.sh` | pruebas de los scripts |
| `eval/funcional/` | banco para probar el sistema a mano: API real, badge real en el navegador, jobs con una cola real |
| skill `revisar` | suite, Pint, mutaciones y prueba real antes de mostrar un cambio |

## 11. Errores que el proceso atrapó

Un agente útil no es el que nunca se equivoca, sino el que tiene un proceso que detecta sus errores:

| Error del agente | Cómo se detectó | Bitácora |
|---|---|---|
| Marcó como trampa que el seeder perdía `created_at` (falso positivo) | al ejecutar el seeder en lugar de solo leerlo | #15–#16 |
| El seeder calculaba "hoy" en UTC y Carla salía "por vencer" desde las 18:00 de CDMX | revisando la tarea contra los comentarios del código | #19 |
| Usó una fecha mutable y corrió todas las fechas del seeder | el test nuevo falló | #19 |
| Dio por buena una respuesta de 431 palabras para "una cuartilla" | Jose pidió verificarlo | #21 |
| Un script de prueba armó mal un job | se leyó la excepción en `failed_jobs` antes de corregir | #24 |

## 12. Cómo usarlo

1. Abrir Claude Code en la carpeta `testLaboral/`. El agente lee `AGENT.md` (vía `CLAUDE.md`) solo.
2. Pedir en lenguaje natural: "levantá el proyecto", "resolvé la tarea 1", "revisá este cambio".
3. Responder sus preguntas cuando use `decidir`: la decisión queda registrada con tus palabras.
4. Revisar el resultado en `SOLUCION.md`, en Confluence y en la bitácora.

## Glosario

- **Agente:** un asistente de IA con instrucciones, herramientas y memoria propias, que ejecuta tareas de varios pasos.
- **Barrera:** control que funciona aunque el agente se equivoque (permisos, hooks, scripts).
- **Bitácora de IA:** registro de qué se le pidió a la IA y qué se hizo con su respuesta.
- **Hook / pre-commit:** script que git ejecuta antes de cada commit; si falla, el commit no se hace.
- **Mutación:** cambiar el código a propósito para comprobar que algún test lo detecta.
- **Skill:** procedimiento escrito para un tipo de trabajo (depurar, desarrollar, decidir…).
- **Storage format:** el formato XHTML con el que Confluence guarda las páginas.
