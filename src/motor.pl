:- module(motor, [
    evaluar_paciente/1,
    factores_activos/1,
    resumen_dimensiones/1
]).

:- use_module('../kb/carga_kb').

% Obtiene la lista de factores activos sin duplicados:
% factor(Id, Dimension, Factor, Trazabilidad, Riesgo)
factores_activos(FactoresUnicos) :-
    findall(
        factor(Id, Dim, Factor, Traza, Riesgo),
        (   carga_kb:regla_factor(Id, Dim, Factor, Traza, Riesgo)
        ;   carga_kb:regla_compuesta(Id, Dim, Factor, Traza, Riesgo)
        ),
        Lista
    ),
    sort(Lista, FactoresUnicos).
% Calcula puntaje numérico provisional por nivel de riesgo
peso_riesgo(bajo, 1).
peso_riesgo(moderado, 2).
peso_riesgo(alto, 3).

% Clasifica el puntaje total en un nivel global (PROVISIONAL: validar con experto)
nivel_global(Puntaje, bajo) :-
    Puntaje < 3.
nivel_global(Puntaje, moderado) :-
    Puntaje >= 3,
    Puntaje < 6.
nivel_global(Puntaje, alto) :-
    Puntaje >= 6.

% Cuenta cuántos factores activos hay por cada dimensión
resumen_dimensiones(Resumen) :-
    factores_activos(Factores),
    findall(Dim-Cantidad, (
        member(D, [ambiental, biologico, conductual, simbiotico]),
        findall(1, member(factor(_, D, _, _, _), Factores), Coincidencias),
        length(Coincidencias, Cantidad),
        Dim = D
    ), Resumen).

% Evaluación completa del paciente actual
evaluar_paciente(resultado(NivelGlobal, PuntajeTotal, ResumenDims, Factores)) :-
    factores_activos(Factores),
    findall(Peso, (
        member(factor(_, _, _, _, Riesgo), Factores),
        peso_riesgo(Riesgo, Peso)
    ), Pesos),
    sum_list(Pesos, PuntajeTotal),
    nivel_global(PuntajeTotal, NivelGlobal),
    resumen_dimensiones(ResumenDims).