# Informe de la Resolución del Proyecto  
**M2 Blocks - Lógica para Cs. de la Computación - 2025**

**Comisión [21]:**  
- **Echavarria Agustín**  
- **Felder David**

---

## Introducción

El presente informe describe el desarrollo del videojuego **M2 Blocks**, una propuesta interactiva inspirada en mecánicas de combinación de bloques similares a juegos como 2048. El objetivo principal es implementar una experiencia dinámica donde los jugadores disparan bloques numerados sobre una grilla, buscando generar combinaciones que aumentan su puntaje.  
El proyecto fue desarrollado utilizando **React** para la interfaz gráfica y **Prolog** para la lógica del juego, integrando ambas tecnologías para lograr una jugabilidad fluida y una lógica robusta.

---

## Implementación en Prolog

Los requerimientos de generación de bloques, aplicación de gravedades, merges, limpieza de bloques fuera de rango y efectos de disparo, se implementan en Prolog, utilizando dos predicados principales importados al front-end: `shoot/5` y `randomBlock/2`.

El manejo del bloque máximo agregado o eliminado del rango se realiza en **TypeScript** (clase `Game.tsx`).  
Se almacena en una variable global el máximo total y, en base a este, se calcula en cada disparo si se debe avisar que se agregó o eliminó un bloque del rango.  
Para esto, se emplea un patrón basado en potencias de dos: dividiendo el máximo total por una potencia de dos (por ejemplo, 2⁹ y luego 2¹⁰), se determina el bloque a eliminar del rango de disparo.

La muestra de carteles con avisos se maneja íntegramente desde el front-end (clase `Game`), y su estilo es provisto por `index.css`, junto con los botones **booster** de bloque siguiente y de hint de jugada.

---

## Predicados en Prolog
### Estrategias
#### Principales

- **`randomBlock/2`**  
  Genera un bloque a disparar según el valor máximo actual en la grilla.
  - Si la grilla está vacía, elige aleatoriamente entre los bloques 2 y 4.
  - Si no, obtiene el valor máximo con `gridMax/2`, llama a `blockRange/2` para obtener los posibles valores generables y selecciona aleatoriamente uno de ellos mediante `randomMember/2`.

- **`shoot/5`**  
  Simula el disparo de un bloque en la grilla.
  - Inserta el bloque en la posición más alta disponible de la columna indicada.
  - Calcula combinaciones (merges), aplica gravedad invertida, limpia bloques fuera de rango y devuelve una lista de efectos paso a paso.
  - Utiliza siempre la grilla proporcionada como argumento, ya que Prolog no mantiene estado.
  - Emplea los predicados `insertInColumn/5`, `cleanBlockRange/2`, y `processEffects/4` para procesar todos los efectos.

---

#### Auxiliares

- **`blockRange/2`**  
  Define manualmente el rango de bloques posibles para cada valor máximo conocido utilizando condicionales.  
  Si el valor máximo supera 262144, delega el cálculo a `calculateBlockRange/2`.

- **`calculateBlockRange/2`**  
  Calcula los límites inferior y superior del rango generable:  
  - Inferior: 2^(log₂(Max) - 9)  
  - Superior: 2^(log₂(Max) - 4)  
  Luego llama a `generatePowerRange/3` para construir la lista de valores posibles.

- **`generatePowerRange/3`**  
  Genera todas las potencias de 2 entre las cotas inferior y superior (orden ascendente).

- **`insertInColumn/5`**  
  Inserta el bloque disparado en la posición más alta disponible de la columna especificada.  
  - Ajusta el índice de la columna (de 1-indexada a 0-indexada).
  - Utiliza `findInsertionPosition/4` para encontrar la posición libre más alta y `replaceIn/4` para actualizar la grilla.

- **`findHighestPosition/6`**  
  Predicado auxiliar para buscar la posición más alta disponible en una columna, recorriendo desde la base hacia arriba en pasos de 5 (una fila).

- **`cleanBlockRange/2`**  
  Elimina bloques que ya no son generables según el valor máximo actual en la grilla.
  - Filtra los espacios vacíos con `nonEmpty/2`.
  - Obtiene el máximo con `maxList/2`.
  - Calcula el rango generable con `blockRange/2`.
  - Elimina los bloques menores al mínimo mediante `cleanElement/2`.

- **`processEffects/4`**  
  Aplica recursivamente efectos de gravedad y merges mientras estos sean posibles.
  - Verifica si hay gravedad aplicable (`applyGravity/3`), si se aplica, agrega el efecto y continúa recursión.
  - Si no, verifica si hay combinaciones posibles (`applyBlockSum/4`).
  - Finaliza cuando no quedan más efectos, devolviendo la lista de transformaciones.

- **`applyGravity/3`**  
  Simula gravedad inversa: desplaza bloques hacia arriba si hay espacios vacíos encima.
  - Usa `findGravityMove/5` para detectar movimientos posibles.
  - Obtiene el valor con `elementAt/3` y actualiza la grilla con `replaceIn/4`.

- **`applyBlockSum/4`**  
  Implementa la lógica de combinación de bloques.
  - Usa `findAdjacentBlocks/5` para encontrar grupos adyacentes (búsqueda en profundidad).
  - Incrementa el valor según la fórmula: Valor * 2^(N-1), donde N es la cantidad de bloques fusionados.
  - Elimina los bloques originales con `removeBlocks/3` y coloca el nuevo bloque con `replaceIn/4`.

---

Queda agregar capturas con casos de test, completar conn aspectos positivos de la resolucion desafios que encontramos y explicar la parte de typescript destacada