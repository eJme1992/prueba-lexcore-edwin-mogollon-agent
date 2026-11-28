---
name: depurar
description: Resolver un bug, sobre todo los complejos (números que no cuadran, comportamiento distinto entre consumidores, tests en verde que esconden el error). Usar ante un ticket de bug o un resultado inesperado.
---
# Depurar

Regla: **reproducir antes de explicar, test antes de arreglar.**

1. **Reproducí** con datos reales o del seeder y un comando concreto. Anotá el valor
   observado y el esperado. Si no se reproduce, no hay diagnóstico: volvé a `entorno`.
2. **Escribí el test que falla** y fija el comportamiento correcto. Si un test existente
   codifica el bug, corregilo y explicá por qué en el commit.
3. **Causa raíz**, no síntoma: ¿por qué el código hace esto? Señalá la línea.
4. **Todos los consumidores** del código afectado (`grep -rn` del método, la clase, la
   tabla). Si dos consumidores necesitan cosas distintas, el arreglo es separarlos con
   nombres que digan cuál es cuál, no un parámetro ambiguo.
5. **Arreglo mínimo** que respete `politicas/codigo.md`. Nada de refactors de paso.
6. **Seguridad de despliegue:** ¿cambia una firma o un nombre que usa un job encolado, un
   comando o una API pública? ¿Hay datos que migrar? Documentalo.
7. **Verificá:** el test nuevo pasa, la suite entera en verde, el síntoma reproducido ya no
   aparece. Pasá por `revisar` antes del commit.
8. Documentá en SOLUCION.md: síntoma · reproducción · causa · por qué el arreglo ingenuo
   falla (si lo hay) · arreglo · tests · riesgos.

Si el arreglo obliga a elegir un comportamiento de negocio, pará y usá `decidir`.
