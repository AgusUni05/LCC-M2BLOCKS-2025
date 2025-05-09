:- module(proylcc, 
	[  
		randomBlock/2,
		shoot/5	
	]).

/**
* randomBlock(+Grid, -Block) genera un bloque aleatorio según el maximo de la grilla.
*/
randomBlock(Grid,Random):-
	non_empty(Grid,Res),
	Res == [], % si la grilla está vacía, elige entre 2 y 4
	random_member([2,4],Random).

randomBlock(Grilla, BlockAGenerar) :-
	grid_max(Grilla, MaximoGrilla), % obtiene el maximo de la grilla
	block_range(MaximoGrilla, BloquesPosibles), % obtiene los bloques posibles según el maximo
	random_member(BloquesPosibles, BlockAGenerar). % elige un bloque aleatorio de los posibles

% block_range(+Max,-Blocks) Posibles bloques según el maximo en la grilla
block_range(Max, Blocks) :-
( Max =< 8    -> Blocks = [2,4]
; Max =< 16   -> Blocks = [2,4,8]
; Max =< 32   -> Blocks = [2,4,8,16]
; Max =< 64   -> Blocks = [2,4,8,16,32]
; Max =< 512  -> Blocks = [2,4,8,16,32,64]           
; Max =< 1024 -> Blocks = [4,8,16,32,64,128]         % se retira el 2
; Max =< 2048 -> Blocks = [16,32,64,128,256]       % se retira el 4
; Max =< 8192 -> Blocks = [16,32,64,128,256,512]      % se retira el 8
; Max =< 16384 -> Blocks = [32,64,128,256,512,1024]     % se retira el 16
; Max =< 32768 -> Blocks = [64,128,256,512,1024,2048]   % se retira el 32
; Max =< 65536 -> Blocks = [128,256,512,1024,2048,4096] % se retira el 64
; Max =< 131072 -> Blocks = [256,512,1024,2048,4096,8192] % se retira el 128
; Max =< 262144 -> Blocks = [512,1024,2048,4096,8192,16384] % se retira el 256
).

% non_empty(+Grid, -GridValues) extrae los valores no vacíos de la grilla
non_empty([], []).
non_empty([-|T], R) :- non_empty(T, R).
non_empty([H|T], [H|R]) :- H \= '-', non_empty(T, R).

% grid_max(+Grid,-Max) obtiene el maximo valor de la grilla
grid_max(Grid, Max) :-
	non_empty(Grid, Values),
	max_list(Values, Max).

% random_member(+List,-Elem) elige un valor aleatorio de una lista 
random_member(List, Elem) :-
	length(List, Len),
	Len > 0,
	random(0, Len, Index),
	nth0(Index, List, Elem).

%############################################################################################################################################

/**
 * shoot(+Block, +Column, +Grid, +NumOfColumns, -Effects) 
 * Effects es la lista de grillas representando el efecto, en etapas, de combinar las celdas del camino Path
 * en la grilla Grid, con numero de columnas NumOfColumns. El digito - representa que la celda esta vacia. 
 */
shoot(Block, Column, Grid, NumOfColumns, Effects) :-
	insertar_en_columna(Column, NumOfColumns, Grid, Block, GridInsertado),
	% Iniciar la lista de efectos con el efecto inicial de inserción
	Effects0 = [effect(GridInsertado, [])],
	% Procesar los efectos de suma y gravedad
	process_effects(GridInsertado, NumOfColumns, Effects0, Effects).

% Procesa la grilla, aplicando efectos de suma y gravedad hasta que no haya más cambios
process_effects(Grid, NumOfColumns, EffectsAcc, FinalEffects) :-
	% Intenta realizar una suma
	(apply_block_sum(Grid, NumOfColumns, NewGrid, SumEffects) ->
		% Si hubo sumas, añade el efecto y continúa
		append(EffectsAcc, [effect(NewGrid, SumEffects)], EffectsAcc1),
		process_effects(NewGrid, NumOfColumns, EffectsAcc1, FinalEffects)
	; % Intenta aplicar gravedad si no hubo sumas
		apply_gravity(Grid, NumOfColumns, NewGrid) ->
		% Si se aplicó gravedad, añade el efecto y continúa
		append(EffectsAcc, [effect(NewGrid, [])], EffectsAcc1),
		process_effects(NewGrid, NumOfColumns, EffectsAcc1, FinalEffects)
	; % Si no hay más cambios, devuelve los efectos acumulados
		FinalEffects = EffectsAcc
	).

/**
 * apply_block_sum(+Grid, +NumOfColumns, -NewGrid, -SumEffects)
 * Busca bloques adyacentes del mismo valor y los suma, generando un nuevo bloque
 * y registrando el efecto de la suma en SumEffects.
 */
apply_block_sum(Grid, NumOfColumns, NewGrid, SumEffects) :-
    % Buscar grupos de bloques adyacentes del mismo valor
    find_adjacent_blocks(Grid, NumOfColumns, 0, Blocks, Value),
    % Si encontramos bloques para sumar
    Blocks \= [],
    % En lugar de multiplicar por el número de bloques, combinar de a dos
    % Calcular el nuevo valor (suma de dos o tres bloques)
	(length(Blocks,N), N == 2 -> 
		NewValue is Value * 2 ;
		NewValue is Value * 4
	),    
    % Crear el efecto de nuevo bloque
    SumEffects = [newBlock(NewValue)],
    % Crear una nueva grilla con los bloques eliminados
    remove_blocks(Grid, Blocks, TempGrid),
    % Colocar el nuevo bloque en la posición del primer bloque del grupo
    [FirstPos|_] = Blocks,
    reemplazar_en(FirstPos + 1, NewValue, TempGrid, NewGrid).

/**
 * find_adjacent_blocks(+Grid, +NumOfColumns, +StartIndex, -Blocks, -Value)
 * Encuentra un grupo de bloques adyacentes con el mismo valor.
 */
find_adjacent_blocks(Grid, NumOfColumns, StartIndex, Blocks, Value) :-
	grid_length(Grid, GridLength),
	StartIndex < GridLength,
	elemento_en(StartIndex, Grid, Elem),
	Elem \= '-',
	number(Elem),
	% Buscar todos los bloques conectados con el mismo valor
	findall(Pos, connected_block(Grid, NumOfColumns, StartIndex, Elem, [], Pos), ConnectedPositions),
	% Si hay al menos dos bloques conectados
	count_elements(ConnectedPositions, Len),
	Len > 1,
	% Devolver las posiciones y el valor
	Blocks = ConnectedPositions,
	Value = Elem.

find_adjacent_blocks(Grid, NumOfColumns, StartIndex, Blocks, Value) :-
	grid_length(Grid, GridLength),
	StartIndex < GridLength,
	NextIndex is StartIndex + 1,
	find_adjacent_blocks(Grid, NumOfColumns, NextIndex, Blocks, Value).

/**
 * connected_block(+Grid, +NumOfColumns, +Pos, +Value, +Visited, -ConnectedPos)
 * Encuentra todas las posiciones conectadas con el mismo valor usando DFS.
 */
connected_block(Grid, NumOfColumns, Pos, Value, Visited, Pos) :-
	\+ member(Pos, Visited),
	Pos >= 0,
	grid_length(Grid, GridLength),
	Pos < GridLength,
	elemento_en(Pos, Grid, Value).

connected_block(Grid, NumOfColumns, Pos, Value, Visited, ConnectedPos) :-
	\+ member(Pos, Visited),
	Pos >= 0,
	grid_length(Grid, GridLength),
	Pos < GridLength,
	elemento_en(Pos, Grid, Value),
	% Marcar como visitado
	NewVisited = [Pos|Visited],
	% Obtener vecinos
	get_neighbors(Pos, NumOfColumns, Neighbors),
	% Buscar en los vecinos
	member(NextPos, Neighbors),
	connected_block(Grid, NumOfColumns, NextPos, Value, NewVisited, ConnectedPos).

/**
 * get_neighbors(+Pos, +NumOfColumns, -Neighbors)
 * Devuelve las posiciones adyacentes a una celda (arriba, abajo, izquierda, derecha).
 */
get_neighbors(Pos, NumOfColumns, Neighbors) :-
	% Calcular fila y columna
	Row is Pos div NumOfColumns,
	Col is Pos mod NumOfColumns,
	% Posiciones adyacentes
	Up is Pos - NumOfColumns,
	Down is Pos + NumOfColumns,
	% Verificar límites para izquierda y derecha
	(Col > 0 -> Left is Pos - 1 ; Left = -1),
	(Col < NumOfColumns - 1 -> Right is Pos + 1 ; Right = -1),
	% Filtrar posiciones inválidas
	include(valid_position(NumOfColumns), [Up, Down, Left, Right], Neighbors).

/**
 * valid_position(+NumOfColumns, +Pos)
 * Verifica si una posición es válida en la grilla.
 */
valid_position(NumOfColumns, Pos) :-
	Pos >= 0,
	Row is Pos div NumOfColumns,
	Row < 7.  % Siempre hay 7 filas según la especificación

/**
 * remove_blocks(+Grid, +Positions, -NewGrid)
 * Reemplaza los bloques en las posiciones especificadas por '-'.
 */
remove_blocks(Grid, [], Grid).
remove_blocks(Grid, [Pos|Rest], NewGrid) :-
	reemplazar_en(Pos + 1, '-', Grid, TempGrid),
	remove_blocks(TempGrid, Rest, NewGrid).

/**
 * grid_length(+Grid, -Length)
 * Calcula la longitud de una lista (usada para evitar length/2 en cálculos aritméticos)
 */
grid_length([], 0).
grid_length([_|T], N) :- 
	grid_length(T, N1), 
	N is N1 + 1.

/**
 * count_elements(+List, -Count)
 * Cuenta los elementos de una lista
 */
count_elements([], 0).
count_elements([_|T], N) :- 
	count_elements(T, N1), 
	N is N1 + 1.

/**
 * apply_gravity(+Grid, +NumOfColumns, -NewGrid)
 * Aplica gravedad inversa a la grilla, moviendo los bloques hacia arriba si hay espacios vacíos.
 */
apply_gravity(Grid, NumOfColumns, NewGrid) :-
	% Buscar un bloque que pueda moverse hacia arriba
	find_gravity_move(Grid, NumOfColumns, 0, FromPos, ToPos),
	% Mover el bloque
	elemento_en(FromPos, Grid, Block),
	reemplazar_en(FromPos + 1, '-', Grid, TempGrid1),
	reemplazar_en(ToPos + 1, Block, TempGrid1, NewGrid).

/**
 * find_gravity_move(+Grid, +NumOfColumns, +StartIndex, -FromPos, -ToPos)
 * Encuentra un bloque que pueda moverse hacia arriba debido a la gravedad.
 */
find_gravity_move(Grid, NumOfColumns, StartIndex, FromPos, ToPos) :-
	grid_length(Grid, GridLength),
	StartIndex < GridLength,
	elemento_en(StartIndex, Grid, Elem),
	Elem \= '-',
	number(Elem),
	% Verificar si hay espacio vacío arriba
	ToPos is StartIndex - NumOfColumns,
	ToPos >= 0,
	elemento_en(ToPos, Grid, '-'),
	FromPos = StartIndex.
find_gravity_move(Grid, NumOfColumns, StartIndex, FromPos, ToPos) :-
	grid_length(Grid, GridLength),
	StartIndex < GridLength,
	NextIndex is StartIndex + 1,
	find_gravity_move(Grid, NumOfColumns, NextIndex, FromPos, ToPos).

% elemento_en(+Indice, +Lista, -Elemento) obtiene el elemento en la posición Indice de la lista Lista.
elemento_en(0, [Cabeza|_], Cabeza).
elemento_en(N, [_|Resto], Elemento) :-
    N1 is N - 1,
    elemento_en(N1, Resto, Elemento).

/**
 * insertar_en_columna(+Col, +NumCols, +Grid, +Bloque, -NewGrid)
 * Encuentra la posición más alta disponible en la columna y reemplaza el valor en la grilla.
 */
insertar_en_columna(Col, NumCols, Grid, Block, NewGrid) :-
    Col0 is Col - 1,
    % Encontrar la primera posición libre desde abajo hacia arriba en la columna Col
    encontrar_posicion_insercion(Col0, NumCols, Grid, Pos),
    % Insertar el bloque directamente en esa posición
    reemplazar_en(Pos + 1, Block, Grid, NewGrid).

/**
 * encontrar_posicion_insercion(+Col0, +NumCols, +Grid, -Pos)
 * Encuentra la posición más alta para insertar un nuevo bloque en la columna Col0 (base 0).
 * Busca desde la fila inferior hacia arriba hasta encontrar la posición más alta disponible.
 */
encontrar_posicion_insercion(Col0, NumCols, Grid, Pos) :-
    % Total de filas en la grilla
    grid_length(Grid, Len),
    Filas is Len div NumCols,
    % Iniciar búsqueda desde la fila inferior para encontrar la más alta disponible
    encontrar_posicion_mas_alta(Col0, NumCols, Grid, Filas - 1, -1, Pos).

/**
 * encontrar_posicion_mas_alta(+Col0, +NumCols, +Grid, +FilaActual, +MejorPosicion, -PosicionFinal)
 * Busca la posición más alta disponible en la columna.
 * Recorre toda la columna y guarda la posición más alta que está vacía.
 */
encontrar_posicion_mas_alta(Col0, NumCols, Grid, Fila, MejorPos, PosicionFinal) :-
    Fila >= 0,  % Mientras no hayamos llegado a la parte superior
    % Calcular posición en la grilla
    Pos is (Fila * NumCols) + Col0,
    % Verificar que Pos esté dentro de los límites de Grid
    grid_length(Grid, GridLen),
    Pos < GridLen,
    % Verificar si la posición está vacía
    elemento_en(Pos, Grid, Elem),
    ( Elem == '-' -> 
        % Si está vacía, actualizamos la mejor posición encontrada
        NuevaMejorPos = Pos
    ; % Si no está vacía, mantenemos la mejor posición anterior
        NuevaMejorPos = MejorPos
    ),
    % Seguimos buscando hacia arriba
    NuevaFila is Fila - 1,
    encontrar_posicion_mas_alta(Col0, NumCols, Grid, NuevaFila, NuevaMejorPos, PosicionFinal).

% Caso base: llegamos a la parte superior de la columna y encontramos al menos una posición
encontrar_posicion_mas_alta(_, _, _, -1, MejorPos, MejorPos) :-
    MejorPos \= -1.  % Aseguramos que se encontró al menos una posición


% calculamos la posición correcta en la fila superior
encontrar_posicion_mas_alta(Col0, NumCols, _, -1, -1, Pos) :-
    % Si estamos en la columna 1 (Col0=0), necesitamos una posición válida
    % Usar la posición en la fila más baja (que es la última fila)
    Pos is (6 * NumCols) + Col0.  % 6 = número de filas - 1

/**
 * reemplazar_en(+Indice, +NuevoElemento, +ListaOriginal, -ListaResultado)
 * Reemplaza el elemento en el índice especificado por un nuevo valor.
 */
reemplazar_en(1, Nuevo, [_|Resto], [Nuevo|Resto]).
reemplazar_en(N, Nuevo, [X|Resto], [X|RestoResultado]) :-
    N > 1,
    N1 is N - 1,
    reemplazar_en(N1, Nuevo, Resto, RestoResultado).