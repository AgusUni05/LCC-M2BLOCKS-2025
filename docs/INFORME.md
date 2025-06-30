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
  - Con `cleanBlockRange/2` limpia bloques fuera de rango, del tiro anterior, eliminando de a un número por tiro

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
  - Por convención, siempre que se llame a shoot/5 se va a consultar si es necesario limpiar bloques que esten fuera de rango.

- **`processEffects/4`**  
  Aplica recursivamente efectos de gravedad y merges mientras estos sean posibles.
  - Verifica si hay gravedad aplicable (`applyGravity/3`), si se aplica, agrega el efecto y continúa recursión.
  - Si no, verifica si hay combinaciones posibles (`applyBlockSum/4`).
  - Finaliza cuando no quedan más efectos, devolviendo la lista de transformaciones.
  - Por convención, siempre se va a consultar primero si hay que aplicar gravedades y luego se va a aplicar las sumas si se debe.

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
## Casos de test
Explotando la posibilidad de inicializar la grilla con valores predefinidos que nos brinda init/2, se muestran casos de test significativos de situaciones comunes a la hora de jugar al juego, mostrando capturas de pantalla del paso a paso que sucede en el momento.

### Gravedad luego de una suma
![grav1](/docs/images/Gravedad1.png) 

![grav2](/docs/images/gravedad2.png)

![grav3](/docs/images/gravedad3.png)

![grav4](/docs/images/gravedad4.png)

![grav5](/docs/images/gravedad5.png)

- En este caso vemos como luego de aplicarse una suma a izquierda luego de dispararse el 16, se produce una suma a izquierda y el 4 sube.

### Suma luego de aplicarse gravedad

![sumgrav1](/docs/images/sumaygravedad1.png)

![sumgrav2](/docs/images/sumaygravedad2.png)

![sumgrav3](/docs/images/sumaygravedad3.png)

![sumgrav4](/docs/images/sumaygravedad4.png)

![sumgrav5](/docs/images/sumaygravedad5.png)

![sumgrav6](/docs/images/sumaygravedad6.png)

- En este caso vemos como luego de sumarse a izquierda los dos 4, el 32 sube, luego se suman los dos 8 y finalmente los dos 32. Por desición de diseño, siempre primero se va a aplicar las gravedades necesarias y luego las sumas.

### Suma en cadena de números

![sumaprog1](/docs/images/sumaProgresiva1.png)

![sumaprog2](/docs/images/sumaprogresiva2.png)

![sumaprog3](/docs/images/sumaprogresiva3.png)

![sumaprog4](/docs/images/sumaprogresiva4.png)

![sumaprog5](/docs/images/sumaprogresiva5.png)

![sumaprog6](/docs/images/sumaprogresiva6.png)

- Aqui vemos como luego de dispararse el 8, se hacen las sumas correspondientes en cadena, siempre subiendo los bloques, respetando la gravedad invertida.

### Suma de a 3 bloques adyacentes

![sum3_1](/docs/images/sumade3_1.png)

![sum3_2](/docs/images/sumade3_2.png)

![sum3_3](/docs/images/sumade3_3.png)
- Consultas enviadas al servidor de prolog: 
  - init(Grid, NumOfColumns), randomBlock(Grid, Block), randomBlock(Grid, NextBlock)
  - shoot(4, 4, [-,-,-,4,2,-,-,-,-,4,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-], 5, Effects), last(Effects, effect(RGrid,_))
  - shoot(2, 2, [-,-,-,16,2,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-], 5, Effects), last(Effects, effect(RGrid,_))
### Suma de a 4 bloques adyacentes

![sum4_1](/docs/images/suma4_1.png)

![sum4_2](/docs/images/suma4_2.png)

![sum4_3](/docs/images/suma4_3.png)

### Muestra de carteles de nuevo bloque desbloqueado

![cartel1](/docs/images/muestraCartel1.png)

![cartel2](/docs/images/MuestraCartel2.png)

![cartel3](/docs/images/MuestraCartel3.png)

### Muestra de cartel y limpieza de bloques fuera de rango

![limp1](/docs/images/cartel2_1.png)

![limp2](/docs/images/cartel2_2.png)

![limp3](/docs/images/cartel2_3.png)

![limp4](/docs/images/cartel2_4.png)

![limp5](/docs/images/cartel2_5.png)

![limp6](/docs/images/cartel2_6.png)

![limp7](/docs/images/cartel2_7.png)

![limp8](/docs/images/cartel2_8.png)

- En este ejemplo, al disparar el 128, primero se limpia el 2 que esta fuera de rango (ya que no se genera mas como bloque a disparar), y luego se aplican las sumas correspondientes hasta llegar al 2048, y se muestran los respectivos carteles.

### Botones booster

![bot1](/docs/images/botones1.png)

![bot2](/docs/images/botones2.png)

![bot3](/docs/images/botones3.png)

![bot4](/docs/images/botones4.png)

![bot5](/docs/images/botones5.png)

---

## Estrategias TypeScript

A continuación, explicamos las estrategias de las funcionalidades llevadas a cabo por el front-end del juego, en la clase Game.tsx centrándose en el alto nivel y no en implementación.

### Variables importantes: 
`maxTotal` : se almacena en esta clase el valor máximo de la grilla para poder mostrar los carteles pertinentes. Lo hicimos en esta capa porque nos resulta más entendible para la realización de los carteles. 

`nextBlock` : se lo inicializa al arrancar el juego para almacenar el segundo bloque, luego de un disparo su valor se lo pasa al bloque actual a disparar y se le asigna el random Block generado por prolog.

`hintResults` : es un arreglo de hintResult, siendo esta una interface que va a guardar un maxBlock y un comboCount. Tiene una componente por cada carril de la grilla.

### Mensajes y Botones

#### Mensajes de Combo xN

Cada vez que un disparo genera una combinación de bloques (fusión mediante la lógica de `newBlock`), se incrementa un contador de combos. Este contador se reinicia con cada nuevo disparo.
El juego muestra un cartel temporal como "Combo x2", "Combo x3", etc., durante 2.5 segundos, y se actualiza si el combo crece antes de que desaparezca. Esto refuerza visualmente el efecto de "jugadas en cadena".

#### Mensajes de Nuevos Bloques 
(New Max Block, New Block Added, Eliminated Block)

Cada vez que se genera un bloque nuevo que supera al máximo histórico (`maxTotal`), se muestran secuencialmente estos mensajes:
- New Max Block: Informa el nuevo valor desbloqueado.
- New Block Added: Calcula qué bloque nuevo se habilita en el rango de generación (por ejemplo, si se desbloquea el 4096, se puede empezar a generar el 512) aplicando los cálculos de potencias correspondientes, consistentes con el enunciado del proyecto.
- Eliminated Block: Si el rango cambia, también se elimina un bloque de menor valor (e.j., dejar de generar el 2).

Cada mensaje se muestra por un tiempo breve, en secuencia, para no saturar al jugador.

#### Botón de Bloque Siguiente
El botón "Siguiente" permite al jugador ver durante 5 segundos cuál será el próximo bloque a disparar. Al iniciarse el juego por primera vez con `initGame()`, se obtiene el próximo bloque a disparar y su siguiente, y a partir de ahí, luego de cada disparo, se actualiza el bloque próximo, manteniendo los dos bloques en variables. Los dos bloques (actual y siguiente) se van a mantener en todo momento, independientemente de que el jugador presione o no el botón booster bloque siguiente.

#### Botón de Pista
El botón "Pista" calcula una sugerencia para cada carril enviando una consulta de disparo por cada línea, analizando las sumas que se harían (combos x N) y el bloque máximo que se obtendría a partir de disparar en ese carril, todo esto se obtiene recorriendo la lista de efectos que se obtiene de la consulta enviada a prolog.

#### Técnica del board-container
Originalmente, los carteles de pista (hints) se superponian en el centro del juego.
Para resolver esto, se encapsuló el componente Board dentro de un contenedor llamado board-container. Este contenedor actúa como referencia de posicionamiento relativa, permitiendo que cada cartel de pista se ubique directamente encima de su carril correspondiente. Esta técnica mejora la precisión visual sin alterar la lógica del tablero.

#### Mensajes de Game Over
Se verifica si la grilla se completó después de procesar todos los efectos de animaciones, si no se encuentra ningún espacio vacio('-') se setea game over en true. Esto activa un modal que hace  aparecer un cartel con un mensaje de game over y la puntuacion final. Dentro de ese cartel aparecerá el boton de resetear juego.

#### Botón de Resetear Juego
Al hacer click en "Jugar de nuevo" se reestablecen todos los valores iniciales  y se llama a `initGame()` para generar una nueva grilla y bloques.

#### Formateo de bloques con números grandes
En la clase `Block.tsx`, se agregó la función `formatBlockValue()`, donde esta va a formatear el valor del bloque dependiendo de la unidad del valor que le llega por parámetro, donde si el número es menor a 10.000 se deja como esta, pero si es mayor o igual a 10.000 se trunca quitándole tres ceros y al valor que le queda se le va a concatenar una "K" (representando la unidad de mil), o si el número es mayor a 1.000.000 se trunca quitándole seis ceros, y concatenandole al valor que queda una "M" (representando la unidad de millon). Esto facilita la lectura de los valores de los bloques, cuando se llegan a estos números grandes, generando una mejor experiencia de juego.

#### Coloración de bloques de valores grandes
En la clase `util.ts` se modificó la función `numberToColor()` de manera que, para valores pequeños predefinidos esta va a devolver el color en hexadecimal como lo hacía antes, pero para números mayores a 262144, va a retornar de manera génerica un color en hexadecimal único para este valor, asegurándose que sea consistente este color para toda la partida, y entre partidas. Esto se va a hacer aplicándole una función de hash al número, luego se le va a aplicar una corrección de saturación y brillo para mejorar la tonificación del color, y con estos datos se va a devolver el color en hexadecimal correspondiente.

# Conclusión
La integración de Prolog y TypeScript en el desarrollo de M2 Blocks permitió explotar al máximo las ventajas de la programación lógica. Gracias a Prolog, fue posible expresar de manera concisa y declarativa reglas complejas como la gravedad invertida, la detección de combinaciones y la generación de efectos en la grilla, utilizando patrones y recursividad de forma natural. Esto facilitó la implementación de la lógica del juego, haciendo el código más claro, fácil de modificar y de extender para nuevas reglas o boosters. Por su parte, TypeScript y React aportaron una interfaz moderna y dinámica, permitiendo una comunicación fluida con el motor lógico y una experiencia de usuario atractiva. La combinación de ambos enfoques resultó en una solución robusta, modular y mantenible, que aprovecha la expresividad de Prolog para la lógica y la versatilidad de TypeScript para la presentación y la interacción.