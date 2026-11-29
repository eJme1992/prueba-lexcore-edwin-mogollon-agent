# Análisis de la tarea

> [!INFO] En tres líneas
> La prueba tiene **3 tareas**: arreglar un bug de ingresos, completar una feature de
> cobertura y responder una pregunta de criterio. Cada tarea tiene **trampas a propósito**. Se
> evalúa el **criterio** (por qué se decidió cada cosa), no solo que funcione.

{{toc}}

## Qué hay que entregar

| | Entregable | Clave |
|---|---|---|
| 🌿 | Rama propia + Pull Request contra `main` | el **historial de commits se evalúa** |
| 📄 | `SOLUCION.md` | causa raíz T1 · supuestos T2 · respuesta T3 |
| 🤖 | Bitácora de IA (en `SOLUCION.md` y resumida en el PR) | pesan los **rechazos justificados** |
| 🎤 | Sesión en vivo de 90 min | defender las decisiones, una parte sin asistentes |

> [!TIP] Regla de entrega acordada
> Commits locales, uno por cambio, y **un único push** al terminar todo, con aprobación
> explícita de Jose.

## Tarea 1 · SOP-114: el dashboard dice $1.500 y contabilidad $1.200

> [!INFO] 📌 Resumen ejecutivo
> | Tema | Resumen |
> |---|---|
> | **Problema** | El dashboard reporta **$1.500** de ingresos y contabilidad **$1.200**. Los números del producto no coinciden con los contables. |
> | **Impacto** | Ingresos inflados un **25 %** en el dashboard. Se pierde la confianza en el reporte y cualquier decisión que se tome con él. |
> | **Causa** | El cálculo suma un pago **cancelado** de $300, porque usa una consulta que no excluye cancelados. |
> | **Solución posible (propuesta inicial)** | Separar el cálculo en dos: **neto** (sin cancelados) para el dashboard y **bruto** (con cancelados) para el estado de cuenta de contabilidad. Primero los tests que fijan los dos números. |
> | **Riesgo si se hace mal** | El arreglo rápido (filtrar cancelados en el cálculo actual) corrige el dashboard y **rompe el estado de cuenta** que usa contabilidad (CONT-201). |
> | **Decisión** | {{estado:DECIDIDO}} Jose eligió **Repository + Strategy + inyección de dependencias** (28/11). Ver [la decisión](#t1-decision). |
> | **Estado** | {{estado:HECHO}} Implementada: 23 tests en verde; el dashboard devuelve 120.000; el período se valida. Pendiente el commit, que hace Jose. |


![Cómo se produce el bug](diagramas/t1-bug.png)

**Qué pasa:** el método que suma ingresos usa el [query builder](#g-qb), que **no excluye los
pagos cancelados**. Suma el pago cancelado de Carla (30.000) y el dashboard muestra 150.000 en
vez de 120.000. {{estado:CONFIRMED}} ejecutado: `GET /api/dashboard/revenue` → `{"total_cents":150000}`.

> [!WARNING] ⚠️ Trampa 1: el arreglo obvio rompe a contabilidad
> El mismo método lo usa el job del estado de cuenta, y el ticket **CONT-201** pide ahí el
> **bruto con cancelados**. Si se filtran los cancelados dentro del método, el dashboard
> queda bien y contabilidad queda mal.

> [!WARNING] ⚠️ Trampa 2: la suite "llega en verde" porque el test tiene el bug
> `DashboardTest` afirma `150000`: el test confirma el error. Hay que corregirlo.

### Propuesta inicial del agente {{estado:DESCARTADA|Grey}}

Separar los dos números en dos métodos con nombres claros dentro del servicio. Se conserva acá
como registro: fue la base de la discusión y la descartó Jose.

![Arreglo propuesto: neto y bruto separados](diagramas/t1-arreglo.png)

| 🧪 Test (se escribe **antes** del arreglo) | Espera |
|---|---|
| Dashboard / neto excluye cancelados | 120.000 |
| Estado de cuenta / bruto los incluye | 150.000 |
| El endpoint devuelve el **valor**, no solo la estructura | 120.000 |
| Corregir `test_dashboard_shows_total_revenue` | de 150.000 a 120.000 |

> [!NOTE] Descartada el 28/11
> Jose la consideró eficaz pero poco elegante, poco escalable y no alineada con la separación de
> responsabilidades. Ver [la decisión](#t1-decision) y [la comparación](#t1-comparacion).

> [!EXPAND] Para seniors: despliegue y alcance
> - **Job en cola:** `GenerateMonthlyStatementJob` es `ShouldQueue`. Debe seguir recibiendo
>   `userId` con la misma firma; si se renombra lo que usa, los jobs ya serializados pueden
>   fallar al procesarse. En local no se ve (cola `sync`).
> - **"El periodo":** el ticket habla del periodo contable, pero el dashboard suma todo el
>   histórico. Se documenta como supuesto; no se cambia sin pedido.
> - Solo cuenta `status = paid`: pending y failed quedan fuera, correcto.
> - Código: [DashboardService](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Services/DashboardService.php) ·
>   [el job](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Jobs/GenerateMonthlyStatementJob.php) · [DashboardTest](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/tests/Feature/DashboardTest.php)

### Decisión de Jose: Repository + Strategy {#t1-decision}

> [!TIP] 📌 Por qué
> - El cálculo de pagos **no es del dashboard**: es una operación de pagos. Va en un
>   [repositorio](#g-repo) de pagos, desacoplado de quien lo use.
> - `DashboardService` hace solo cosas del dashboard. El estado de cuenta tiene **su propio
>   servicio** (`MonthlyStatementService`): el job deja de depender del dashboard.
> - Los dos necesitan "sumar pagos" con **reglas distintas** (neto y bruto): eso es una
>   [estrategia](#g-strategy) que cada consumidor elige.
> - Una variante nueva se agrega **sin tocar a los consumidores existentes** ni sus reglas de
>   negocio ([principio abierto/cerrado](#g-ocp)).
> - **Sin estrategia por defecto**: es información contable, cada consumidor declara qué necesita.

#### Antes y después

![Antes y después de la decisión](diagramas/t1-antes-despues.png)

Antes, dos consumidores con reglas distintas compartían un método del dashboard que no aplicaba
ninguna regla. Ahora cada uno tiene su servicio y declara su regla; los dos llegan a los datos
por la misma interfaz.

#### Cómo encajan las piezas

![Clases e interfaces de la solución](diagramas/t1-solucion-clases.png)

| Pieza | Responsabilidad | Archivo |
|---|---|---|
| `IPaymentRepository` | contrato: "sumar pagos confirmados con esta estrategia" | `app/Repositories/IPaymentRepository.php` |
| `PaymentRepository` | ejecuta la consulta, aplica la estrategia y suma | `app/Repositories/PaymentRepository.php` |
| `IPaymentQueryStrategy` | contrato de la regla: qué pagos entran | `app/Repositories/Strategies/` |
| `ExcludeCancelledStrategy` | neto: sin cancelados (dashboard) | `app/Repositories/Strategies/` |
| `IncludeCancelledStrategy` | bruto: con cancelados (CONT-201) | `app/Repositories/Strategies/` |
| `Payment` | scopes `paid`, `forUser`, `paidBetween` y relación `user()` | `app/Models/Payment.php` |
| `DashboardService` | `totalRevenue()`: neto | `app/Services/DashboardService.php` |
| `MonthlyStatementService` | `grossTotal(userId, ?'YYYY-MM')`: bruto del mes | `app/Services/MonthlyStatementService.php` |
| `AppServiceProvider` | [inyección](#g-di): `IPaymentRepository` → `PaymentRepository` | `app/Providers/AppServiceProvider.php` |

#### Cómo se calcula cada número

![Recorrido de cada consumidor con los datos del seeder](diagramas/t1-solucion-flujo.png)

Mismos datos, dos reglas: el dashboard muestra **120.000** (neto) y el estado de cuenta de
Carla de noviembre reporta **30.000** (bruto, su pago cancelado incluido).

#### Lo que se revisó antes de implementar

| | Pregunta | Hallazgo (ejecutando) | Decisión |
|---|---|---|---|
| 🔍 | ¿Cómo se ve un pago cancelado en la base? | Solo con soft delete (`deleted_at`). Conserva `status = paid`; no existe estado "cancelled" | el bruto usa `withTrashed()` + `paid`: incluye de verdad a los cancelados |
| 🔍 | ¿El estado de cuenta respeta el período contable? | **No**: sumaba todo el histórico del usuario. Además nadie despacha el job en el código | {{estado:DECIDIDO}} período = mes por `paid_at` (`YYYY-MM`, UTC), opcional |
| ⚠️ | ¿Qué pasa con un período mal escrito? | Carbon acepta `2026-13` y lo desborda a enero del año siguiente **sin avisar** | validación estricta: `YYYY-MM` con mes 01–12; si no, error |
| 📌 | ¿En qué mes cuenta un cancelado? | Carla: pagado el 23/11, cancelado el 27/11 | en el mes del pago (noviembre) |

#### Agregar una variante mañana

![Ejemplo de extensión sin tocar lo existente](diagramas/t1-extension.png)

Si contabilidad pidiera "solo cancelados" para las notas de crédito, se agrega una estrategia y
un consumidor nuevos. El repositorio, las estrategias existentes y sus consumidores no se tocan.
Es un ejemplo para mostrar el diseño: **no está implementado**.

#### Tests

| 🧪 Test | Qué protege |
|---|---|
| `DashboardTest` (4) | neto 120.000, ignora pending/failed, el endpoint devuelve el **valor** con el seeder |
| `PaymentRepositoryTest` (6) | cada estrategia por separado, filtro por usuario, período con los dos bordes (00:00:00 y 23:59:59) |
| `MonthlyStatementTest` (10) | bruto con cancelados, período por `paid_at`, **rechazo de períodos inválidos** (5 casos), **independencia** neto/bruto, job con período, job viejo sin período |

Resultado: **23 tests en verde** (30 aserciones), [Pint](#g-pint) en verde en todo el proyecto.
Los tests se escribieron antes de cada cambio, en dos ciclos: 14 en rojo antes del arreglo y 3
de 5 casos en rojo antes de la validación del período.

> [!EXPAND] Para seniors: decisiones finas y verificaciones extra
> - **Exclusión explícita:** `ExcludeCancelledStrategy` llama a `withoutTrashed()` aunque el scope
>   global ya excluya: la regla no depende de un comportamiento implícito del modelo.
> - **Compatibilidad del job:** `period` se declara como propiedad con valor por defecto, no
>   promovida en el constructor. Un job serializado antes del deploy no trae `period`; promovida,
>   quedaría sin inicializar y fallaría al leerla. Verificado deserializando un payload viejo.
> - **Prueba de mutación:** si se cambia la estrategia del dashboard por la del bruto, fallan 3
>   tests. Los tests detectan que alguien "unifique" las reglas.
> - **Período:** `Carbon::createFromFormat('!Y-m')` fija el día 1 y evita el desborde de fin de
>   mes (p. ej. pedir febrero un día 31).
> - **Fuera de alcance, documentado:** el dashboard sigue sumando todo el histórico (el ticket
>   habla de "el periodo"); no se cambia sin un pedido explícito.

### Comparación de las dos soluciones {#t1-comparacion}

| Criterio | Propuesta inicial: dos métodos en el servicio | Decisión: Repository + Strategy + DI |
|---|---|---|
| Dónde vive el cálculo | en `DashboardService` (un servicio de presentación) | en `PaymentRepository` (dominio de pagos) |
| De quién depende el job | sigue dependiendo de `DashboardService` | de su propio `MonthlyStatementService` |
| Variante nueva del cálculo | un método más y otra consulta parecida | una estrategia nueva; consumidores sin cambios |
| Consultas duplicadas | crecen con cada variante | una sola consulta, reglas enchufables |
| Riesgo de usar la regla equivocada | medio: dos métodos parecidos en la misma clase | bajo: cada servicio declara su estrategia y no hay default |
| Período contable | no estaba contemplado | `grossTotal(userId, 'YYYY-MM')` |
| Testeo | por servicio | por estrategia, repositorio y servicio, por separado |
| Costo | 0 archivos nuevos, cambio chico | 6 archivos nuevos y un binding en el provider |
| Cuándo conviene | arreglo puntual y urgente | código que se mantiene y crece (este caso) |

## Tarea 2 · Estatus de cobertura

> [!INFO] 📌 Resumen ejecutivo
> | Tema | Resumen |
> |---|---|
> | **Problema** | La feature que dice si un cliente **tiene cobertura vigente** está a medio construir: no hay lógica, ni endpoint, ni componente visual, ni tests. |
> | **Impacto** | Sin ella, el cliente y soporte no saben si un plan está activo, por vencer o vencido. El comando de soporte hoy responde siempre "vencida". |
> | **Causa** | Trabajo incompleto, y una regla de negocio con **8 puntos ambiguos** (qué plan cuenta, en qué zona horaria termina el día, qué pasa sin planes, entre otros). |
> | **Solución posible** | Un único servicio que aplique la regla en un solo lugar, un endpoint que exponga el estado, un badge con los 5 estados y tests de cada caso límite (vence hoy, venció ayer, 7 vs 8 días, impago). |
> | **Riesgo si se hace mal** | Marcar como vencido a quien vence hoy, o como activo a quien tiene el último plan impago. Además, el endpoint queda abierto a cualquiera (🔒 IDOR). |
> | **Decisión** | {{estado:DECIDIDO}} Jose resolvió D1–D8 el 28/11 con una investigación previa (otros sistemas, Laravel y marco de México 2026). Ver [la regla con las decisiones tomadas](#t2-regla-decidida). |
> | **Estado** | {{estado:HECHO}} Implementada según el [diseño](confluence:Tarea 2 · Diseño de la solución): 50 tests en verde. En la revisión, Jose decidió D9 (el seeder calcula las fechas en la zona del negocio) y D10 (la constancia de `coverage:resend` no dice "sin registro" a quien sí tiene planes). Pendiente el commit, que hace Jose. |


**La regla:** un usuario tiene cobertura activa si su **plan más reciente** está **pagado** y
**no venció**. Vence **al final del día** de la fecha de vencimiento.

**Qué falta construir:** `isCoverageActive()` y `currentExpiration()` en el service, el
endpoint `GET /api/users/{user}/coverage`, el componente `CoverageBadge.vue` (active ·
expiring_soon · expired · loading · error) y los tests de casos límite.

![La regla como diagrama de flujo, con sus puntos ambiguos](diagramas/t2-regla.png)

Cada rombo o caja violeta (◆) es un punto donde **la regla admite más de una lectura**. La
prueba pide decidir y justificar cada uno.

> [!NOTE] Diagrama del análisis inicial
> Este es el diagrama **antes** de decidir y se conserva sin cambios como registro. La versión con
> las decisiones tomadas está en [La regla con las decisiones tomadas](#t2-regla-decidida).

### Los datos de prueba (seeder)

![Vencimientos del seeder respecto de hoy](diagramas/seeder.png)

| Usuario | Planes | Lectura esperada | Por qué es un caso límite |
|---|---|---|---|
| Ana | pagado, vence en ~3 meses | ✅ active | caso normal |
| Luis | pagado, **vence hoy** | ⚠️ expiring_soon | activo hasta las 23:59:59, no hasta las 00:00 |
| Carla | pagado, **venció ayer** | 🔴 expired | el borde del otro lado |
| Pedro | nuevo **impago** (+5 días) y viejo pagado (venció hace 40) | 🔴 no activo | el más reciente manda, aunque esté impago |

### Trampas encontradas

| | Trampa | Consecuencia si no se ve |
|---|---|---|
| ✅ | ~~El seeder pierde `created_at`~~: **falso positivo**. `db:seed` corre sin la protección de `$fillable` y el dato se guarda (verificado ejecutando) | ninguna: Pedro queda con el impago como más reciente |
| ⚠️ | `expires_at` se carga a las 00:00 | comparar con "ahora" marca a Luis vencido todo el día |
| ⚠️ | Zona horaria fija en UTC | "fin del día" ¿de quién? |
| ⚠️ | `coverage:resend` imprime "vencida (vence: fecha)" | con un plan impago futuro diría "vencida, vence en 5 días" |
| 🔒 | El endpoint no tiene autenticación ([IDOR](#g-idor)) | cualquiera ve la cobertura de cualquier usuario |
| ⚠️ | `User` no usa `HasFactory` y `UserFactory` no coincide con la tabla (ejecutado) | los tests deben crear usuarios con `User::create` |

### Decisiones pendientes

| | Duda | Opciones | Estado |
|---|---|---|---|
| D1 | ¿Cuál es el plan "más reciente"? | por `created_at` (+ desempate por id) · por id · por `expires_at` | {{estado:PENDIENTE}} |
| D2 | ~~El seeder pierde `created_at`~~ | no aplica: falso positivo del análisis | {{estado:DECIDIDO}} |
| D3 | ¿"Fin del día" en qué zona? | la de la app (UTC) · la del usuario (no existe en el modelo) | {{estado:PENDIENTE}} |
| D4 | Usuario sin planes | expired · none · 404 | {{estado:PENDIENTE}} |
| D5 | ¿Qué devuelve `currentExpiration()`? | siempre la fecha del más reciente · solo si está activo · null si impago | {{estado:PENDIENTE}} |
| D6 | Ventana de expiring_soon | ≤ 7 días, incluye el día 7 · < 7 | {{estado:PENDIENTE}} |
| D7 | Más reciente impago pero hay otro pagado vigente | no activo (regla literal) · activo | {{estado:PENDIENTE}} |
| D8 | Endpoint sin autenticación | documentar · agregar middleware (amplía el alcance) | {{estado:PENDIENTE}} |

> [!NOTE] 🧩 Las decide Jose
> Cada decisión va a `SOLUCION.md` con lo elegido, las alternativas y el porqué. Es parte
> de lo que se evalúa.

### Investigación por decisión {#t2-investigacion}

Cada decisión se investigó (otros sistemas, Laravel y el marco contable y administrativo de
México 2026). La matriz completa, el detalle y las fuentes están en una página propia:
**[Tarea 2 · Investigación de decisiones de negocio](confluence:Tarea 2 · Investigación de decisiones de negocio)**.

| | Recomendación del agente | Estado |
|---|---|---|
| D1 | `created_at` descendente, desempate por `id` | {{estado:DECIDIDO}} |
| D2 | no aplica (falso positivo); no se toca la lógica del seeder | {{estado:DECIDIDO}} |
| D3 | día evaluado en `America/Mexico_City` (Hora del Centro, zona del empleador) | {{estado:DECIDIDO}} |
| D4 | `200` + `expired` + `expires_at: null` + `contracted_at`; el front muestra Contratar (sin fecha) o Renovar | {{estado:DECIDIDO}} |
| D5 | fecha solo si está vigente | {{estado:DECIDIDO}} |
| D6 | 0 a 7 días naturales, incluido el 7 | {{estado:DECIDIDO}} |
| D7 | regla literal + riesgo documentado | {{estado:DECIDIDO}} |
| D8 | riesgo alto documentado | {{estado:DECIDIDO}} |


### La regla con las decisiones tomadas {#t2-regla-decidida}

> [!TIP] ✅ Trabajo del 28/11: las ocho decisiones, aplicadas
> Jose resolvió D1–D8 una por una sobre la
> [investigación](confluence:Tarea 2 · Investigación de decisiones de negocio). Este diagrama es
> **nuevo**: muestra la regla completa ya sin ambigüedades. El del análisis inicial queda arriba
> como registro.

![Regla de cobertura con las decisiones tomadas](diagramas/t2-regla-decidida.png)

| | Decisión | Por qué |
|---|---|---|
| D1 | plan más reciente: `created_at` descendente, desempate por `id` | así ordena Laravel Cashier; "reciente" es cuándo se contrató |
| D2 | **no aplica:** el seeder sí guarda `created_at` | falso positivo del análisis, detectado al ejecutar; comentario explicativo en el seeder |
| D3 | "hoy" en la Hora del Centro (UTC−6, `America/Mexico_City`) | es la zona del empleador (Morelia, Michoacán) |
| D4 | sin planes: `200` + `expired` + `contracted_at: null` → «Contratar» | renovar no es lo mismo que contratar; la fecha de contratación lo indica sin bandera |
| D5 | `expires_at` solo si la cobertura está vigente | el código pide la fecha "vigente"; evita mensajes contradictorios |
| D6 | `expiring_soon` de 0 a 7 días naturales, incluido el 7 | cumple el enunciado y la LFPC (aviso ≥ 5 días naturales) |
| D7 | regla literal: si el último plan está impago, no hay cobertura | no se contradice al negocio; el riesgo se le avisa |
| D8 | sin autenticación: riesgo alto documentado, fuera de alcance | la investigación respondía definiciones faltantes, no creaba nuevas |

**Cómo responde el endpoint** con el seeder (cargado el 28/11/2026):

| Usuario | Respuesta | Badge |
|---|---|---|
| Ana | `{"status":"active","expires_at":"2027-02-28","contracted_at":"2026-11-28"}` | verde |
| Luis (vence hoy) | `{"status":"expiring_soon","expires_at":"2026-11-28","contracted_at":"2026-11-28"}` | ámbar |
| Carla (venció ayer) | `{"status":"expired","expires_at":null,"contracted_at":"2026-11-28"}` | rojo · Renovar |
| Pedro (último plan impago) | `{"status":"expired","expires_at":null,"contracted_at":"2026-11-28"}` | rojo · Renovar |
| usuario sin planes | `{"status":"expired","expires_at":null,"contracted_at":null}` | rojo · Contratar |
| usuario inexistente | `404` | error |

> [!TIP] 🧩 Diseño de la solución
> Componentes, métodos, contrato del endpoint, constantes, badge y pruebas:
> [Tarea 2 · Diseño de la solución](confluence:Tarea 2 · Diseño de la solución).

> [!EXPAND] Para seniors: implementación y tests
> - Un solo punto en el service resuelve "el plan más reciente" y la comparación de fechas
>   (`Carbon::today()` / `endOfDay()` según D3), para que endpoint y comando no diverjan.
> - Tests con `Carbon::setTestNow()`: vence hoy, venció ayer, a 7 y a 8 días, 23:59:59 contra
>   00:00 del día siguiente, impago más reciente, sin planes, varios planes, formato del
>   endpoint y 404.
> - Componente: `loading` hasta que termine el pedido; manejar respuesta no OK y error de red;
>   una fecha `YYYY-MM-DD` con `new Date()` se interpreta en UTC y puede mostrar un día menos.
> - Código: [CoverageService](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Services/CoverageService.php) ·
>   [Coverage](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Models/Coverage.php) · [DemoSeeder](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/database/seeders/DemoSeeder.php) ·
>   [CoverageBadge.vue](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/resources/js/components/CoverageBadge.vue)

## Tarea 3 · Pregunta de criterio

> [!INFO] 📌 Resumen ejecutivo
> | Tema | Resumen |
> |---|---|
> | **Problema** | Elegir cómo mandar cada noche el aviso de vencimiento a los clientes, entre 4 diseños que hoy funcionan con 50.000 usuarios. |
> | **Impacto** | Con 500.000 usuarios un mal diseño agota la memoria, no termina a tiempo, choca con el límite del proveedor de correo o manda avisos duplicados. |
> | **Causa** | Las 4 opciones funcionan a la escala actual; la diferencia aparece al crecer y cuando algo falla a mitad de camino. |
> | **Solución posible** | Elegir la opción que escale y tolere fallas, y sumarle lo que le falte: reintentos, no duplicar envíos (idempotencia), métricas y alertas. |
> | **Riesgo si se hace mal** | Clientes sin aviso o con avisos repetidos, y nadie se entera si el proceso falló. |
> | **Decisión** | {{estado:DECIDIDO}} Jose eligió el 28/11 la **opción C con el filtro en la base de B**: solo IDs con `chunkById(500)` y un job por usuario. Ver [su criterio](#t3-decision) y el [plan de implementación](confluence:Tarea 3 · Plan de implementación). |


**El problema:** un proceso nocturno revisa 50.000 usuarios y avisa por correo a quienes les
vence la cobertura en 7 días. Hay cuatro soluciones, las cuatro funcionan hoy.

![Las cuatro opciones](diagramas/t3-opciones.png)

| Opción | Cómo trabaja |
|---|---|
| A | carga **todos** los usuarios en memoria y manda cada correo en el momento |
| B | una consulta trae solo los que vencen; manda cada correo en el mismo loop |
| C | recorre en bloques de 500 y encola **un job por usuario** |
| D | SQL arma una tabla temporal; un comando aparte envía en lotes de 1.000 por la API del proveedor |

**Qué pide responder** (máximo una carilla, sin código):
1. Cuál sube a producción mañana y por qué.
2. Qué se rompe primero en las otras tres con **500.000** usuarios.
3. Qué le falta a la elegida: observabilidad, reintentos, [idempotencia](#g-idem).

Criterios para comparar: 🧠 memoria · ⏱️ tiempo total · 📮 límite de envíos del proveedor ·
🔁 reintentos · 📬 doble envío · 📈 métricas y alertas.

### La decisión de Jose: C con el filtro de B {#t3-decision}

![Flujo del aviso nocturno con la opción elegida](diagramas/t3-plan-flujo.png)

**Su idea:** la base filtra y devuelve solo los IDs de los usuarios a notificar, paginados con
`chunkById` en bloques de 500 (los bloques son solo de lectura). Por cada ID se despacha un job que
recibe únicamente ese ID, busca sus datos, valida que el usuario siga cumpliendo y envía. Los jobs van
a una cola compartida por los workers de todos los servidores.

**Sus argumentos:** separar la identificación de los destinatarios del envío, y aislar los fallos:
si falla un correo se reintenta solo ese job, sin reprocesar el bloque ni afectar al resto.

| Opción | Ventajas | Limitaciones | Riesgo con 500.000 usuarios (criterio de Jose) |
|---|---|---|---|
| A | simple; usa la regla real del service | todo en memoria; envío en serie | memoria y tiempo: hidratar cientos de miles de modelos bloquea o tira el proceso a mitad de la noche |
| B | consulta eficiente: trae solo la ventana | envío en serie en el mismo loop; copia la regla en SQL | el mismo problema que A, postergado: reducir el volumen no resuelve memoria, tiempo ni recuperación ante fallos |
| **C + filtro de B** ✔ | separa identificación y envío; aísla fallos; escala con workers; herramientas nativas de Laravel | necesita idempotencia, rate limit global y observabilidad (incluidos en el plan) | el límite del proveedor: se controla con un limitador global en Redis |
| D | gran potencial de rendimiento (envío por lotes) | más compleja; Jose no la implementó antes | fallos parciales de un lote, registro individual, reintentos sin duplicar; con N servidores, sin reserva atómica, dos toman la misma porción. **Optimización futura, no para mañana** |

**Aportes del agente que Jose aceptó:** la consulta como superconjunto barato y la regla exacta en el
job (no se copia a SQL); idempotencia por usuario, vencimiento y noche; `onOneServer()`; rate limit
global; distinguir errores temporales de permanentes. **Frecuencia, confirmada por Jose:** el proceso
corre cada noche y avisa todos los días a quienes están en la ventana de 7 días, como dice el enunciado.

> [!INFO] 📐 Plan de implementación
> Archivos, infraestructura, Docker, Redis, colas, consultas e índices, concurrencia, reintentos,
> observabilidad, pruebas con 50.000 y 500.000 usuarios, comandos y criterios de aceptación:
> [Tarea 3 · Plan de implementación](confluence:Tarea 3 · Plan de implementación). **Alcance acordado:
> documentar, no implementar.**

## Setup: se respeta el versionado

{{estado:DECIDIDO}} El `composer.lock` de la prueba exige PHP ≥ 8.4.1 aunque `composer.json`
diga `^8.3`. Como en un sistema legacy no sabemos qué tiene el servidor ni si actualizar
rompe algo, **se adapta el entorno, no el proyecto**: `composer install` sobre PHP ≥ 8.4.1,
nunca `composer update`. **Corre en Docker con PHP 8.4.28** (receta dentro del proyecto, lock
intacto, suite en verde). La inconsistencia y la receta se documentan en el PR. Detalle en
[Análisis técnico del repo](confluence:Análisis técnico del repo).

## Glosario

- **Abierto/cerrado** {#g-ocp}: principio de diseño: se agrega comportamiento nuevo sin modificar el código que ya funciona.
- **Bruto / neto** {#g-bruto}: bruto incluye los pagos cancelados; neto los excluye.
- **CONT-201** {#g-cont201}: requerimiento de contabilidad: el estado de cuenta reporta el bruto para conciliar con notas de crédito.
- **Idempotencia** {#g-idem}: correr el proceso dos veces no produce efectos dobles (p. ej. no manda dos correos).
- **IDOR** {#g-idor}: falla de seguridad: se accede a datos de otro cambiando un id en la URL.
- **Inyección de dependencias** {#g-di}: la clase recibe lo que necesita (p. ej. el repositorio) en lugar de crearlo; Laravel lo resuelve con su contenedor.
- **Pint** {#g-pint}: herramienta que formatea el código PHP con el estilo estándar de Laravel.
- **Query builder** {#g-qb}: constructor de consultas de Laravel; no aplica las reglas de los modelos, como excluir cancelados.
- **Repository (repositorio)** {#g-repo}: clase que concentra el acceso a los datos de una entidad (acá, pagos) detrás de una interfaz.
- **Seeder** {#g-seeder}: script que carga datos de ejemplo en la base.
- **SOP-114** {#g-sop114}: el ticket del cliente: el dashboard no cuadra con contabilidad.
- **Strategy (estrategia)** {#g-strategy}: patrón de diseño: una regla intercambiable que el consumidor elige; acá, con o sin cancelados.
