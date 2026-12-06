%% =====================================================================
%% PROGRAMA: Biblioteca escolar - consulta y prestamo de libros
%% Lenguaje: Prolog (SWI-Prolog)
%% Para cargarlo:   ?- [biblioteca].
%% Para el menu:    ?- iniciar.
%% =====================================================================

:- use_module(library(lists)).
:- use_module(library(readutil)).     % para read_line_to_string/2

%% ---------------------------------------------------------------------
%% 1. CONSTANTES
%% En Prolog las constantes son atomos (empiezan con minuscula) o numeros.
%% Aqui definimos valores fijos que usa el programa.
%% ---------------------------------------------------------------------
dias_prestamo(7).          % un libro se presta por 7 dias
multa_por_dia(5).          % la multa es de 5 pesos por dia de retraso
limite_libros(2).          % un alumno puede tener maximo 2 libros

%% ---------------------------------------------------------------------
%% 2. HECHOS
%% Informacion que la biblioteca ya conoce.
%%
%% ESTRUCTURAS: libro(Titulo, Autor, Categoria, Anio) es una estructura
%% (termino compuesto) con 4 argumentos. Se usa dentro del hecho
%% catalogo/2 para agrupar los datos de un libro.
%% ---------------------------------------------------------------------

% catalogo(Codigo, libro(Titulo, Autor, Categoria, Anio))
catalogo(l01, libro('Redes de Computadoras', 'Tanenbaum', redes,       2012)).
catalogo(l02, libro('Fundamentos de Redes',  'Forouzan',  redes,       2013)).
catalogo(l03, libro('Lenguaje Ensamblador',  'Irvine',    programacion,2014)).
catalogo(l04, libro('Aprende Prolog',        'Bratko',    programacion,2011)).
catalogo(l05, libro('Calculo Diferencial',   'Stewart',   matematicas, 2010)).
catalogo(l06, libro('Algebra Lineal',        'Grossman',  matematicas, 2015)).
catalogo(l07, libro('Sistemas Operativos',   'Silberschatz', sistemas, 2018)).

% disponible(Codigo): el libro esta en la biblioteca (no prestado).
disponible(l01).
disponible(l03).
disponible(l04).
disponible(l06).
disponible(l07).

% prestado(Codigo, Alumno, DiasTranscurridos): libro que ya salio.
prestado(l02, ana,  10).    % Ana lo tiene hace 10 dias (3 de retraso)
prestado(l05, luis,  4).    % Luis lo tiene hace 4 dias (a tiempo)

% alumno(Nombre, Carrera)
alumno(ana,   sistemas).
alumno(luis,  sistemas).
alumno(maria, industrial).
alumno(pedro, industrial).

% prestamos_activos(Alumno, Cantidad): cuantos libros tiene cada alumno.
prestamos_activos(ana,   1).
prestamos_activos(luis,  2).
prestamos_activos(maria, 0).
prestamos_activos(pedro, 0).

%% ---------------------------------------------------------------------
%% 3. REGLAS (con VARIABLES)
%% Las variables empiezan con mayuscula (Codigo, Titulo, Autor...).
%% El operador :- se lee "si". La coma "," es el operador logico AND.
%% ---------------------------------------------------------------------

% titulo_de(Codigo, Titulo): PATRON DE ESTRUCTURA.
% Se "desarma" la estructura libro(...) y se ignoran con _ los campos
% que no importan.
titulo_de(Codigo, Titulo) :-
    catalogo(Codigo, libro(Titulo, _, _, _)).

% libro_de_categoria(Categoria, Titulo): libros de una categoria.
libro_de_categoria(Categoria, Titulo) :-
    catalogo(_, libro(Titulo, _, Categoria, _)).

% AND: el libro debe ser de la categoria Y estar disponible.
libro_disponible_categoria(Categoria, Titulo) :-
    catalogo(Codigo, libro(Titulo, _, Categoria, _)),   % condicion 1
    disponible(Codigo).                                  % AND condicion 2

%% ---------------------------------------------------------------------
%% 4. OPERADOR OR (;) Y COMBINACION CON AND
%% En Prolog el OR se escribe con ";" (o con varias reglas del mismo
%% nombre).
%%
%% ORDEN DE EVALUACION: Prolog evalua de izquierda a derecha y de arriba
%% hacia abajo. La coma (AND) liga mas fuerte que el punto y coma (OR),
%% por eso usamos parentesis para agrupar el OR dentro de una cadena
%% de ANDs.
%%
%% Significa: (redes O programacion) Y disponible Y anterior a Anio
%% ---------------------------------------------------------------------
libro_ing_disponible_antes(Anio, Titulo) :-
    catalogo(Codigo, libro(Titulo, _, Cat, A)),     % 1ro: busca un libro
    ( Cat = redes ; Cat = programacion ),           % 2do: OR agrupado
    disponible(Codigo),                             % 3ro: AND disponible
    A < Anio.                                       % 4to: AND anio

%% ---------------------------------------------------------------------
%% 5. REGLAS CON CALCULOS Y CONSTANTES
%% ---------------------------------------------------------------------

% multa(Alumno, Libro, Monto): calcula la multa si hay retraso.
multa(Alumno, Codigo, Monto) :-
    prestado(Codigo, Alumno, Dias),
    dias_prestamo(Limite),
    Dias > Limite,                       % solo si se paso del plazo
    multa_por_dia(Tarifa),
    Monto is (Dias - Limite) * Tarifa.   % "is" realiza la operacion

% puede_pedir(Alumno, Codigo): combina varias condiciones con AND y
% una negacion.
% Puede pedir un libro si:
%   el alumno existe Y el libro esta disponible Y
%   no ha llegado al limite Y no tiene multas pendientes
puede_pedir(Alumno, Codigo) :-
    alumno(Alumno, _),
    disponible(Codigo),
    prestamos_activos(Alumno, N),
    limite_libros(Max),
    N < Max,
    \+ multa(Alumno, _, _).      % \+ significa NO (negacion por falla)

%% ---------------------------------------------------------------------
%% 6. MULTIPLES SOLUCIONES Y BACKTRACKING (RETROCESO)
%% Cuando una consulta tiene varias respuestas, Prolog las encuentra
%% al "retroceder". Con ";" en la consola pedimos la siguiente.
%% Para recorrer TODAS automaticamente usamos fail (forzar retroceso).
%% ---------------------------------------------------------------------

% listar_categoria(Cat): imprime todos los libros de una categoria.
% 'fail' obliga a Prolog a retroceder y buscar otro libro; cuando ya
% no hay mas, la segunda clausula termina con exito.
listar_categoria(Cat) :-
    libro_de_categoria(Cat, Titulo),
    format('  - ~w~n', [Titulo]),
    fail.                                  % fuerza el backtracking
listar_categoria(_).                       % al agotar soluciones, termina

% listar_disponibles: imprime libros disponibles con su autor.
listar_disponibles :-
    catalogo(Codigo, libro(Titulo, Autor, _, _)),
    disponible(Codigo),
    format('  [~w] ~w (~w)~n', [Codigo, Titulo, Autor]),
    fail.
listar_disponibles.

% mostrar_lista(Lista): imprime una lista (recolectada con findall).
% findall repite el backtracking y junta TODAS las soluciones en una lista.
mostrar_lista([]) :-
    write('  (ninguno)'), nl.
mostrar_lista(Lista) :-
    Lista \== [],
    forall(member(Titulo, Lista), format('  - ~w~n', [Titulo])).

%% ---------------------------------------------------------------------
%% 7. ENTRADA Y SALIDA (I/O)
%% write/format -> salida;  leer_texto -> entrada (una linea completa).
%% Todo lo que el usuario escribe se repite en la respuesta, para que
%% la salida sea coherente con la entrada.
%% ---------------------------------------------------------------------

% leer_texto(Atomo): lee una linea, quita espacios y la pasa a minusculas.
% Asi "Maria", "maria " y "MARIA" son el mismo nombre (no hace falta
% escribir punto al final).
leer_texto(Atomo) :-
    read_line_to_string(user_input, Linea),
    (   Linea == end_of_file                % si ya no hay mas entrada
    ->  Atomo = '0'
    ;   string_lower(Linea, Minusculas),
        normalize_space(string(Limpia), Minusculas),
        atom_string(Atomo, Limpia)
    ).

% iniciar: menu principal del programa.
iniciar :-
    nl, write('=== BIBLIOTECA ESCOLAR ==='), nl,
    write('1. Ver libros por categoria y disponibilidad'), nl,
    write('2. Ver todos los libros disponibles'), nl,
    write('3. Consultar si un alumno puede pedir un libro'), nl,
    write('4. Consultar multa de un alumno'), nl,
    write('5. Libros de redes o programacion disponibles antes de un anio'), nl,
    write('0. Salir'), nl,
    write('Elige una opcion: '),
    leer_texto(Texto),
    (   atom_number(Texto, Numero) -> Opcion = Numero ; Opcion = Texto ),
    ejecutar(Opcion).

% ejecutar(Opcion): una clausula por opcion. Prolog las prueba en orden
% (OR implicito) hasta que una coincide con la opcion leida.
ejecutar(1) :-
    write('Categoria (redes/programacion/matematicas/sistemas): '),
    leer_texto(Cat),
    format('Libros de la categoria "~w":~n', [Cat]),
    (   libro_de_categoria(Cat, _)
    ->  listar_categoria(Cat)
    ;   write('  (no hay libros en esa categoria)'), nl
    ),
    format('Disponibles ahora en "~w":~n', [Cat]),
    findall(T, libro_disponible_categoria(Cat, T), Lista),
    mostrar_lista(Lista),
    iniciar.
ejecutar(2) :-
    write('Libros disponibles:'), nl,
    listar_disponibles,
    iniciar.
ejecutar(3) :-
    write('Nombre del alumno: '), leer_texto(Alumno),
    write('Codigo del libro (ej. l01): '), leer_texto(Codigo),
    verificar_prestamo(Alumno, Codigo),
    iniciar.
ejecutar(4) :-
    write('Nombre del alumno: '), leer_texto(Alumno),
    verificar_multa(Alumno),
    iniciar.
ejecutar(5) :-
    write('Anio limite (ej. 2014): '), leer_texto(Texto),
    (   atom_number(Texto, Anio)
    ->  format('Libros de redes o programacion disponibles antes de ~w:~n', [Anio]),
        findall(T, libro_ing_disponible_antes(Anio, T), Lista),
        mostrar_lista(Lista)
    ;   format('"~w" no es un anio valido.~n', [Texto])
    ),
    iniciar.
ejecutar(0) :-
    write('Hasta luego.'), nl.
ejecutar(Otra) :-                       % cualquier otra opcion
    Otra \== 0,
    format('Opcion "~w" no valida.~n', [Otra]),
    iniciar.

% verificar_prestamo: cadena de if-then-else (->  ;). Cada mensaje repite
% el nombre y el codigo que el usuario escribio.
verificar_prestamo(Alumno, Codigo) :-
    (   \+ alumno(Alumno, _)
    ->  format('El alumno "~w" no esta registrado en la biblioteca.~n', [Alumno])
    ;   \+ catalogo(Codigo, _)
    ->  format('El codigo "~w" no existe en el catalogo.~n', [Codigo])
    ;   titulo_de(Codigo, T),
        (   puede_pedir(Alumno, Codigo)
        ->  format('~w SI puede pedir "~w" (~w).~n', [Alumno, T, Codigo])
        ;   format('~w NO puede pedir "~w" (~w): ', [Alumno, T, Codigo]),
            motivo_rechazo(Alumno, Codigo)
        )
    ).

% motivo_rechazo: explica cual condicion de puede_pedir fallo.
motivo_rechazo(Alumno, Codigo) :-
    (   \+ disponible(Codigo)
    ->  write('el libro ya esta prestado.'), nl
    ;   multa(Alumno, _, Monto)
    ->  format('tiene una multa pendiente de $~w.~n', [Monto])
    ;   limite_libros(Max)
    ->  format('ya tiene el maximo de ~w libros.~n', [Max])
    ).

% verificar_multa: muestra la multa si existe.
verificar_multa(Alumno) :-
    (   \+ alumno(Alumno, _)
    ->  format('El alumno "~w" no esta registrado en la biblioteca.~n', [Alumno])
    ;   multa(Alumno, Codigo, Monto)
    ->  titulo_de(Codigo, T),
        format('~w debe $~w por "~w".~n', [Alumno, Monto, T])
    ;   format('~w no tiene multas.~n', [Alumno])
    ).