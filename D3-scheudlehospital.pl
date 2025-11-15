% Desafío 3: Schedule óptimo del Hospital Barros Jarpa
% Archivo: D3-scheudlehospital.pl

:- use_module(library(lists)).

% ---------------- Pacientes ----------------
% paciente(IdPaciente, Condicion, Gravedad, TipoAtencion).
% Gravedad: critica, urgente, rutina
% TipoAtencion: cirugia, uci, consulta

paciente(p1, apendicitis_aguda,      critica,  cirugia).
paciente(p2, neumonia_severa,        urgente,  uci).
paciente(p3, control_diabetes,       rutina,   consulta).
paciente(p4, dolor_cronico_espalda,  rutina,   consulta).
paciente(p5, infarto_agudo_miocardio, critica, uci).

% ---------------- Personal médico ----------------
% personal(IdMedico, Especialidad, TipoAtencionQuePuedeAtender).

personal(m1, cirujano_general,  cirugia).
personal(m2, intensivista,      uci).
personal(m3, medico_general,    consulta).
personal(m4, medico_general,    consulta).

% ---------------- Recursos físicos ----------------
% recurso(IdRecurso, TipoRecurso, TipoAtencion).

recurso(r1, pabellon_quirurgico, cirugia).
recurso(r2, cama_uci,           uci).
recurso(r3, cama_uci,           uci).
recurso(r4, box_consulta,       consulta).
recurso(r5, box_consulta,       consulta).

% ---------------- Turnos disponibles ----------------
% turno(IdTurno, Dia, Franja).

turno(t1, lunes, manana).
turno(t2, lunes, tarde).

% ---------------- Priorización de pacientes ----------------
% Se prioriza: critica > urgente > rutina

pacientes_ordenados(ListaOrdenada) :-
    findall(P, paciente(P, _, critica, _), Criticos),
    findall(P, paciente(P, _, urgente, _), Urgentes),
    findall(P, paciente(P, _, rutina, _),  Rutinas),
    append([Criticos, Urgentes, Rutinas], ListaOrdenada).

% ---------------- Compatibilidad ----------------

compatible_personal(TipoAtencion, Medico) :-
    personal(Medico, _, TipoAtencion).

compatible_recurso(TipoAtencion, Recurso) :-
    recurso(Recurso, _, TipoAtencion).

% ---------------- Restricciones de asignación ----------------
% AtendActual = lista de asignacion(Paciente, Medico, Recurso, Turno)

puede_atender(Paciente, AtendActual, asignacion(Paciente, Medico, Recurso, Turno)) :-
    paciente(Paciente, _, _, TipoAtencion),
    compatible_personal(TipoAtencion, Medico),
    compatible_recurso(TipoAtencion, Recurso),
    turno(Turno, _, _),
    % Médico no ocupado en ese turno
    \+ member(asignacion(_, Medico, _, Turno), AtendActual),
    % Recurso no ocupado en ese turno
    \+ member(asignacion(_, _, Recurso, Turno), AtendActual).

% ---------------- Asignación de pacientes ----------------
% Asignados = lista de asignacion/4
% Reprogramados = lista de pacientes de rutina que no se pudieron atender

asignar_pacientes([], Atend, Atend, Reprog, Reprog).

asignar_pacientes([P|Resto], AtendActual, AtendFinal,
                  ReprogActual, ReprogFinal) :-
    paciente(P, _, Gravedad, _),
    (   % Intentar asignar
        puede_atender(P, AtendActual, Asig)
    ->  % Se asigna el paciente
        asignar_pacientes(Resto,
                          [Asig|AtendActual], AtendFinal,
                          ReprogActual, ReprogFinal)
    ;   % No se pudo asignar
        (   Gravedad = rutina
        ->  % Consultas rutinarias se pueden reprogramar
            asignar_pacientes(Resto,
                              AtendActual, AtendFinal,
                              [P|ReprogActual], ReprogFinal)
        ;   % Si es critica/urgente y no hay recursos, el plan falla
            fail
        )
    ).

% ---------------- Predicado principal ----------------
% asignacion_optima(-Atendidos, -Reprogramados).

asignacion_optima(AtendidosOrdenados, Reprogramados) :-
    pacientes_ordenados(Pacientes),
    asignar_pacientes(Pacientes, [], Atendidos, [], Reprogramados),
    reverse(Atendidos, AtendidosOrdenados).

/*
Ejemplo de uso en SWISH:

?- asignacion_optima(Atendidos, Reprogramados).

Interpretación:
- "Atendidos" contiene las asignaciones Paciente–Médico–Recurso–Turno.
- "Reprogramados" contiene pacientes de rutina que se posponen en caso de falta de recursos,
  cumpliendo la idea de reprogramar consultas rutinarias frente a emergencias.
*/
