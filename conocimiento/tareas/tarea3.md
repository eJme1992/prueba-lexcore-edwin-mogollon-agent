# Tarea 3 · pregunta de criterio

Método: skill `decidir`. Enunciado: `PREGUNTA_CRITERIO.md` del repo de la prueba y
`conocimiento/prueba.md` §Tarea 3. Límite: una cuartilla, sin código.

1. Prepará para Jose una tabla A/B/C/D: qué hace bien, qué se rompe primero con 500.000
   usuarios (memoria, tiempo de ejecución, rate limit del proveedor, reintentos, doble envío,
   transacción larga), y qué le falta.
2. Jose elige. Le hacés preguntas si su elección deja huecos (idempotencia por usuario y
   ventana, reintentos con backoff, métricas de enviados/fallidos, alertas si el proceso no
   corre, `withoutOverlapping`, rate limit).
3. Redactás la respuesta con SU elección y SU razonamiento, en ≤ 1 cuartilla. Anotá en la
   bitácora qué parte del razonamiento propuso la IA y qué corrigió o descartó él.

## Estado (28/11)
- Elegida por Jose: **C con el filtro de B** (ver `datos/decisiones.md`). SOLUCION.md §Tarea 3 escrita con su criterio (214 palabras, una cuartilla; link a Análisis de la tarea en el punto 3).
- Plan de implementación: Confluence "Tarea 3 · Plan de implementación" (884809), fuente `salidas/confluence/plan-t3.md`.
  Diagramas nuevos `t3-plan-flujo` y `t3-plan-infra`; `t3-opciones` se conserva.
- Verificado en vendor (Laravel 13.24): attributes `MaxExceptions`, `Backoff`, `Timeout`, `UniqueFor`; **no existe `RetryFor`**
  (se usa `retryUntil()`); middlewares `RateLimitedWithRedis` y `ThrottlesExceptionsWithRedis`;
  `Symfony\Component\Mailer\Exception\UnexpectedResponseException` con el código SMTP en `getCode()`.
- Pendiente de Jose: confirmar la lectura de frecuencia (un aviso por noche dentro de la ventana).
