:- module(proylcc, 
	[  
		randomBlock/2,
		shoot/5	
	]).

/**
* randomBlock(+Grid, -Block) genera un bloque aleatorio según el maximo de la grilla.
*/
randomBlock([-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-],Random):- % si la grilla está vacía, elige entre 2 y 4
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
shoot(Block, Column, Grid, NumOfColumns, [effect(NewGrid, [])]) :-
	insertar_en_columna(Column, NumOfColumns, Grid, Block, NewGrid).

% elemento_en(+Indice, +Lista, -Elemento) obtiene el elemento en la posición Indice de la lista Lista.
elemento_en(0, [Cabeza|_], Cabeza).
elemento_en(N, [_|Resto], Elemento) :-
    N1 is N - 1,
    elemento_en(N1, Resto, Elemento).

/**
 * insertar_en_columna(+Col, +NumCols, +Grid, +Bloque, -NewGrid)
 * Encuentra la posición válida en la columna y reemplaza el valor en la grilla.
 */
insertar_en_columna(Col, NumCols, Grid, Block, NewGrid) :-
    buscar_posicion_valida(Col, NumCols, Grid, 0, Index),
    Index1 is Index + 1 , 
    reemplazar_en(Index1, Block, Grid, NewGrid).

/**
 * buscar_posicion_valida(+Col, +NumCols, +Grid, +Offset, -Index)
 * Encuentra la primera posición vacía ('-') en la columna especificada.
 */
buscar_posicion_valida(Col, NumCols, Grid, Offset, Index) :-
    Pos is (Offset * NumCols) + (Col - 1), 	% Calcula la posición en la grilla
    elemento_en(Pos, Grid, Elem),           % Obtiene el elemento en esa posición
    ( Elem == '-' -> 
        Index = Pos                         % Si está vacío, devuelve el índice
    ;   NewOffset is Offset + 1,            % Si no, sube una fila
        buscar_posicion_valida(Col, NumCols, Grid, NewOffset, Index)
    ).

/**
 * reemplazar_en(+Indice, +NuevoElemento, +ListaOriginal, -ListaResultado)
 * Reemplaza el elemento en el índice especificado por un nuevo valor.
 */
reemplazar_en(1, Nuevo, [_|Resto], [Nuevo|Resto]).
reemplazar_en(N, Nuevo, [X|Resto], [X|RestoResultado]) :-
    N > 1,
    N1 is N - 1,
    reemplazar_en(N1, Nuevo, Resto, RestoResultado).

%#############################################################################################################################################
/*
shoot(2, 1, 
	[
		4,2,8,64,32,
		2,-,-,4,16,
		-,-,-,-,2,
		-,-,-,-,16,
		-,-,-,-,2,
		-,-,-,-,-,
		-,-,-,-,-
	], 5,
	[effect([
			4,2,8,64,32,
			2,-,-,4,16,
			2,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], []),
		effect([
			4,2,8,64,32,
			4,-,-,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(4)]),
		effect([
			8,2,8,64,32,
			-,-,-,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(8)])
	]
).

shoot(2, 2, 
	[
		4,2,8,64,32,
		2,-,-,4,16,
		-,-,-,-,2,
		-,-,-,-,16,
		-,-,-,-,2,
		-,-,-,-,-,
		-,-,-,-,-
	], 5,
	[
		effect([
			4,2,8,64,32,
			2,2,-,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], []),
		effect([
			4,-,8,64,32,
			-,8,-,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(8)]),
		effect([
			4,8,8,64,32,
			-,-,-,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], []),
		effect([
			4,16,-,64,32,
			-,-,-,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(16)])
	]
).

shoot(2, 3, 
	[
		4,2,8,64,32,
		2,-,-,4,16,
		-,-,-,-,2,
		-,-,-,-,16,
		-,-,-,-,2,
		-,-,-,-,-,
		-,-,-,-,-
	], 5,
	[
		effect([
			4,2,8,64,32,
			2,-,2,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], [])
	]
).

shoot(2, 4, 
	[
		4,2,8,64,32,
		2,-,-,4,16,
		-,-,-,-,2,
		-,-,-,-,16,
		-,-,-,-,2,
		-,-,-,-,-,
		-,-,-,-,-
	], 5,
	[
		effect([
			4,2,8,64,32,
			2,-,-,4,16,
			-,-,-,2,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], []),
		effect([
			4,2,8,64,32,
			2,-,-,4,16,
			-,-,-,4,-,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(4)]),
		effect([
			4,2,8,64,32,
			2,-,-,4,16,
			-,-,-,4,16,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-
		], []),
		effect([
			4,2,8,64,32,
			2,-,-,8,32,
			-,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(8), newBlock(32)]),
		effect([
			4,2,8,64,64,
			2,-,-,8,2,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(64)]),		
		effect([
			4,2,8,-,128,
			2,-,-,8,2,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-
		], []),			
		effect([
			4,2,8,8,128,
			2,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(128)]),			
		effect([
			4,2,-,16,128,
			2,-,-,-,2,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(16)])
	]
).

shoot(2, 5, 
	[
		4,2,8,64,32,
		2,-,-,4,16,
		-,-,-,-,2,
		-,-,-,-,16,
		-,-,-,-,2,
		-,-,-,-,-,
		-,-,-,-,-
	], 5,
	[
		effect([
			4,2,8,64,32,
			2,-,-,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,2,
			-,-,-,-,2,
			-,-,-,-,-
		], []),
		effect([
			4,2,8,64,32,
			2,-,-,4,16,
			-,-,-,-,2,
			-,-,-,-,16,
			-,-,-,-,4,
			-,-,-,-,-,
			-,-,-,-,-
		], [newBlock(4)])
	]
).
*/