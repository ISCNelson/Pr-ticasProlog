:- dynamic persona/2.

leer_texto(Mensaje, Texto) :-
    write(Mensaje),
    flush_output,
    read_line_to_string(user_input, Entrada),
    normalize_space(string(Limpio), Entrada),
    (   Limpio \== ""
    ->  Texto = Limpio
    ;   write('El texto no puede estar vacio.'), nl,
        leer_texto(Mensaje, Texto)
    ).

leer_entero(Mensaje, Min, Max, Numero) :-
    write(Mensaje),
    flush_output,
    read_line_to_string(user_input, Texto),
    (   catch(number_string(N, Texto), _, fail),
        integer(N), N >= Min, N =< Max
    ->  Numero = N
    ;   format('Entrada invalida, escribe un numero entero entre ~w y ~w.~n', [Min, Max]),
        leer_entero(Mensaje, Min, Max, Numero)
    ).

registrar_personas :-
    retractall(persona(_, _)),
    registrar(1, 5).

registrar(N, Total) :-
    N > Total, !,
    nl,
    write('Registro completado.'), nl.
registrar(N, Total) :-
    format('~nPersona ~w de ~w~n', [N, Total]),
    leer_texto('Nombre: ', Nombre),
    leer_entero('Dia de nacimiento (1-31): ', 1, 31, Dia),
    leer_entero('Mes de nacimiento (1-12): ', 1, 12, Mes),
    leer_entero('Anio de nacimiento (1900-2100): ', 1900, 2100, Anio),
    assertz(persona(Nombre, fecha(Dia, Mes, Anio))),
    N1 is N + 1,
    registrar(N1, Total).

listar_personas :-
    (   persona(_, _)
    ->  forall(persona(Nombre, fecha(D, M, A)),
               format('~w - ~w/~w/~w~n', [Nombre, D, M, A]))
    ;   write('No hay personas registradas.'), nl
    ).

nacidos_en_mes :-
    leer_entero('Ingresa el numero del mes (1-12): ', 1, 12, Mes),
    (   persona(_, fecha(_, Mes, _))
    ->  format('~nPersonas nacidas en el mes ~w:~n', [Mes]),
        forall(persona(Nombre, fecha(D, Mes, A)),
               format('~w - ~w/~w/~w~n', [Nombre, D, Mes, A]))
    ;   format('No hay personas nacidas en el mes ~w.~n', [Mes])
    ).

iniciar :-
    registrar_personas,
    nacidos_en_mes.