% Hechos
hermana(luisa, ana).
madre(ana, pedro).

% Regla
tia(Tia, Sobrino) :- hermana(Tia, Madre), madre(Madre, Sobrino).
