saludo('Hola, mundo desde Prolog!').

iniciar :-
    saludo(Mensaje),
    write(Mensaje),
    nl.