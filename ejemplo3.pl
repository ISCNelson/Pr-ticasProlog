% Hechos
padre(juan, pedro).
madre(ana, pedro).

% Regla: Hijo
hijo(Hijo, Progenitor) :- padre(Progenitor, Hijo) ; madre(Progenitor, Hijo).
