# Tarea 2 · Investigación de decisiones de negocio

> [!INFO] Para qué es esta página
> Justificar las decisiones de la Tarea 2. La regla de cobertura admite varias lecturas; en un
> proyecto real las definiría el analista con los responsables del negocio. En esta prueba las
> resuelve **Jose**, y cada decisión se apoya en esta investigación: **cómo lo resuelven otros
> sistemas**, **las convenciones de Laravel** y, con mayor peso, **el marco contable y
> administrativo de México vigente en 2026**.
>
> **Contexto confirmado por Jose** {{estado:DECIDIDO}}: el empleador está en **Morelia, Michoacán
> (México)**. Por eso se aplican la Hora del Centro y las reglas contables y administrativas de
> México. Volver a: [Análisis de la tarea](confluence:Análisis de la tarea).

{{toc}}

## Matriz de decisiones

| | Pregunta | Opciones | Cómo lo resuelven otros / Laravel | Marco México 2026 | Recomendación del agente | Decisión de Jose |
|---|---|---|---|---|---|---|
| D1 | ¿Cuál es el plan "más reciente"? | `created_at` · `id` · `expires_at` | Laravel Cashier ordena las suscripciones por `created_at` descendente | — | `created_at` desc, desempate por `id` | {{estado:DECIDIDO}} OK: se sigue la recomendación (28/11) |
| D2 | ~~El seeder pierde `created_at`~~ | — | **falso positivo:** `db:seed` corre con `Model::unguarded()` y guarda el dato | — | no tocar la lógica del seeder; comentario explicativo | {{estado:DECIDIDO}} no aplica (28/11) |
| D3 | ¿En qué zona termina el día? | UTC (app) · zona del negocio · zona del usuario | guardar en UTC, evaluar en la zona del negocio | Husos Horarios 2022: Zona Centro UTC−6 fijo · CCF arts. 1178–1179: el día va de 24 a 24 y el último debe ser completo | "hoy" en `America/Mexico_City` vs fecha de `expires_at` | {{estado:DECIDIDO}} Hora del Centro (UTC−6), zona del empleador en Morelia, Michoacán (28/11) |
| D4 | Usuario sin planes | `expired` · `none` · `404` | `404` = recurso inexistente; el usuario existe | — | `200` + `expired` + `expires_at: null`; `404` solo si no existe el usuario | {{estado:DECIDIDO}} back según la recomendación + `contracted_at` (fecha de contratación del plan más reciente): si es `null` el front muestra **Contratar**, si no **Renovar** (28/11) |
| D5 | ¿Qué devuelve `currentExpiration()`? | siempre la del más reciente · solo si vigente · null si impago | el docblock dice "vencimiento **vigente**" | — | fecha solo si está vigente; si no, `null` | {{estado:DECIDIDO}} OK: se sigue la recomendación (28/11) |
| D6 | ¿`expiring_soon` incluye el día 7? | ≤ 7 · < 7 | el enunciado: "7 días o menos" | LFPC art. 76 Bis VIII (DOF 12/12/2025): aviso de renovación ≥ 5 días naturales | de 0 a 7 días naturales, incluido el 7 | {{estado:DECIDIDO}} A: cumple el enunciado y la ley mexicana (28/11) |
| D7 | Último plan impago, uno anterior pagado vigente | no activo (literal) · activo | Stripe corta acceso en `unpaid`, gracia en `past_due` | LFPC art. 7: respetar términos y plazos convenidos | regla literal + documentar el riesgo ante Profeco | {{estado:DECIDIDO}} A: no se contradice al negocio; se avisa el riesgo (28/11) |
| D8 | Endpoint sin autenticación | documentar · agregar auth | OWASP API1:2023 (BOLA), riesgo n.º 1 | LFPDPPP 2025: medidas de seguridad contra acceso no autorizado | riesgo **alto** documentado; propuesta Sanctum + Policy | {{estado:DECIDIDO}} A: fuera de alcance; se documenta (28/11) |

![Ventana de estados según los días que faltan](diagramas/t2-ventana.png)

La columna **Decisión de Jose** se completa cuando Jose elige; cada elección pasa a
`SOLUCION.md` con su porqué.

## Detalle por decisión

## D1 · ¿Cuál es el plan "más reciente"?
- **Otros sistemas:** Laravel Cashier define la relación de suscripciones de un usuario ordenada
  por `created_at` descendente: "la más reciente" es la última creada.
- **Por qué no `expires_at`:** un plan comprado después puede vencer antes que otro (por ejemplo, un
  plan mensual contratado después de uno semestral). "Reciente" habla de cuándo se contrató.
- **Desempate:** con el mismo `created_at`, el `id` mayor (autoincremental) es el último insertado.
- **Recomendación:** `orderByDesc('created_at')->orderByDesc('id')`.
- **Decisión de Jose** {{estado:DECIDIDO}}: OK, se sigue la recomendación.

## D2 · El seeder pierde `created_at` — falso positivo

> [!WARNING] ⚠️ Corrección: esta trampa no existe
> El análisis inicial (por lectura) concluyó que `Coverage::$fillable`, al no incluir `created_at`,
> hacía que el seeder lo descartara. **Al ejecutarlo antes de implementar, resultó falso:** el plan
> viejo de Pedro se guarda con `created_at` de hace 70 días. La causa está en Laravel: `db:seed`
> ejecuta los seeders dentro de `Model::unguarded()` (`SeedCommand`), y `$this->seed()` en los
> tests llama a ese mismo comando. Fuera del seeder, `Coverage::create()` sí lo descartaría.

- **Lo que se había analizado** (se conserva como registro): no abrir `$fillable`, porque es una
  lista blanca contra asignación masiva, y corregir el seeder con asignación explícita.
- **Decisión de Jose** {{estado:DECIDIDO}}: no se toca la lógica del seeder; se agrega un comentario
  que explica por qué `created_at` funciona, para que nadie caiga en la misma confusión.

## D3 · ¿En qué zona horaria termina el día?
- **México:** desde la Ley de los Husos Horarios (DOF 28/10/2022) no hay horario de verano salvo en
  la frontera norte; la **Zona Centro** (UTC−6 fijo, `America/Mexico_City`) cubre 26 estados.
- **Código Civil Federal:** cuando un plazo se cuenta por días, cada día es de 24 horas naturales,
  **de las 24 a las 24**, y **el día en que termina el plazo debe ser completo** (arts. 1178–1179,
  aplicables a las obligaciones por el art. 1956). Respalda "vence al final del día": la cobertura
  dura todo el día de `expires_at`.
- **Laravel:** la app está en UTC. Cambiar `app.timezone` afecta todas las fechas; mejor calcular
  "hoy" en la zona del negocio y comparar fechas, sin tocar cómo se guardan.
- **Recomendación:** activa mientras `hoy (America/Mexico_City) <= expires_at`. Con UTC, para un
  cliente en CDMX la cobertura "terminaría" a las 18:00 de su día.
- **Límite conocido:** Quintana Roo (UTC−5) y Baja California (con horario de verano) quedan con
  algunas horas de diferencia. El modelo no guarda la zona del usuario; se documenta.
- **Decisión de Jose** {{estado:DECIDIDO}}: se usa la **Hora del Centro (UTC−6,
  `America/Mexico_City`)**, porque es la zona del empleador (Morelia, Michoacán). Por la misma
  razón se tomaron como referencia las reglas contables y administrativas de México.

## D4 · ¿Qué responde el endpoint para un usuario sin planes?
- **Semántica HTTP:** `404` significa que el recurso no existe. El usuario sí existe; lo que no tiene
  es cobertura. Para un usuario inexistente, el route model binding ya responde `404`.
- **El componente:** sus estados son `active`, `expiring_soon`, `expired`, `loading` y `error`; un
  estado `none` obligaría a diseñar un estado visual nuevo.
- **Recomendación:** `200` con `{"status": "expired", "expires_at": null}`: para el cliente, "no
  tiene cobertura" se ve igual que "venció" (badge rojo y botón Renovar). Alternativa: `none`, si
  negocio quiere distinguir "nunca contrató" de "dejó vencer".
- **Decisión de Jose** {{estado:DECIDIDO}}: el back responde como se recomendó, pero **renovar no es
  lo mismo que contratar**. Primero se pensó una bandera (`has_plans`); Jose propuso algo mejor:
  devolver `contracted_at`, la fecha de contratación del plan más reciente (su `created_at`). Si
  nunca contrató, esa fecha no existe (`null`) y el front muestra **"Contratar"**; si existe,
  **"Renovar"**. Es un dato de negocio real en lugar de una bandera, y no agrega consultas: el
  plan más reciente ya se busca para D1.

| Situación | Respuesta | Botón del badge |
|---|---|---|
| nunca contrató | `{"status":"expired","expires_at":null,"contracted_at":null}` | Contratar |
| tuvo planes y ninguno está vigente | `{"status":"expired","expires_at":null,"contracted_at":"2026-09-19"}` | Renovar |

## D5 · ¿Qué devuelve `currentExpiration()`?
- **El propio código** dice "fecha de vencimiento **vigente**, o null". Vigente = en vigor hoy.
- **Riesgo de la otra lectura:** si devuelve la fecha de un plan impago futuro, el comando de soporte
  imprimiría "vencida (vence: en 5 días)", un mensaje contradictorio para un cliente.
- **Recomendación:** la fecha solo cuando la cobertura está activa (incluye `expiring_soon`); si no,
  `null`.
- **Decisión de Jose** {{estado:DECIDIDO}}: OK, solo si está vigente. El front no necesita la fecha de
  un plan vencido: para elegir el botón usa `contracted_at` (D4).

## D6 · ¿La ventana de `expiring_soon` incluye el día 7?
- **El enunciado** dice "a 7 días o menos": el 7 está incluido, y "vence hoy" (día 0) también.
- **México 2026:** la reforma al art. 76 Bis de la LFPC (DOF 12/12/2025, vigente desde el 13/12/2025)
  obliga a avisar una renovación automática **al menos 5 días naturales antes**. Una ventana de 7
  días cubre ese mínimo con margen.
- **Recomendación:** días naturales (no hábiles), de 0 a 7 inclusive, contados en la zona de D3.
- **Decisión de Jose** {{estado:DECIDIDO}}: de 0 a 7 días naturales inclusive, "para cumplir el
  enunciado y la ley mexicana".

## D7 · El último plan está impago, pero uno anterior pagado sigue vigente
- **La regla dada** es literal: activa solo si el plan **más reciente** está pagado y vigente.
- **Otros sistemas:** Stripe deja de dar acceso cuando la suscripción queda `unpaid`, y suele dar un
  período de gracia a `past_due`.
- **México:** la LFPC (art. 7) obliga al proveedor a respetar los términos y plazos convenidos; quitar
  la cobertura de un período ya pagado puede generar una queja ante Profeco.
- **Recomendación:** aplicar la regla literal (es la regla de negocio recibida) y documentar este
  caso como riesgo a revisar con negocio. El seeder no lo ejercita: el plan pagado de Pedro venció
  hace 40 días.
- **Decisión de Jose** {{estado:DECIDIDO}}: regla literal. "No podemos contradecir al negocio; sí
  avisar": el riesgo frente a la LFPC queda documentado para que negocio lo revise.

## D8 · El endpoint no tiene autenticación
- **OWASP:** *Broken Object Level Authorization* es el riesgo número 1 del API Security Top 10 de
  2023: cambiar el id en la URL muestra datos de otro usuario.
- **México:** la nueva LFPDPPP (vigente desde el 21/03/2025) obliga a medidas de seguridad
  administrativas, técnicas y físicas contra el acceso no autorizado a datos personales. El estatus
  de cobertura de un cliente de un servicio legal es un dato personal.
- **El proyecto** no tiene ningún sistema de autenticación (sin Sanctum; los usuarios no tienen
  contraseña). Agregarlo excede el alcance de la tarea.
- **Recomendación:** documentarlo como riesgo **alto** en `SOLUCION.md`, con la solución propuesta:
  autenticación (Sanctum) y una Policy que solo deje ver la propia cobertura.
- **Decisión de Jose** {{estado:DECIDIDO}}: documentar, fuera de alcance. "La investigación era para
  responder las definiciones faltantes, no para buscar definiciones nuevas."

> [!EXPAND] Fuentes
> - Ley de los Husos Horarios en los Estados Unidos Mexicanos, DOF 28/10/2022: <https://dof.gob.mx/nota_detalle.php?codigo=5670045&fecha=28/10/2022>
> - Código Civil Federal, arts. 1176–1180: <https://mexico.justia.com/federales/codigos/codigo-civil-federal/libro-segundo/titulo-septimo/capitulo-vi/>
> - Código Civil Federal, art. 1956: <https://mexico.justia.com/federales/codigos/codigo-civil-federal/libro-cuarto/primera-parte/titulo-segundo/capitulo-ii>
> - Reforma al art. 76 Bis LFPC, DOF 12/12/2025: <https://dof.gob.mx/nota_detalle.php?codigo=5775999&fecha=12/12/2025>
> - Ley Federal de Protección al Consumidor: <https://mexico.justia.com/federales/leyes/ley-federal-de-proteccion-al-consumidor/capitulo-ii>
> - LFPDPPP (nueva ley, DOF 20/03/2025): <https://www.diputados.gob.mx/LeyesBiblio/pdf/LFPDPPP.pdf>
> - OWASP API Security Top 10 2023: <https://owasp.org/projects/api-security-project>
> - Stripe, estados de suscripción: <https://docs.stripe.com/billing/subscriptions/overview>
> - Laravel, modo estricto de Eloquent: <https://laravel-news.com/shouldbestrict>
> - Cashier, relación de suscripciones ordenada por `created_at`: <https://laracasts.com/discuss/replies/135244>
