# Flujo · Tarea 1 (SOP-114)

Orden obligatorio (D3: regresión antes de tocar):
1. Reproducí con el seeder: 150000. Anotá el número y el comando.
2. Escribí primero los tests que fijan el comportamiento correcto:
   - el dashboard (neto) excluye los pagos cancelados: 120000;
   - el estado de cuenta (bruto, CONT-201) los incluye: 150000; probalo a través del job o
     del método que use el job;
   - el endpoint devuelve el valor, no solo la estructura.
   Corregí el test existente que afirma 150000 para el dashboard y explicá por qué en el commit.
3. Corregí separando neto y bruto. Proponé a Jose los nombres y la forma (p. ej. Eloquent
   `Payment::query()` que respeta SoftDeletes para el neto, y `withTrashed()` explícito para
   el bruto). No dejes un método ambiguo que sirva a los dos.
4. Revisá que el job encolado siga funcionando (firma, nombre).
5. Commits sugeridos: test que expone el bug → arreglo → ajustes. Cada uno con la suite en
   verde, salvo que el primero sea a propósito un test en rojo (decidirlo con Jose).
6. SOLUCION.md §Tarea 1: síntoma · reproducción · causa raíz · por qué el arreglo ingenuo
   rompe CONT-201 · arreglo · tests · riesgos de despliegue.
