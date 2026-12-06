leer_numero(Mensaje, Numero) :-
    write(Mensaje),
    flush_output,
    read_line_to_string(user_input, Texto),
    (   catch(number_string(Numero, Texto), _, fail)
    ->  true
    ;   write('Entrada invalida, escribe un numero.'), nl,
        leer_numero(Mensaje, Numero)
    ).

calculadora :-
    leer_numero('Ingresa el primer numero: ', A),
    leer_numero('Ingresa el segundo numero: ', B),
    operaciones(A, B).

operaciones(A, B) :-
    Suma is A + B,
    Resta is A - B,
    Multiplicacion is A * B,
    format('Suma: ~w + ~w = ~w~n', [A, B, Suma]),
    format('Resta: ~w - ~w = ~w~n', [A, B, Resta]),
    format('Multiplicacion: ~w * ~w = ~w~n', [A, B, Multiplicacion]),
    division(A, B).

division(_, B) :-
    B =:= 0,
    write('Division: no se puede dividir entre cero.'), nl.
division(A, B) :-
    B =\= 0,
    Division is A / B,
    format('Division: ~w / ~w = ~w~n', [A, B, Division]).