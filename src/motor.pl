:- module(motor, [
    evaluar_paciente/1,
    factores_activos/1,
    resumen_dimensiones/1,
    etapa_actual/1,
    es_protector/1,
    es_riesgo/1,
    protectores_efectivos/3
]).

:- use_module('../kb/carga_kb').

% La etapa histopatológica es DATO confirmado, nunca se deduce
etapa_actual(E) :-
    carga_kb:hecho(etapa_correa, E),
    E \== sin_biopsia,
    !.
etapa_actual(etapa_no_confirmada).

es_protector(factor(_, _, _, _, protector)).
es_riesgo(factor(_, _, _, _, R)) :-
    R \== protector.

% Desde metaplasia intestinal (im) o superior, los protectores no reducen el nivel
protectores_efectivos(Etapa, _Ps, PsEfectivos) :-
    memberchk(Etapa, [im, dys, gc, etapa_no_confirmada]),
    !,
    PsEfectivos = [].
protectores_efectivos(_, Ps, Ps).

% PROVISIONAL: todos los umbrales se calibran con el experto
nivel_global(gc, _, _, remision_oncologia) :- !.            % fuera de alcance
nivel_global(E, _, _, alto) :-
    memberchk(E, [im, dys]), !.                             % umbral de no retorno
nivel_global(magwm, NR, _, alto) :-
    NR >= 3, !.
nivel_global(magwm, _, _, moderado) :- !.
nivel_global(_, NR, NP, Nivel) :-
    Neto is NR - NP,
    (   Neto >= 4 -> Nivel = alto
    ;   Neto >= 2 -> Nivel = moderado
    ;   Nivel = bajo
    ).

factores_activos(Todos) :-
    factores_base(Base),
    factores_compuestos(Comp),
    append(Base, Comp, Todos),
    registrar_deducciones(Todos).

resumen_dimensiones(Resumen) :-
    factores_activos(Factores),
    resumen_de_factores(Factores, Resumen).

resumen_de_factores(Factores, Resumen) :-
    findall(D-C, (
        member(D, [ambiental, biologico, conductual, simbiotico]),
        findall(1, member(factor(_, D, _, _, _), Factores), L),
        length(L, C)
    ), Resumen).

factores_base(Base) :-
    findall(factor(I, D, F, T, R), carga_kb:regla_factor(I, D, F, T, R), L),
    sort(L, Base).

factores_compuestos(Comp) :-
    findall(factor(I, D, F, T, R), carga_kb:regla_compuesta(I, D, F, T, R), L),
    sort(L, Comp).

registrar_deducciones(Factores) :-
    carga_kb:limpiar_deducciones,
    forall(
        member(factor(Id, Dimension, Factor, Traza, Riesgo), Factores),
        carga_kb:registrar_deduccion(
            Id,
            factor(Dimension, Factor, Riesgo),
            Traza
        )
    ).

evaluar_paciente(resultado(informacion_insuficiente, 0, Resumen, [])) :-
    \+ carga_kb:hecho(_, _),
    !,
    registrar_deducciones([]),
    resumen_de_factores([], Resumen).
evaluar_paciente(resultado(remision_oncologia, 0, Resumen, [])) :-
    etapa_actual(gc),
    !,
    registrar_deducciones([]),
    resumen_de_factores([], Resumen).
evaluar_paciente(resultado(Nivel, Neto, Resumen, Todos)) :-
    factores_base(Base),
    factores_compuestos(Comp),
    append(Base, Comp, Todos),
    registrar_deducciones(Todos),
    include(es_riesgo, Base, Rs),
    include(es_protector, Base, Ps),
    etapa_actual(E),
    protectores_efectivos(E, Ps, PsEfectivos),
    length(Rs, NR),
    length(PsEfectivos, NP),
    Neto is NR - NP,
    nivel_global(E, NR, NP, Nivel),
    resumen_de_factores(Todos, Resumen).