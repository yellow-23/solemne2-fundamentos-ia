% ----- Hechos de ejemplo -----
medico(m1, urgencia).
medico(m2, urgencia).
medico(m3, pediatria).

turno(t1, lunes, manana, urgencia).
turno(t2, lunes, tarde, urgencia).
turno(t3, lunes, noche, pediatria).

% Asignación: asignacion(Turno, Medico)

asignar_hospital(Asignaciones) :-
    findall(T, turno(T, _, _, _), Turnos),
    asignar_turnos(Turnos, [], Asignaciones).

asignar_turnos([], Asig, Asig).
asignar_turnos([T|Resto], Parcial, AsigFinal) :-
    asignar_un_turno(T, Parcial, Parcial2),
    asignar_turnos(Resto, Parcial2, AsigFinal).

asignar_un_turno(T, Parcial, [(T, M)|Parcial]) :-
    turno(T, Dia, Franja, Esp),
    medico(M, Esp),
    no_conflicto(M, Dia, Franja, Parcial).

no_conflicto(M, Dia, Franja, Asig) :-
    \+ ( member((T2, M), Asig),
         turno(T2, Dia, Franja, _) ).  % mismo día y franja => conflicto
