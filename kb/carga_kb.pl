:- module(carga_kb, [
    limpiar_hechos/0,
    registrar_hecho/2,
    hecho/2,
    deducido/3,
    limpiar_deducciones/0,
    registrar_deduccion/3,
    regla_factor/5,
    regla_compuesta/5
]).

:- thread_local  hecho/2.
:- thread_local  deducido/3.
:- multifile regla_factor/5.
:- discontiguous regla_factor/5.
:- multifile regla_compuesta/5.
:- discontiguous regla_compuesta/5.

% Carga de las 4 dimensiones de conocimiento
:- ensure_loaded('dim_ambiental').
:- ensure_loaded('dim_biologico').
:- ensure_loaded('dim_conductual').
:- ensure_loaded('dim_simbiotico').

% Predicados auxiliares para gestionar el estado de cada evaluación
limpiar_hechos :-
    retractall(hecho(_, _)),
    limpiar_deducciones.

registrar_hecho(Atributo, Valor) :-
    retractall(hecho(Atributo, _)),
    assertz(hecho(Atributo, Valor)).

limpiar_deducciones :-
    retractall(deducido(_, _, _)).

registrar_deduccion(Id, Hecho, Trazabilidad) :-
    assertz(deducido(Id, Hecho, Trazabilidad)).