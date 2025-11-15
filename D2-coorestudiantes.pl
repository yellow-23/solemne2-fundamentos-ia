% -------- Hechos de ejemplo --------
estudiante(ana).
estudiante(benja).
estudiante(carla).

proyecto(p1, ia, 2).      % proyecto(Id, Area, CapacidadEstudiantes).
proyecto(p2, robotica, 1).

tutor(t1, ia).
tutor(t2, robotica).

% -------- Asignación --------
% asignacion(Estudiante, Proyecto, Tutor).

compatible(Proyecto, Tutor) :-
    proyecto(Proyecto, Area, _),
    tutor(Tutor, Area).

% Regla: construir una lista de asignaciones para todos los estudiantes
asignar_todos(Asignaciones) :-
    findall(E, estudiante(E), Estudiantes),
    asignar_estudiantes(Estudiantes, [], Asignaciones).

asignar_estudiantes([], Asig, Asig).
asignar_estudiantes([E|Resto], Parcial, AsigFinal) :-
    asignar_un_estudiante(E, Parcial, Parcial2),
    asignar_estudiantes(Resto, Parcial2, AsigFinal).

asignar_un_estudiante(E, Parcial, [(E, P, T)|Parcial]) :-
    proyecto(P, _, Cap),
    compatible(P, T),
    not(member((E, _, _), Parcial)),
    cupo_disponible(P, Parcial, Cap).

cupo_disponible(P, Asig, Cap) :-
    findall(E, member((E, P, _), Asig), Lista),
    length(Lista, N),
    N < Cap.
