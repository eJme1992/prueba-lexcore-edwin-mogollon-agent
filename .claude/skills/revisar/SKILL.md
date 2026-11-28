---
name: revisar
description: Autorevisión de un cambio antes de commitearlo o de mostrarlo a Jose. Usar siempre antes de un commit en el repo de la prueba.
---
# Revisar antes de commitear

Mirá el diff entero (`git diff --staged`) y respondé cada punto. Si uno falla, no se commitea.

- [ ] **Tests:** `php artisan test` en verde. Hay un test nuevo para lo que cambió, y verifica
      valores, no solo estructura.
- [ ] **Estilo:** `vendor/bin/pint --test` sobre los archivos tocados.
- [ ] **Alcance:** el diff hace una sola cosa. No mezcla tareas. Sin cambios de paso.
- [ ] **Consumidores:** todo lo que usaba el código cambiado sigue funcionando (jobs, comandos,
      endpoints).
- [ ] **Datos y fechas:** montos en centavos enteros; fechas con Carbon y la zona de
      `config('app.timezone')`; los límites del día están probados.
- [ ] **Consultas:** sin N+1; Eloquent respeta los scopes (SoftDeletes) salvo que se
      documente lo contrario.
- [ ] **Seguridad:** entradas validadas; acceso a datos de otro usuario (IDOR) considerado.
- [ ] **Despliegue:** firmas usadas por jobs en cola intactas o con compatibilidad; migraciones
      reversibles.
- [ ] **Comentarios y docblocks:** releídos en cada archivo tocado; ninguno describe el comportamiento anterior.
- [ ] **Commit:** mensaje en imperativo, el porqué en el cuerpo, ticket si aplica.
- [ ] **Bitácora:** si la IA propuso algo relevante en este cambio, ya está registrado.
