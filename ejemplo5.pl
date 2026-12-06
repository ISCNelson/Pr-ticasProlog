padre(juan, pedro).
padre(juan, ana).
padre(juan, luis).

madre(maria, pedro).
madre(maria, ana).
madre(maria, luis).

hermano(X, Y) :- padre(Z, X), padre(Z, Y), X \= Y.

hijo(X, Y) :- padre(Y, X) ; madre(Y, X).

% Consultas:
% 1. ¿Quién es el hermano de pedro?
% ?- hermano(X, pedro).

% 2. ¿Quién es el hermano de ana?S
% ?- hermano(X, ana).

% 3. ¿Quién es el hermano de luis?
% ?- hermano(X, luis).

% 4. ¿Quién es hijo de juan y maria?
% ?- padre(juan, X), madre(maria, X).

% 5. ¿Es pedro hijo de maria?
% ?- madre(maria, pedro).

% 6. ¿Es luis hijo de juan y no de maria?
% ?- padre(juan, luis), \+ madre(maria, luis).