---
name: desarrollar
description: Implementar una funcionalidad nueva o completar una a medio construir (service, endpoint, componente, tests) siguiendo la estructura existente. Usar ante un pedido de feature o un TODO a completar.
---
# Desarrollar

1. **Leé el patrón existente** (`conocimiento/arquitectura.md` §4) y copiá su forma: dónde va
   la lógica, cómo se inyecta, cómo se nombra, cómo se responde. No agregues capas que el
   proyecto no tiene.
2. **Listá las ambigüedades** de la regla de negocio con opciones y consecuencias, y
   llevaselas a Jose con `decidir`. No se implementa sobre un supuesto sin confirmar.
3. **Tests primero** para los casos frontera (fechas límite, ausencia de datos, empates,
   errores). Reloj controlado con `Carbon::setTestNow()`.
4. **Implementá** respetando `politicas/codigo.md`: lógica en un solo lugar (el service),
   controller fino, formato de respuesta documentado.
5. **Frontend:** cubrí todos los estados (cargando, error de red, respuesta no OK, vacío) y
   mantené el estilo del componente existente.
6. **Verificá:** suite en verde, consumidores existentes (comandos, otros endpoints) siguen
   funcionando. Pasá por `revisar`.
7. Documentá en SOLUCION.md cada supuesto: qué se eligió, alternativas y por qué.
