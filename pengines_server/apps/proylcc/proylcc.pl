:- module(proylcc, 
	[  
		randomBlock/2,
		shoot/5	
	]).

%############################################################################################################################################

/**
* randomBlock(+Grid, -Block) genera un bloque aleatorio según el maximo de la grilla.
*/
randomBlock(Grid,Random):-
	nonEmpty(Grid,Res),
	Res == [], % si la grilla está vacía, elige entre 2 y 4
	randomMember([2,4],Random).

randomBlock(Grilla, BlockAGenerar) :-
	gridMax(Grilla, MaximoGrilla), % obtiene el maximo de la grilla
	blockRange(MaximoGrilla, BloquesPosibles), % obtiene los bloques posibles según el maximo
	randomMember(BloquesPosibles, BlockAGenerar). % elige un bloque aleatorio de los posibles

% blockRange(+Max,-Blocks) Posibles bloques según el maximo en la grilla
blockRange(Max, Blocks) :-
( Max =< 8    -> Blocks = [2,4]
; Max =< 16   -> Blocks = [2,4,8]
; Max =< 32   -> Blocks = [2,4,8,16]
; Max =< 64   -> Blocks = [2,4,8,16,32]
; Max =< 512  -> Blocks = [2,4,8,16,32,64]           
; Max =< 1024 -> Blocks = [4,8,16,32,64,128]         % se retira el 2
; Max =< 2048 -> Blocks = [8,16,32,64,128,256]       % se retira el 4
; Max =< 8192 -> Blocks = [16,32,64,128,256,512]      % se retira el 8
; Max =< 16384 -> Blocks = [32,64,128,256,512,1024]     % se retira el 16
; Max =< 32768 -> Blocks = [64,128,256,512,1024,2048]   % se retira el 32
; Max =< 65536 -> Blocks = [128,256,512,1024,2048,4096] % se retira el 64
; Max =< 131072 -> Blocks = [256,512,1024,2048,4096,8192] % se retira el 128
; Max =< 262144 -> Blocks = [512,1024,2048,4096,8192,16384] % se retira el 256
; calculateBlockRange(Max, Blocks) % Para valores mayores a 262144
).


/**
 * calculateBlockRange(+Max, -Blocks)
 * Calcula la lista de posibles bloques para valores mayores a 262144
 * Basado en la regla: MaxBlock = 2^(log2(Max)-4), MinBlock = 2^(log2(Max)-9)
 */
calculateBlockRange(Max, Blocks) :-
    % Calcular el logaritmo en base 2 del máximo
    log2(Max, Log2Max),
    % Calcular exponente del máximo bloque (restar 4)
    ExpMax is floor(Log2Max) - 4,
    % Calcular exponente del mínimo bloque (restar 9)
    ExpMin is floor(Log2Max) - 9,
    % Generar la lista de potencias de 2 en ese rango
    generatePowersRange(ExpMin, ExpMax, Blocks).

/**
 * log2(+N, -Result)
 * Calcula el logaritmo en base 2 de N
 */
log2(N, Result) :-
    Result is log(N) / log(2).

/**
 * generatePowersRange(+MinExp, +MaxExp, -PowersList)
 * Genera una lista de potencias de 2 desde 2^MinExp hasta 2^MaxExp
 */
generatePowersRange(MinExp, MaxExp, PowersList) :-
    generatePowersRange_aux(MinExp, MaxExp, [], PowersList).

generatePowersRange_aux(Exp, MaxExp, Acc, PowersList) :-
    Exp > MaxExp,
    reverse(Acc, PowersList). % Invertir la lista para tener orden ascendente

generatePowersRange_aux(Exp, MaxExp, Acc, PowersList) :-
    Exp =< MaxExp,
    Power is 2**Exp,
    NextExp is Exp + 1,
    generatePowersRange_aux(NextExp, MaxExp, [Power|Acc], PowersList).


% nonEmpty(+Grid, -GridValues) extrae los valores no vacíos de la grilla
nonEmpty([], []).
nonEmpty([-|T], R) :- nonEmpty(T, R).
nonEmpty([H|T], [H|R]) :- H \= '-', nonEmpty(T, R).

% gridMax(+Grid,-Max) obtiene el maximo valor de la grilla
gridMax(Grid, Max) :-
	nonEmpty(Grid, Values),
	max_list(Values, Max).

% randomMember(+List,-Elem) elige un valor aleatorio de una lista 
randomMember(List, Elem) :-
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
	insertInColumn(Column, NumOfColumns, Grid, Block, GridInsertado),
	% Iniciar la lista de efectos con el efecto inicial de inserción
	Effects0 = [effect(GridInsertado, [])],
	% Verifico que no haya bloques en la grilla fuera de rango
	cleanBlockRange(GridInsertado,GridLimpio),
	% Si la grilla sin bloques fuera de rango es distinta a la grilla inicial, lo sumo a los effectos 
	% y proceso efectos, sino, proceso efectos normalmente
	( GridInsertado \= GridLimpio -> 
	(append(Effects0, [effect(GridLimpio, [])], Effects1), 
	processEffects(GridLimpio, NumOfColumns, Effects1, Effects))
	;
	(processEffects(GridInsertado, NumOfColumns, Effects0, Effects))
	).


/**
* insertInColumn(+Col, +NumCols, +Grid, +Bloque, -NewGrid)
* Encuentra la posición más alta disponible en la columna y reemplaza el valor en la grilla.
*/
insertInColumn(Col, NumCols, Grid, Block, NewGrid) :-
	Col0 is Col - 1,
	% Encontrar la primera posición libre desde abajo hacia arriba en la columna Col
	findInsertionPosition(Col0, NumCols, Grid, Pos),
	% Insertar el bloque directamente en esa posición
	PosRet is Pos + 1,
	replaceIn(PosRet, Block, Grid, NewGrid).

/**
 * findInsertionPosition(+Col0, +NumCols, +Grid, -Pos)
 * Encuentra la posición más alta para insertar un nuevo bloque en la columna Col0 (base 0).
* Busca desde la fila inferior hacia arriba hasta encontrar la posición más alta disponible.
*/
findInsertionPosition(Col0, NumCols, Grid, Pos) :-
	% Total de filas en la grilla
	gridLength(Grid, Len),
	Filas is Len div NumCols,
	% Iniciar búsqueda desde la fila inferior para encontrar la más alta disponible
	findHighestPosition(Col0, NumCols, Grid, Filas - 1, -1, Pos).

/**
* findHighestPosition(+Col0, +NumCols, +Grid, +FilaActual, +MejorPosicion, -PosicionFinal)
* Busca la posición más alta disponible en la columna.
* Recorre toda la columna y guarda la posición más alta que está vacía.
*/
findHighestPosition(Col0, NumCols, Grid, Fila, MejorPos, PosicionFinal) :-
	Fila >= 0,  % Mientras no hayamos llegado a la parte superior
	% Calcular posición en la grilla
	Pos is (Fila * NumCols) + Col0,
	% Verificar que Pos esté dentro de los límites de Grid
	gridLength(Grid, GridLen),
	Pos < GridLen,
	% Verificar si la posición está vacía
	elementAt(Pos, Grid, Elem),
	( Elem == '-' -> 
		% Si está vacía, actualizamos la mejor posición encontrada
		NuevaMejorPos = Pos
	; % Si no está vacía, mantenemos la mejor posición anterior
		NuevaMejorPos = MejorPos
	),
	% Seguimos buscando hacia arriba
	NuevaFila is Fila - 1,
	findHighestPosition(Col0, NumCols, Grid, NuevaFila, NuevaMejorPos, PosicionFinal).

% Caso base: llegamos a la parte superior de la columna y encontramos al menos una posición
findHighestPosition(_, _, _, -1, MejorPos, MejorPos) :-
	MejorPos \= -1.  
	
/**
 * 	replaceIn(+Indice, +NuevoElemento, +ListaOriginal, -ListaResultado)
 * Reemplaza el elemento en el índice especificado por un nuevo valor.
*/
replaceIn(1, Nuevo, [_|Resto], [Nuevo|Resto]).
replaceIn(N, Nuevo, [X|Resto], [X|RestoResultado]) :-
	N > 1,
	N1 is N - 1,
	replaceIn(N1, Nuevo, Resto, RestoResultado).


/*
* cleanBlockRange(+Grid,-GridRes). Recibe una grilla y si hay bloques fuera de rango en la misma, deuvuelve la grilla 
* con los bloques fuera de rango eliminados, sino devuelve la grilla que recibe por parametro
*/
cleanBlockRange(Grid, GridRes):-
	nonEmpty(Grid, GridNums),
	max_list(GridNums, Max),
	blockRange(Max, Posibles),
	min_list(GridNums, Min),
	Posibles = [First|_],
	(Min < First -> cleanElement(Grid, Min, GridRes);
	Grid = GridRes).

/**
 * cleanElement(+List, +Element, -CleanedList)
 * Recorre la lista y reemplaza todas las apariciones de Element por '-'.
 */
cleanElement([], _, []). 
cleanElement([Element|T], Element, ['-'|CleanedT]) :- 
	cleanElement(T, Element, CleanedT). 
cleanElement([H|T], Element, [H|CleanedT]) :- 
	H \= Element, 
	cleanElement(T, Element, CleanedT).


% Procesa la grilla, aplicando efectos de suma y gravedad hasta que no haya más cambios
processEffects(Grid, NumOfColumns, EffectsAcc, FinalEffects) :-
	% Intenta aplicar gravedad
	(applyGravity(Grid, NumOfColumns, NewGrid) ->
	% Si se aplicó gravedad, añade el efecto y continúa
	append(EffectsAcc, [effect(NewGrid, [])], EffectsAcc1),
	processEffects(NewGrid, NumOfColumns, EffectsAcc1, FinalEffects)
	; % Si no se aplica gravedades, se intenta sumar
	applyBlockSum(Grid, NumOfColumns, NewGrid, SumEffects) ->
		% Si hubo sumas, añade el efecto y continúa
		append(EffectsAcc, [effect(NewGrid, SumEffects)], EffectsAcc1),
		processEffects(NewGrid, NumOfColumns, EffectsAcc1, FinalEffects)
		; 
		FinalEffects = EffectsAcc
		).
	
/**
 * applyGravity(+Grid, +NumOfColumns, -NewGrid)
 * Aplica gravedad inversa a la grilla, moviendo los bloques hacia arriba si hay espacios vacíos.
 */
applyGravity(Grid, NumOfColumns, NewGrid) :-
	% Buscar un bloque que pueda moverse hacia arriba
	findGravityMove(Grid, NumOfColumns, 0, FromPos, ToPos),
	% Mover el bloque
	elementAt(FromPos, Grid, Block),
	FromPos0 is FromPos + 1,
	ToPos0 is ToPos + 1,
	replaceIn(FromPos0, '-', Grid, TempGrid1),
	replaceIn(ToPos0, Block, TempGrid1, NewGrid).
	
/**
 * findGravityMove(+Grid, +NumOfColumns, +StartIndex, -FromPos, -ToPos)
 * Encuentra un bloque que pueda moverse hacia arriba debido a la gravedad.
 */
findGravityMove(Grid, NumOfColumns, StartIndex, FromPos, ToPos) :-
	gridLength(Grid, GridLength),
	StartIndex < GridLength,
	elementAt(StartIndex, Grid, Elem),
	Elem \= '-',
	number(Elem),
	% Verificar si hay espacio vacío arriba
	ToPos is StartIndex - NumOfColumns,
	ToPos >= 0,
	elementAt(ToPos, Grid, '-'),
	FromPos = StartIndex.
	
findGravityMove(Grid, NumOfColumns, StartIndex, FromPos, ToPos) :-
	gridLength(Grid, GridLength),
	StartIndex < GridLength,
	NextIndex is StartIndex + 1,
	findGravityMove(Grid, NumOfColumns, NextIndex, FromPos, ToPos).
	
/**
* applyBlockSum(+Grid, +NumOfColumns, -NewGrid, -SumEffects)
* Busca bloques adyacentes del mismo valor y los suma, generando un nuevo bloque
* y registrando el efecto de la suma en SumEffects.
*/
applyBlockSum(Grid, NumOfColumns, NewGrid, SumEffects) :-
    % Buscar grupos de bloques adyacentes del mismo valor
    findAdjacentBlocks(Grid, NumOfColumns, 0, Blocks, Value),
    % Si encontramos bloques para sumar
    Blocks \= [],
    % En lugar de multiplicar por el número de bloques, combinar de a dos
    % Calcular el nuevo valor (suma de dos o tres bloques)
	length(Blocks,N),
	NewValue is Value * 2 ^ (N-1),   
	% Crear el efecto de nuevo bloque
	SumEffects = [newBlock(NewValue)],
	% Crear una nueva grilla con los bloques eliminados
	removeBlocks(Grid, Blocks, TempGrid),
    % Colocar el nuevo bloque en la posición del primer bloque del grupo
    [FirstPos|_] = Blocks,
	FirstPos0 is FirstPos + 1,
    replaceIn(FirstPos0, NewValue, TempGrid, NewGrid).

/**
 * findAdjacentBlocks(+Grid, +NumOfColumns, +StartIndex, -Blocks, -Value)
 * Encuentra un grupo de bloques adyacentes con el mismo valor.
 */
findAdjacentBlocks(Grid, NumOfColumns, StartIndex, Blocks, Value) :-
	gridLength(Grid, GridLength),
	StartIndex < GridLength,
	elementAt(StartIndex, Grid, Elem),
	Elem \= '-',
	number(Elem),
	% Buscar todos los bloques conectados con el mismo valor
	findall(Pos, connectedBlock(Grid, NumOfColumns, StartIndex, Elem, [], Pos), ConnectedPositions),
	% Si hay al menos dos bloques conectados
	countElements(ConnectedPositions, Len),
	Len > 1,
	% Devolver las posiciones y el valor
	Blocks = ConnectedPositions,
	Value = Elem.

findAdjacentBlocks(Grid, NumOfColumns, StartIndex, Blocks, Value) :-
	gridLength(Grid, GridLength),
	StartIndex < GridLength,
	NextIndex is StartIndex + 1,
	findAdjacentBlocks(Grid, NumOfColumns, NextIndex, Blocks, Value).

/**
* connectedBlock(+Grid, +NumOfColumns, +Pos, +Value, +Visited, -ConnectedPos)
* Encuentra todas las posiciones conectadas con el mismo valor usando DFS.
*/
connectedBlock(Grid, _NumOfColumns, Pos, Value, Visited, Pos) :-
	\+ member(Pos, Visited),
	Pos >= 0,
	gridLength(Grid, GridLength),
	Pos < GridLength,
	elementAt(Pos, Grid, Value).

connectedBlock(Grid, NumOfColumns, Pos, Value, Visited, ConnectedPos) :-
	\+ member(Pos, Visited),
	Pos >= 0,
	gridLength(Grid, GridLength),
	Pos < GridLength,
	elementAt(Pos, Grid, Value),
	% Marcar como visitado
	NewVisited = [Pos|Visited],
	% Obtener vecinos
	getNeighbors(Pos, NumOfColumns, Neighbors),
	% Buscar en los vecinos
	member(NextPos, Neighbors),
	connectedBlock(Grid, NumOfColumns, NextPos, Value, NewVisited, ConnectedPos).

/**
* getNeighbors(+Pos, +NumOfColumns, -Neighbors)
* Devuelve las posiciones adyacentes a una celda (arriba, abajo, izquierda, derecha).
*/
getNeighbors(Pos, NumOfColumns, Neighbors) :-
	% Calcular columna
	Col is Pos mod NumOfColumns,
	% Posiciones adyacentes
	Up is Pos - NumOfColumns,
	Down is Pos + NumOfColumns,
	% Verificar límites para izquierda y derecha
	(Col > 0 -> Left is Pos - 1 ; Left = -1),
	(Col < NumOfColumns - 1 -> Right is Pos + 1 ; Right = -1),
	% Filtrar posiciones inválidas
	include(validPosition(NumOfColumns), [Up, Down, Left, Right], Neighbors).

/**
 * validPosition(+NumOfColumns, +Pos)
 * Verifica si una posición es válida en la grilla.
 */
validPosition(NumOfColumns, Pos) :-
	Pos >= 0,
	Row is Pos div NumOfColumns,
	Row < 7.  % Siempre hay 7 filas 

/**
 * removeBlocks(+Grid, +Positions, -NewGrid)
 * Reemplaza los bloques en las posiciones especificadas por '-'.
 */
removeBlocks(Grid, [], Grid).
removeBlocks(Grid, [Pos|Rest], NewGrid) :-
	Pos0 is Pos + 1,
	replaceIn(Pos0, '-', Grid, TempGrid),
	removeBlocks(TempGrid, Rest, NewGrid).

/**
 * gridLength(+Grid, -Length)
 * Calcula la longitud de una lista , redefinido de length/2 para usarlo en calculos aritmeticos.
 */
gridLength([], 0).
gridLength([_|T], N) :- 
	gridLength(T, N1), 
	N is N1 + 1.

/**
 * countElements(+List, -Count)
 * Cuenta los elementos de una lista
 */
countElements([], 0).
countElements([_|T], N) :- 
	countElements(T, N1), 
	N is N1 + 1.


% elementAt(+Indice, +Lista, -Elemento) obtiene el elemento en la posición Indice de la lista Lista.
elementAt(0, [Cabeza|_], Cabeza).
elementAt(N, [_|Resto], Elemento) :-
    N1 is N - 1,
    elementAt(N1, Resto, Elemento).



