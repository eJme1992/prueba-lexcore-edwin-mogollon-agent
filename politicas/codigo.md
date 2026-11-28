# Política de código — cómo se escribe en LexCore

Sale de lo que el proyecto ya hace (`conocimiento/arquitectura.md` §4), no de preferencias.
Si una regla de acá choca con el código existente, gana el código existente y se documenta.

## Versionado y dependencias (decisión de Jose, 2026-11-27)
En un sistema legacy se mantiene la estructura: no sabemos qué recursos tiene el servidor ni
si actualizar es factible sin romper algo. Por eso **se respeta el versionado que fija el
sistema** y el entorno se adapta al proyecto, nunca al revés.
- `composer.lock` manda: si fija una versión de PHP (hoy ≥ 8.4.1 por Symfony 8.1), se usa
  esa versión. Se instala con `composer install`, nunca `composer update`.
- Prohibido: `composer update` y `composer install --ignore-platform-reqs`. Agregar o quitar
  dependencias (`composer require`/`remove`) reescribe el lock: solo con OK explícito de Jose.
- Una inconsistencia de versiones (p. ej. `composer.json` `^8.3` frente al lock ≥ 8.4.1) se
  documenta en SOLUCION.md y en el PR; no se "corrige" tocando el manifiesto o el lock.

## Estructura
- **Controllers finos:** reciben el service por inyección en el método, llaman y responden.
- **Lógica de dominio en `app/Services`**, como services concretos. No agregar interfaces,
  repositorios ni capas que el proyecto no tiene sin un motivo escrito.
- **Una regla de negocio vive en un solo lugar.** Si dos consumidores necesitan variantes
  (neto/bruto), son dos métodos con nombres explícitos, no un flag ambiguo.

## Datos
- **Eloquent antes que `DB::table()`**: respeta los scopes (SoftDeletes). Usar el query
  builder solo con motivo documentado. Para incluir borrados, `withTrashed()` explícito.
- **Dinero en centavos enteros** (`int`), como `amount_cents`. Nunca float.
- **Fechas con Carbon** y la zona de `config('app.timezone')`. Fechas `date` se comparan como
  fecha o contra `endOfDay()`, nunca contra `now()` crudo.
- Cambios de esquema con migración nueva y reversible; no editar migraciones existentes.

## API y frontend
- Respuestas JSON planas, claves `snake_case`, fechas `YYYY-MM-DD`. Si cambia un formato
  sugerido por el enunciado, se justifica.
- Componentes Vue en el estilo existente (Options API). Todos los estados: cargando, error de
  red, respuesta no OK, vacío. Fechas `YYYY-MM-DD` sin `new Date(str)` (corre un día por UTC).

## Tests
- PHPUnit (no Pest): Feature con `RefreshDatabase`; datos con `Model::create` (la
  `UserFactory` no coincide con el esquema).
- Un test de regresión por bug, escrito antes del arreglo. Los tests verifican valores, no
  solo estructura. Nombres `test_<comportamiento>`.
- Tiempo controlado con `Carbon::setTestNow()`; probar los dos lados de cada límite.

## Estilo y commits
- Pint con el preset por defecto (`vendor/bin/pint`); sin reformatear archivos que no se tocan.
- Cambios mínimos dentro del alcance; la deuda que aparece se documenta, no se refactoriza.
- No cambiar nombre ni firma de algo que usa un job encolado sin compatibilidad.
- Commits en imperativo, el porqué en el cuerpo, el ticket si aplica. Un commit, una cosa.
