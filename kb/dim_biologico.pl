% ==============================================================================
% DIMENSIÓN BIOLÓGICA
% Formato: regla_factor(IdRegla, Dimension, Factor, Trazabilidad, Riesgo)
% ==============================================================================

:- multifile carga_kb:regla_factor/5.
:- discontiguous carga_kb:regla_factor/5.

% R10: Grupo etario de mayor riesgo
carga_kb:regla_factor('R10', biologico, edad_riesgo, 'R10:P1', moderado) :-
    carga_kb:hecho(edad, Edad),
    % PROVISIONAL: Verificar si el punto de corte del protocolo es >= 50 o >= 55 años
    Edad >= 50.

% R11: Antecedente familiar de primer grado con cáncer gástrico
carga_kb:regla_factor('R11', biologico, antecedente_familiar_primer_grado, 'R11:P2', alto) :-
    carga_kb:hecho(antecedente_familiar_cg, primer_grado).

% R12: Antecedente familiar de segundo grado con cáncer gástrico
carga_kb:regla_factor('R12', biologico, antecedente_familiar_segundo_grado, 'R12:P2', moderado) :-
    carga_kb:hecho(antecedente_familiar_cg, segundo_grado).

% R13: Presencia de lesión premaligna confirmada (Cascada de Correa)
carga_kb:regla_factor('R13', biologico, lesion_premaligna_gastrica, 'R13:P3', alto) :-
    carga_kb:hecho(histologia_gastrica, Lesion),
    member(Lesion, [gastritis_atrofica_severa, metaplasia_intestinal, displasia]).

% R14: Anemia perniciosa o cirugía gástrica previa (>10-15 años)
carga_kb:regla_factor('R14', biologico, condicion_gastrica_previa, 'R14:P4', moderado) :-
    carga_kb:hecho(antecedente_gastrico, Condicion),
    member(Condicion, [anemia_perniciosa, gastrectomia_parcial]).