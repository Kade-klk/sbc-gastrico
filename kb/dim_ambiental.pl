% ==============================================================================
% DIMENSIÓN AMBIENTAL
% Formato: regla_factor(IdRegla, Dimension, Factor, Trazabilidad, Riesgo)
% ==============================================================================

:- multifile carga_kb:regla_factor/5.
:- discontiguous carga_kb:regla_factor/5.

% R1: Consumo de agua no potable / sin tratamiento adecuado
carga_kb:regla_factor('R1', ambiental, agua_no_potable, 'R1:P1', alto) :-
    carga_kb:hecho(fuente_agua, Fuente),
    member(Fuente, [pozo_sin_tratar, rio_quebrada, cisterna_sin_cloro]).

% R2: Falta de refrigeración doméstica (conservación tradicional con sal/ahumado)
carga_kb:regla_factor('R2', ambiental, sin_refrigeracion_historica, 'R2:P2', moderado) :-
    carga_kb:hecho(refrigeracion_hogar, no).

% R3: Exposición ocupacional a polvos minerales, nitrosaminas o pesticidas
carga_kb:regla_factor('R3', ambiental, exposicion_ocupacional_quimica, 'R3:P3', moderado) :-
    carga_kb:hecho(exposicion_ocupacional, Tipo),
    member(Tipo, [pesticidas, polvo_carbon_metal, industria_caucho]),
    carga_kb:hecho(anios_exposicion, Anios),
    % PROVISIONAL: Confirmar con el experto el umbral mínimo de años de exposición
    Anios >= 5.

% R4: Residencia en zona de alta incidencia endémica
carga_kb:regla_factor('R4', ambiental, zona_alta_incidencia, 'R4:P4', moderado) :-
    carga_kb:hecho(zona_residencia, alta_incidencia).