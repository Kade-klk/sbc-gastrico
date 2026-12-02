% ==============================================================================
% DIMENSIÓN CONDUCTUAL
% Formato: regla_factor(IdRegla, Dimension, Factor, Trazabilidad, Riesgo)
% ==============================================================================

:- multifile carga_kb:regla_factor/5.
:- discontiguous carga_kb:regla_factor/5.

% R20: Consumo elevado de sal y alimentos salados/curados
carga_kb:regla_factor('R20', conductual, dieta_alta_en_sal, 'R20:P?', alto) :-
    carga_kb:hecho(consumo_sal, alto).

% R21: Consumo frecuente de alimentos ahumados o procesados con nitritos
carga_kb:regla_factor('R21', conductual, consumo_ahumados_nitritos, 'R21:P?', moderado) :-
    carga_kb:hecho(frecuencia_ahumados_semana, Dias),
    % PROVISIONAL: Validar frecuencia semanal con el experto (ej. >= 3 días/semana)
    Dias >= 3.

% R22: Bajo consumo de frutas y vegetales frescos (déficit de antioxidantes)
carga_kb:regla_factor('R22', conductual, bajo_consumo_antioxidantes, 'R22:P?', moderado) :-
    carga_kb:hecho(porciones_frutas_verduras_dia, Porciones),
    % PROVISIONAL: Confirmar umbral mínimo recomendado (< 2 porciones/día)
    Porciones < 2.

% R23: Tabaquismo activo o índice tabáquico elevado
carga_kb:regla_factor('R23', conductual, tabaquismo_significativo, 'R23:P?', alto) :-
    carga_kb:hecho(estado_tabaquismo, fumador_activo),
    carga_kb:hecho(paquetes_anio, PA),
    % PROVISIONAL: Validar umbral de paquetes-año con el especialista
    PA >= 10.

% R24: Consumo crónico y elevado de alcohol
carga_kb:regla_factor('R24', conductual, consumo_alcohol_riesgo, 'R24:P?', moderado) :-
    carga_kb:hecho(consumo_alcohol, elevado).

% R25: Factor protector por consumo alto de frutas y verduras (PROVISIONAL: validar con experto)
carga_kb:regla_factor('R25', conductual, frutas_verduras_protector, 'R25:P?', protector) :-
    carga_kb:hecho(frutas_verduras, alto).