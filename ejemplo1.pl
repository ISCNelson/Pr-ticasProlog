% ejemplo1.pl
% Base de conocimientos simple

% Hechos:
padre(juan, miguel).
padre(miguel, pedro).
madre(ana, pedro).

% Regla:
abuelo(X, Z) :- padre(X, Y), padre(Y, Z).
