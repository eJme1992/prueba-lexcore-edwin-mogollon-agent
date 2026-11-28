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
> | **Solución posible** | Separar el cálculo en dos: **neto** (sin cancelados) para el dashboard y **bruto** (con cancelados) para el estado de cuenta de contabilidad. Primero los tests que fijan los dos números. |
> | **Riesgo si se hace mal** | El arreglo rápido (filtrar cancelados en el cálculo actual) corrige el dashboard y **rompe el estado de cuenta** que usa contabilidad (CONT-201). |
> | **Decisión pendiente** | {{estado:PENDIENTE}} Los nombres y la forma de los dos cálculos (Jose). |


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

**Cómo se arregla (propuesta):** separar los dos números en dos métodos con nombres claros.

![Arreglo propuesto: neto y bruto separados](diagramas/t1-arreglo.png)

| 🧪 Test (se escribe **antes** del arreglo) | Espera |
|---|---|
| Dashboard / neto excluye cancelados | 120.000 |
| Estado de cuenta / bruto los incluye | 150.000 |
| El endpoint devuelve el **valor**, no solo la estructura | 120.000 |
| Corregir `test_dashboard_shows_total_revenue` | de 150.000 a 120.000 |

> [!NOTE] 🧩 Pendiente de Jose
> Los nombres y la forma exacta de los dos métodos.

> [!EXPAND] Para seniors: despliegue y alcance
> - **Job en cola:** `GenerateMonthlyStatementJob` es `ShouldQueue`. Debe seguir recibiendo
>   `userId` con la misma firma; si se renombra lo que usa, los jobs ya serializados pueden
>   fallar al procesarse. En local no se ve (cola `sync`).
> - **"El periodo":** el ticket habla del periodo contable, pero el dashboard suma todo el
>   histórico. Se documenta como supuesto; no se cambia sin pedido.
> - Solo cuenta `status = paid`: pending y failed quedan fuera, correcto.
> - Código: [DashboardService](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Services/DashboardService.php) ·
>   [el job](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/app/Jobs/GenerateMonthlyStatementJob.php) · [DashboardTest](https://github.com/pjvgit/prueba-lexcore-edwin-mogollon/blob/main/tests/Feature/DashboardTest.php)

## Tarea 2 · Estatus de cobertura

> [!INFO] 📌 Resumen ejecutivo
> | Tema | Resumen |
> |---|---|
> | **Problema** | La feature que dice si un cliente **tiene cobertura vigente** está a medio construir: no hay lógica, ni endpoint, ni componente visual, ni tests. |
> | **Impacto** | Sin ella, el cliente y soporte no saben si un plan está activo, por vencer o vencido. El comando de soporte hoy responde siempre "vencida". |
> | **Causa** | Trabajo incompleto, y una regla de negocio con **8 puntos ambiguos** (qué plan cuenta, en qué zona horaria termina el día, qué pasa sin planes, entre otros). |
> | **Solución posible** | Un único servicio que aplique la regla en un solo lugar, un endpoint que exponga el estado, un badge con los 5 estados y tests de cada caso límite (vence hoy, venció ayer, 7 vs 8 días, impago). |
> | **Riesgo si se hace mal** | Marcar como vencido a quien vence hoy, o como activo a quien tiene el último plan impago. Además, el endpoint queda abierto a cualquiera (🔒 IDOR). |
> | **Decisión pendiente** | {{estado:PENDIENTE}} Las 8 interpretaciones D1–D8 (Jose), antes de programar. |


**La regla:** un usuario tiene cobertura activa si su **plan más reciente** está **pagado** y
**no venció**. Vence **al final del día** de la fecha de vencimiento.

**Qué falta construir:** `isCoverageActive()` y `currentExpiration()` en el service, el
endpoint `GET /api/users/{user}/coverage`, el componente `CoverageBadge.vue` (active ·
expiring_soon · expired · loading · error) y los tests de casos límite.

![La regla como diagrama de flujo, con sus puntos ambiguos](diagramas/t2-regla.png)

Cada rombo o caja violeta (◆) es un punto donde **la regla admite más de una lectura**. La
prueba pide decidir y justificar cada uno.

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
| ⚠️ | El seeder intenta fijar `created_at` y el modelo lo ignora | los dos planes de Pedro empatan en "más reciente" |
| ⚠️ | `expires_at` se carga a las 00:00 | comparar con "ahora" marca a Luis vencido todo el día |
| ⚠️ | Zona horaria fija en UTC | "fin del día" ¿de quién? |
| ⚠️ | `coverage:resend` imprime "vencida (vence: fecha)" | con un plan impago futuro diría "vencida, vence en 5 días" |
| 🔒 | El endpoint no tiene autenticación ([IDOR](#g-idor)) | cualquiera ve la cobertura de cualquier usuario |
| ⚠️ | `User` no usa `HasFactory` y `UserFactory` no coincide con la tabla (ejecutado) | los tests deben crear usuarios con `User::create` |

### Decisiones pendientes

| | Duda | Opciones | Estado |
|---|---|---|---|
| D1 | ¿Cuál es el plan "más reciente"? | por `created_at` (+ desempate por id) · por id · por `expires_at` | {{estado:PENDIENTE}} |
| D2 | El seeder pierde `created_at` | corregir modelo/seeder · desempatar por id · solo documentar | {{estado:PENDIENTE}} |
| D3 | ¿"Fin del día" en qué zona? | la de la app (UTC) · la del usuario (no existe en el modelo) | {{estado:PENDIENTE}} |
| D4 | Usuario sin planes | expired · none · 404 | {{estado:PENDIENTE}} |
| D5 | ¿Qué devuelve `currentExpiration()`? | siempre la fecha del más reciente · solo si está activo · null si impago | {{estado:PENDIENTE}} |
| D6 | Ventana de expiring_soon | ≤ 7 días, incluye el día 7 · < 7 | {{estado:PENDIENTE}} |
| D7 | Más reciente impago pero hay otro pagado vigente | no activo (regla literal) · activo | {{estado:PENDIENTE}} |
| D8 | Endpoint sin autenticación | documentar · agregar middleware (amplía el alcance) | {{estado:PENDIENTE}} |

> [!NOTE] 🧩 Las decide Jose
> Cada decisión va a `SOLUCION.md` con lo elegido, las alternativas y el porqué. Es parte
> de lo que se evalúa.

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
> | **Decisión pendiente** | {{estado:PENDIENTE}} La opción y el argumento son de Jose; el agente prepara la comparación. |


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

> [!NOTE] 🧩 Pendiente de Jose
> La elección y su razonamiento son de Jose. El agente prepara la comparación y redacta con
> su argumento.

## Setup: se respeta el versionado

{{estado:DECIDIDO}} El `composer.lock` de la prueba exige PHP ≥ 8.4.1 aunque `composer.json`
diga `^8.3`. Como en un sistema legacy no sabemos qué tiene el servidor ni si actualizar
rompe algo, **se adapta el entorno, no el proyecto**: `composer install` sobre PHP ≥ 8.4.1,
nunca `composer update`. **Corre en Docker con PHP 8.4.28** (receta dentro del proyecto, lock
intacto, suite en verde). La inconsistencia y la receta se documentan en el PR. Detalle en
[Análisis técnico del repo](confluence:Análisis técnico del repo).

## Glosario

- **Bruto / neto** {#g-bruto}: bruto incluye los pagos cancelados; neto los excluye.
- **CONT-201** {#g-cont201}: requerimiento de contabilidad: el estado de cuenta reporta el bruto para conciliar con notas de crédito.
- **Idempotencia** {#g-idem}: correr el proceso dos veces no produce efectos dobles (p. ej. no manda dos correos).
- **IDOR** {#g-idor}: falla de seguridad: se accede a datos de otro cambiando un id en la URL.
- **Query builder** {#g-qb}: constructor de consultas de Laravel; no aplica las reglas de los modelos, como excluir cancelados.
- **Seeder** {#g-seeder}: script que carga datos de ejemplo en la base.
- **SOP-114** {#g-sop114}: el ticket del cliente: el dashboard no cuadra con contabilidad.
