# Informe de la Resolución del Proyecto
*M2 Blocks - Lógica para Cs. de la Computación - 2025*

**Comisión `[21]`**:
- `[Echavarria Agustín]`
- `[Felder David ]`
---
Introducción

El presente informe describe el desarrollo del videojuego M2 Blocks, una propuesta interactiva inspirada en mecánicas de combinación de bloques similares a juegos como 2048. El objetivo principal es implementar una experiencia dinámica donde los jugadores disparan bloques numerados sobre una grilla, buscando generar combinaciones que aumenten su puntaje. El proyecto fue desarrollado utilizando React para la interfaz gráfica y Prolog para la lógica del juego, integrando ambas tecnologías para lograr una jugabilidad fluida y una lógica robusta.
## Implementación en Prolog
#### **Solucion de requeriminetos funcionales a nivel de estrategia**
- Los requerimientos que implicaron la generacion de bloques, aplicacion de gravedades, merge de bloques, limpieza de bloques fuera
fd ed sotcefe y ognar ed





- Con respecto a bloque maximo agregado al rango y bloque eliminado del rango se lo maneja desde la parte de typescript, en la clase game. Se almacena en una variable global el maximo total y en base a este se va calculando en cada disparo si se debe avisar que se agregó un nuevvo bloque al rango o si se elimino. Para hacer esto, encontramos un patron a través de las potencias de dos, donde dividiendo el maximo total por una  potencia de dos (en algunos casos 2 a la 9 y luego 2 a la 10) podemos obtener el bloque que debe ser sacado del rango de disparo.
-Los carteles con avisos se manejan todos desde el front end siendo disparados por la clase game y su estilo es dado por index.css.
