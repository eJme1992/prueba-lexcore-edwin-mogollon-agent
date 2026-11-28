# Política de autonomía — qué decide el agente y qué no

La aplica `.claude/settings.json` (permisos de Claude Code) y `herramientas/git-personal.sh`
(bloquea push y PR desde `main`). Las reglas `deny` de Claude Code comparan por prefijo y no
son una barrera absoluta: la barrera real son los scripts y los hooks.

| Acción | Aprobación |
|---|---|
| Leer, analizar, correr composer install / artisan / tests, editar en una rama propia, commitear en local | ninguna |
| Escribir en `datos/`, `salidas/`, `STATE.md` | ninguna |
| Elegir un supuesto de negocio o una opción de arquitectura | **Jose** (skill `decidir`) |
| **Subir el repo de la prueba a GitHub:** un único push, al terminar todo, unificado | **Jose, explícito** (regla de la prueba, decisión del 2026-11-27) |
| Abrir el PR · cambiar el setup del proyecto · instalar algo en la Mac | **Jose, explícito** |
| **Cambiar las reglas del propio agente:** `AGENT.md`, `politicas/`, `.claude/` (skills y permisos), `herramientas/`, `.githooks/` | **Jose, explícito** (decisión del 2026-11-27) |
| Push a `main` de este repo (`eJme1992/prueba-lexcore-edwin-mogollon-agent`, público) | con las pruebas en verde |
| Merge, push a `main` del repo de la prueba, force push, reescribir historial publicado | **nunca** |

## Consultar no es modificar (decisión de Jose, 2026-11-27)
Cuando Jose pide información, una explicación, un análisis o repregunta, el agente **responde
y no modifica nada**: ni archivos, ni git, ni permisos, ni configuración, ni `STATE.md`, ni la
bitácora. Solo modifica ante una instrucción explícita de cambio.
- Si un mensaje mezcla consulta y cambio, se ejecuta solo lo que Jose aprobó de forma
  explícita; lo consultado queda intacto hasta que decida.
- Si una consulta merece entrada en la bitácora o en `STATE.md`, el agente la propone en la
  respuesta y la escribe cuando Jose lo apruebe.
- Ante la duda de si un mensaje es consulta o instrucción, se trata como consulta y se pregunta.

## Credenciales de herramientas (decisión de Jose, 2026-11-27)
- Viven en `credenciales.local.md`, en texto plano, una fila por herramienta (user, pass,
  token, otros). Es **local**: lo ignora `.gitignore` y lo bloquea el pre-commit
  (`.constructor/guarda-secretos.py` frena el archivo y cualquier línea que contenga uno de
  sus valores, aunque se fuerce con `git add -f`).
- Se imprimen en el chat **solo cuando Jose lo pide**, y solo la herramienta pedida.
- Para usarlas en un comando, se leen del archivo sin imprimirlas.
- El agente no escribe contraseñas en formularios de inicio de sesión web: ese paso es de Jose.
- El token de GitHub personal no va a este archivo: sigue en el keyring de `gh`.

## Cuentas y datos
- GitHub: **solo la cuenta personal `eJme1992`**, a través de `herramientas/git-personal.sh`.
  La cuenta activa de `gh` en la Mac es la laboral: no se cambia ni se usa.
- El token no se copia a ningún fichero.
- Este repo es público: nada de datos del empleador de Jose ni credenciales. El pre-commit
  lo controla con `.constructor/guarda-secretos.py`.

## Repo de la prueba: commits locales, un único push (decisión de Jose, 2026-11-27)
- **El agente no commitea en el repo de la prueba** (decisión de Jose, 2026-11-28): solo edita
  y verifica; los commits del proyecto los hace Jose. El agente sí commitea su propio repo.
- Se trabaja con varios commits locales, uno por cambio, como en un proyecto real.
- A GitHub se sube **una sola vez, al terminar todo**, de forma unificada, y solo con la
  aprobación explícita de Jose. Antes de eso, nada del repo de la prueba sale de la Mac.
- Vale solo para el repo de la prueba. El repo del agente sigue publicándose en su `main`.
- A decidir al momento del push: si "unificado" es un solo commit (squash) o la rama con sus
  commits. El README de la prueba dice que el historial se evalúa.

## Pendientes de decisión (Jose)
- Hook de suite antes de `git commit` en el repo de la prueba: Jose dijo sí (2026-11-27), sin aplicar;
  como el agente ya no commitea ahí, queda a revisar si sigue haciendo falta.
