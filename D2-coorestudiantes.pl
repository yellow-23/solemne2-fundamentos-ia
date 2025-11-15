% Desafío 2: Rompecabezas del Proyecto Universitario
% Archivo: D2-coorestudiantes.pl

:- use_module(library(lists)).

% ----- Entidades (opcional, descriptivo) -----
estudiante(ana).
estudiante(bruno).
estudiante(clara).
estudiante(david).

proyecto(ia).
proyecto(blockchain).
proyecto(ciberseguridad).
proyecto(robotica).

tutor(lira).
tutor(mesa).
tutor(soto).
tutor(vega).

/*
Estructura de la solución:
Sol = [sol(Estudiante, Proyecto, Tutor), ...]
*/

resolver(Solucion) :-
    % Estructura base: 4 estudiantes
    Solucion = [
        sol(ana,   PA, TA),
        sol(bruno, PB, TB),
        sol(clara, PC, TC),
        sol(david, PD, TD)
    ],

    % Cada proyecto aparece una sola vez
    permutation([ia, blockchain, ciberseguridad, robotica],
                [PA, PB, PC, PD]),

    % Cada tutor aparece una sola vez
    permutation([lira, mesa, soto, vega],
                [TA, TB, TC, TD]),

    % Pista 1 (directa): Clara está en Ciberseguridad
    PC = ciberseguridad,

    % Pista 2 (relacional): Robótica es tutorado por Soto
    member(sol(_, robotica, soto), Solucion),

    % Pista 3 (disyuntiva): Ana en IA o Blockchain
    ( PA = ia ; PA = blockchain ),

    % Pista 4 (directa): Mesa tutorando a Bruno
    TB = mesa,

    % Pista 5 (negación): Lira NO tutorando el proyecto de IA
    \+ member(sol(_, ia, lira), Solucion).

/*
Ejemplo de uso en SWISH:

?- resolver(Sol).
*/
