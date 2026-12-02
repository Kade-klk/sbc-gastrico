% ==============================================================================
% DIMENSIÓN SIMBIÓTICA (Microbiota, patógenos y sinergias entre dimensiones)
% ==============================================================================

:- multifile carga_kb:regla_factor/5.
:- discontiguous carga_kb:regla_factor/5.
:- multifile carga_kb:regla_compuesta/5.
:- discontiguous carga_kb:regla_compuesta/5.

% R30: Infección activa por Helicobacter pylori sin erradicación
carga_kb:regla_factor('R30', simbiotico, h_pylori_activo, 'R30:P?', alto) :-
    carga_kb:hecho(h_pylori, positivo),
    carga_kb:hecho(tratamiento_erradicacion, no).

% R31: Cepa virulenta CagA+ de Helicobacter pylori
carga_kb:regla_factor('R31', simbiotico, h_pylori_caga_positivo, 'R31:P?', alto) :-
    carga_kb:hecho(h_pylori, positivo),
    carga_kb:hecho(cepa_caga, positivo).

% R32: Coinfección o antecedente de Virus de Epstein-Barr (VEB) gástrico
carga_kb:regla_factor('R32', simbiotico, veb_positivo, 'R32:P?', moderado) :-
    carga_kb:hecho(veb_gastrico, positivo).

% R40 (Sinergia informativa): H. pylori activo + dieta alta en sal
carga_kb:regla_compuesta('R40', simbiotico, sinergia_hpylori_sal, 'R40:P?', alto) :-
    carga_kb:regla_factor('R30', simbiotico, h_pylori_activo, _, _),
    carga_kb:regla_factor('R20', conductual, dieta_alta_en_sal, _, _).

% R41 (Sinergia informativa): H. pylori activo + tabaquismo significativo
carga_kb:regla_compuesta('R41', simbiotico, sinergia_hpylori_tabaco, 'R41:P?', alto) :-
    carga_kb:regla_factor('R30', simbiotico, h_pylori_activo, _, _),
    carga_kb:regla_factor('R23', conductual, tabaquismo_significativo, _, _).