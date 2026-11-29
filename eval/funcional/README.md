# Prueba funcional en local (28/11/2026)

Banco para probar a mano, más allá de los tests automáticos, el sistema corriendo en Docker.
**No modifica el proyecto de la prueba**: se monta en el contenedor y sirve en el mismo origen la
API real (`/api/*`), los archivos reales de `resources/js` (`/src/*`) y esta página.

```bash
cd prueba-lexcore-edwin-mogollon
docker compose run --rm app php artisan migrate:fresh --seed
docker compose run -d --name lexcore-funcional -p 8001:8001 \
  -v "$PWD/../eval/funcional:/harness" app php -S 0.0.0.0:8001 /harness/router.php
open http://localhost:8001      # al terminar: docker rm -f lexcore-funcional
```

El front monta el `CoverageBadge.vue` real con Vue 3 y `vue3-sfc-loader` desde CDN (el proyecto no
trae Vue instalado). La página demora las respuestas 1,5 s para ver "Cargando..." y simula un error
de red para el usuario 777. El usuario 5 ("nunca contrató") se crea a mano antes de la prueba.

## Resultado

| Prueba | Esperado | Obtenido |
|---|---|---|
| `GET /api/dashboard/revenue` | 120.000 | ✔ `{"total_cents":120000}` |
| Cobertura de Ana, Luis, Carla y Pedro | active · expiring_soon · expired · expired | ✔ |
| Usuario que nunca contrató | expired, `contracted_at: null` | ✔ |
| Usuario 999 / id `abc` | 404 | ✔ (con `APP_DEBUG=true` local el cuerpo trae la traza) |
| `POST` al endpoint | 405 | ✔ |
| `coverage:resend` × 5 usuarios, email con mayúsculas y espacios, email inexistente | constancias D10; exit 1 si no existe | ✔ |
| Bruto del estado de cuenta (CONT-201) | Carla 30.000 con el cancelado; período 2026-11 = 30.000; 2026-10 = 0; 2026-13 rechazado | ✔ |
| `GenerateMonthlyStatementJob` con y sin período | log con el bruto | ✔ |
| Badge: Cargando... | 7 badges | ✔ |
| Badge: active, expiring_soon, expired | verde, ámbar, rojo; fechas "28 de febrero de 2027", "28 de noviembre de 2026" sin corrimiento | ✔ |
| Badge: botón | Renovar (Carla, Pedro) · Contratar (nunca contrató) | ✔ |
| Badge: errores | 404 y error de red → "No pudimos consultar tu cobertura. Intenta de nuevo más tarde." | ✔ |
| Badge: eventos | `renew` (3, 4) y `contract` (5) | ✔ |
| Consola del navegador | sin errores | ✔ |

Evidencia: capturas y GIF `prueba_funcional_coverage_badge.gif` entregados a Jose. Al terminar se
borró el contenedor y la base volvió al seeder (4 usuarios).

## Jobs con una cola y un worker reales

En local `QUEUE_CONNECTION=sync` ejecuta el job dentro del `dispatch()`. Para probar lo que pasa en
producción (serializar, guardar en la cola, deserializar en el worker) se corrió con
`-e QUEUE_CONNECTION=database`, sin tocar el `.env` del proyecto. `jobs-encolar.php` encola los casos.

```bash
docker compose run --rm -e QUEUE_CONNECTION=database -v "$PWD/../eval/funcional:/harness" app sh -c \
  'php artisan migrate:fresh --seed && php artisan tinker --execute="require \"/harness/jobs-encolar.php\";" </dev/null \
   && php artisan queue:work --stop-when-empty'
```

| Prueba | Esperado | Obtenido |
|---|---|---|
| Job nuevo con período (Carla, 2026-11) | bruto del mes con el cancelado: 30.000 | ✔ DONE · log 30.000 |
| Job nuevo sin período (Ana) | bruto histórico: 50.000 | ✔ DONE · log 50.000 |
| **Job encolado antes del deploy** (payload armado con el formato viejo: solo `userId`) | el worker con el código nuevo lo procesa con el bruto histórico | ✔ DONE · log 30.000 |
| `queue:restart` con un worker corriendo | el worker termina después del job en curso y uno nuevo procesa lo siguiente | ✔ el worker 1 terminó; el worker 2 procesó el job de Pedro (0) |
| Cola y `failed_jobs` al final | vacías | ✔ 0 y 0; sin errores en el log |

**Hallazgo:** Laravel 13 no serializa las propiedades que tienen su valor por defecto
(`SerializesModels::__serialize`, `hasDefaultValue()`). Un job nuevo sin período produce **exactamente**
el mismo payload que uno del código anterior, lo que confirma la decisión de declarar `period` con
valor por defecto y no promovido.

**Error del banco, no del código:** el primer intento falló porque el script bajaba el contador de
propiedades del objeto serializado sin haber quitado ninguna. Se corrigió armando el payload viejo de
forma explícita. Al terminar, la base volvió al seeder.
