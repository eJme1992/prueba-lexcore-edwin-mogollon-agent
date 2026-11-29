# Tarea 2 · Diseño de la solución

> [!INFO] 📌 Resumen ejecutivo
> | Tema | Resumen |
> |---|---|
> | **Qué se construye** | El estatus de cobertura de un cliente: la regla en el back, el endpoint que la expone y el badge que la muestra. |
> | **Cómo** | Con la misma arquitectura de la Tarea 1: un **[repositorio](#g-repo)** detrás de una interfaz e **[inyección de dependencias](#g-di)**. La regla vive en un solo lugar: `CoverageService`. |
> | **Qué no se hace** | No se usa Strategy: hay **una sola regla** de cobertura, y una estrategia sería una abstracción innecesaria. |
> | **Base** | Las ocho decisiones de negocio (D1–D8) ya tomadas: [investigación](confluence:Tarea 2 · Investigación de decisiones de negocio) y [regla decidida](confluence:Análisis de la tarea). |
> | **Estado** | {{estado:HECHO}} **Implementado el 28/11** según este diseño: 50 tests en verde (28 de la Tarea 2, uno reemplaza al placeholder original), Pint en verde, endpoint verificado con el seeder. En la revisión se corrigieron la zona horaria del seeder (D9) y el mensaje de `coverage:resend` (D10). Pendiente el commit, que hace Jose. |

{{toc}}

**Cómo leer los diagramas:** verde = archivo **nuevo** · azul = se **implementa o modifica** ·
gris = **sin cambios**. ◆ y "D1…D8" remiten a las decisiones de negocio.

## 1. Por qué esta arquitectura

| Criterio | Cómo lo cumple el diseño |
|---|---|
| Coherente con la Tarea 1 | `ICoverageRepository` + `CoverageRepository`, registrados en `AppServiceProvider`, igual que `IPaymentRepository` |
| Convenciones del proyecto | controller fino; la lógica en un service; respuesta JSON plana en `snake_case`; tests Feature con PHPUnit |
| Una regla, un lugar | `CoverageService::summarize()` calcula todo; los otros métodos y el comando de soporte la reutilizan |
| Sin abstracciones de más | **sin Strategy**: no hay dos consumidores con reglas distintas, como sí pasaba en la Tarea 1 con neto y bruto |
| Sin literales repetidos | los estados existen en **un solo archivo** en el back (el enum) y en **un solo archivo** en el front |
| Una consulta por pedido | `summarize()` trae el plan más reciente una vez y de ahí salen el estado, `expires_at` y `contracted_at` |

## 2. Árbol de componentes

![Árbol de componentes de la Tarea 2](diagramas/t2-arbol-componentes.png)

| | Archivo | Tipo | Responsabilidad |
|---|---|---|---|
| 🟢 | `app/Enums/CoverageStatus.php` | nuevo | [enum](#g-enum) con los tres estados (`active`, `expiring_soon`, `expired`); **único lugar** donde se escriben en el back |
| 🟢 | `app/Services/CoverageSummary.php` | nuevo | [objeto de solo lectura](#g-dto): `status`, `expiresAt`, `contractedAt` |
| 🟢 | `app/Repositories/ICoverageRepository.php` | nuevo | contrato: "dame el plan más reciente de este usuario" (D1) |
| 🟢 | `app/Repositories/CoverageRepository.php` | nuevo | la consulta, con los scopes del modelo |
| 🔵 | `app/Models/Coverage.php` | modificado | [scopes](#g-scope) `forUser()` y `latestFirst()` y relación `user()` |
| 🔵 | `app/Services/CoverageService.php` | se implementa | la regla de cobertura (D3, D5, D6, D7) |
| 🔵 | `app/Http/Controllers/CoverageController.php` | se implementa | responde `{status, expires_at, contracted_at}` |
| 🔵 | `config/app.php` | modificado | `business_timezone` = `America/Mexico_City` (D3); `app.timezone` sigue en UTC |
| 🔵 | `app/Providers/AppServiceProvider.php` | modificado | binding `ICoverageRepository` → `CoverageRepository` |
| 🟢 | `resources/js/constants/coverage.js` | nuevo | estados, eventos y URL del endpoint para el front |
| 🔵 | `resources/js/components/CoverageBadge.vue` | se completa | los 5 estados y el botón Contratar / Renovar (D4) |
| ⚪ | `routes/api.php` · `ResendCoverageNotice` | sin cambios | la ruta ya existe; el comando toma la regla nueva por medio del service |

## 3. Árbol de métodos

![Árbol de métodos: quién llama a quién](diagramas/t2-arbol-metodos.png)

| Método | Qué hace | Decisión |
|---|---|---|
| `CoverageController::status(User, CoverageService)` | llama a `summarize()` y arma el JSON; si el usuario no existe, Laravel responde `404` antes de llegar acá ([route model binding](#g-binding)) | D4 |
| `CoverageService::summarize(User): CoverageSummary` | **el corazón**: busca el plan más reciente y calcula estado y fechas | D3 · D5 · D6 · D7 |
| `CoverageService::isCoverageActive(User): bool` | `true` si el estado no es `Expired`; firma original intacta | — |
| `CoverageService::currentExpiration(User): ?string` | la fecha vigente o `null`; firma original intacta | D5 |
| `CoverageService::today()` (privado) | "hoy" en la zona del negocio, leída de la configuración | D3 |
| `CoverageService::EXPIRING_SOON_DAYS = 7` | la ventana de aviso, con nombre y en un solo lugar | D6 |
| `ICoverageRepository::latestForUser(int): ?Coverage` | el plan más reciente o `null` si no tiene | D1 |
| `Coverage::scopeForUser` · `scopeLatestFirst` | filtros reutilizables: por usuario; `created_at` desc y desempate por `id` | D1 |

### Cómo calcula `summarize()`

![Regla de cobertura con las decisiones tomadas](diagramas/t2-regla-decidida.png)

1. Pide al repositorio el plan más reciente. **Sin planes** → `Expired`, `expiresAt: null`,
   `contractedAt: null` (el front mostrará **Contratar**).
2. `contractedAt` = `created_at` de ese plan, convertido a la Hora del Centro (D4).
3. **Impago** → `Expired` (D7, regla literal).
4. Compara **fechas, no horas**: "hoy" en `America/Mexico_City` contra `expires_at`. Un plan que
   vence hoy sigue vigente hasta las 23:59:59 (D3).
5. Faltan de **0 a 7** [días naturales](#g-naturales) → `ExpiringSoon`; **8 o más** → `Active`. En ambos casos
   `expiresAt` lleva la fecha; vencido, `null` (D5, D6).

## 4. Contrato del endpoint

`GET /api/users/{user}/coverage` → `200`

| Campo | Tipo | Significado |
|---|---|---|
| `status` | `active` · `expiring_soon` · `expired` | el estado de la cobertura |
| `expires_at` | `YYYY-MM-DD` o `null` | fecha de vencimiento **vigente** (D5) |
| `contracted_at` | `YYYY-MM-DD` o `null` | fecha de contratación del plan más reciente; `null` = nunca contrató (D4) |

Usuario inexistente → `404`, generado por Laravel. El formato sugerido por el enunciado se amplía
con `contracted_at`; la justificación va en `SOLUCION.md`.

## 5. Constantes: sin literales repetidos

> [!TIP] Decisión de Jose
> "En el código no debe haber literales innecesarios." Los estados se escriben **una sola vez** en
> el back y **una sola vez** en el front.

| Lado | Archivo | Contenido | Cómo se usa |
|---|---|---|---|
| Back | `app/Enums/CoverageStatus.php` | `Active = 'active'`, `ExpiringSoon = 'expiring_soon'`, `Expired = 'expired'` | `CoverageStatus::Expired` en el código; `->value` solo al armar el JSON |
| Front | `resources/js/constants/coverage.js` | `COVERAGE_STATUS`, `COVERAGE_EVENTS` (`contract`, `renew`), `coverageUrl(userId)` | el badge importa las constantes; no compara contra textos sueltos |

Los tests también usan `CoverageStatus::X` para armar lo esperado, así que si un valor cambia, cambia
en un solo lugar.

## 6. Front: el badge

![Front: constantes y CoverageBadge.vue](diagramas/t2-arbol-front.png)

| Estado | Lo que se ve | Acción |
|---|---|---|
| cargando | «Cargando...» | — |
| error (red o respuesta no OK) | mensaje de error | — |
| `active` | badge verde «Cobertura activa hasta {fecha}» | — |
| `expiring_soon` | badge ámbar «Tu cobertura vence el {fecha}» | — |
| `expired` sin `contracted_at` | badge rojo «Cobertura vencida» | botón **Contratar** → evento `contract` |
| `expired` con `contracted_at` | badge rojo «Cobertura vencida» | botón **Renovar** → evento `renew` |

- **[Options API](#g-options)**, como el esqueleto existente.
- `loading` empieza en `true` y cambia recién cuando termina el pedido (el esqueleto lo apagaba sin pedir nada).
- **Fechas:** `YYYY-MM-DD` se formatea **sin** `new Date(texto)`, que lo interpreta en UTC y en México mostraría un día menos.
- **El botón emite un [evento](#g-emit):** la pantalla que use el badge decide adónde llevar al cliente.

## 7. Pruebas

> [!NOTE] Primero en rojo
> Los tests se escriben **antes** de implementar y deben fallar; después se implementa hasta
> ponerlos en verde. Reloj controlado con `Carbon::setTestNow` y usuarios con `User::create`.

| Archivo | Tipo | Casos |
|---|---|---|
| `CoverageRepositoryTest` | 🟢 nuevo | el más reciente por `created_at` aunque se haya insertado antes · empate de `created_at` → `id` mayor · sin planes → `null` |
| `CoverageTest` · regla | 🔵 reemplaza el placeholder | vence hoy a las 23:59:59 CDMX → `expiring_soon` · 00:00 del día siguiente → `expired` · **23:30 CDMX (ya es el día siguiente en UTC) → sigue vigente** · venció ayer → `expired` · faltan 7 → `expiring_soon` · faltan 8 → `active` · último impago con uno anterior pagado vigente → `expired` · sin planes → `expired` |
| `CoverageTest` · métodos | 🔵 | `currentExpiration()` con fecha si está vigente o por vencer y `null` si vencida, impaga o sin planes · `isCoverageActive()` coherente con el estado |
| `CoverageTest` · endpoint | 🔵 | JSON exacto de cada estado · `contracted_at` con fecha o `null` · `404` para usuario inexistente |
| `CoverageTest` · seeder | 🔵 | Ana `active` · Luis `expiring_soon` · Carla `expired` · Pedro `expired` |
| `CoverageTest` · comando | 🔵 | `coverage:resend` imprime "vigente (vence: X)" o "vencida (vence: sin registro)" |

Sin cambios: los tests de la Tarea 1 (deben seguir en verde). Sin tests de JavaScript: Vue no está
instalado y el enunciado evalúa el componente por lectura de código.

## 8. Orden de trabajo

1. Tests en rojo.
2. Enum, objeto de resumen, repositorio y scopes.
3. `CoverageService`, configuración y binding.
4. `CoverageController`.
5. Constantes del front y `CoverageBadge.vue`.
6. Pint, autorevisión (comentarios y literales) y `SOLUCION.md` §Tarea 2 con las decisiones y los
   riesgos documentados (D7, D8 y la búsqueda de email del comando).

## 9. Resultado de la implementación

| Verificación | Resultado |
|---|---|
| Tests | escritos antes (17 en rojo); la Tarea 2 tiene **28 tests, 51 aserciones** (uno reemplaza al placeholder original); suite completa **50 en verde, 80 aserciones** |
| Endpoint real con el seeder | Ana `active` · Luis `expiring_soon` · Carla y Pedro `expired` · id inexistente `404` |
| Revisión contra el enunciado (D9) | ✘ → ✔ el seeder calculaba "hoy" en UTC: cargado desde las 18:00 de CDMX, Carla salía `expiring_soon`. Test nuevo a las 12:00, 18:00 y 23:59 (rojo), seeder en la zona del negocio (verde) |
| Revisión de entregables (D10) | ✘ → ✔ `coverage:resend` decía "vencida (vence: sin registro)" a Pedro, que sí tiene planes. Ahora: "vencida" sin fecha, y "sin registro" solo si nunca contrató. Tests en rojo primero, comentario en el comando |
| Mutación: ventana de 6 días | falla el caso "faltan 7 días" ✔ |
| Mutación: zona UTC | fallan los 3 tests de la Hora del Centro ✔ |
| Literales de estado | ninguno fuera del enum y del archivo de constantes del front |
| Badge | script ejecutado con Node: fechas sin corrimiento, Contratar/Renovar, errores de red y de respuesta. El template no se compila (Vue no está instalado) |
| Pint | en verde en los 51 archivos |

## 10. Decisiones de diseño tomadas

| Decisión | Elegido | Por qué |
|---|---|---|
| Qué devuelve `summarize()` | objeto de solo lectura `CoverageSummary` | una consulta, tipos claros |
| Estados | enum `CoverageStatus`, que además es el archivo de constantes del back | lista cerrada; un estado mal escrito falla antes de ejecutar |
| Zona horaria | clave de configuración `business_timezone` | es un dato de negocio y puede cambiar |
| Acción del botón | emite un evento (`contract` / `renew`) | el enunciado no dice adónde lleva; decide la pantalla que lo usa |
| Constantes del front | archivo `resources/js/constants/coverage.js` | "en el código no debe haber literales innecesarios" |

> [!EXPAND] Para seniors: detalles finos
> - **Fechas:** `expires_at` es `date` y el cast lo carga a las 00:00 en UTC. Se compara por fecha
>   (`toDateString()`) contra "hoy" en `America/Mexico_City`, sin pasar por horas, para no correr el
>   día al convertir zonas. `contracted_at` sí es un instante: se convierte a la zona del negocio y
>   se toma su fecha.
> - **Días que faltan:** diferencia en días entre dos fechas a medianoche en la misma zona; la Zona
>   Centro no tiene horario de verano desde 2022, así que no hay días de 23 o 25 horas.
> - **Compatibilidad:** `isCoverageActive()` y `currentExpiration()` mantienen su firma; el comando
>   de soporte no se toca.
> - **Fuera de alcance, documentado:** autenticación del endpoint (D8) y la búsqueda de email con
>   mayúsculas del comando (riesgo R9 del análisis técnico).

## Glosario

- **Enum** {#g-enum}: tipo de PHP con una lista cerrada de valores posibles; acá, los tres estados.
- **Objeto de solo lectura** {#g-dto}: objeto cuyos datos no cambian después de crearse; viaja entre capas sin riesgo de que alguien lo modifique.
- **Repositorio** {#g-repo}: clase que concentra el acceso a los datos de una entidad detrás de una interfaz.
- **Inyección de dependencias** {#g-di}: la clase recibe lo que necesita en lugar de crearlo; Laravel lo resuelve con su contenedor.
- **Scope** {#g-scope}: filtro reutilizable definido en el modelo (por ejemplo, "del usuario X").
- **Route model binding** {#g-binding}: Laravel convierte el `{user}` de la URL en el usuario; si no existe, responde 404.
- **Options API** {#g-options}: forma clásica de escribir componentes Vue con `data`, `computed`, `methods`.
- **Evento (emit)** {#g-emit}: aviso que un componente Vue le manda a la pantalla que lo contiene.
- **Días naturales** {#g-naturales}: todos los días del calendario, incluidos fines de semana y feriados.
