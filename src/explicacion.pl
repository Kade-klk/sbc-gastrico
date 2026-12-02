:- module(explicacion, [
    explicar_factor/2,
    explicar_evaluacion/6
]).

:- use_module('../kb/carga_kb').
:- use_module('motor').

% ------------------------------------------------------------------------------
% Explicación de cada regla/factor activo: explicar_factor(+FactorTerm, -Texto)
% ------------------------------------------------------------------------------
explicar_factor(Factor, Texto) :-
    Factor = factor(Id, Dimension, Nombre, Traza, Riesgo),
    carga_kb:deducido(Id, factor(Dimension, Nombre, Riesgo), Traza),
    once(explicar_factor_deducido(Factor, Texto)).

explicar_factor_deducido(factor('R1', _, _, Traza, _), Texto) :-
    carga_kb:hecho(fuente_agua, Fuente),
    format(string(Texto),
        "Consumo de agua reportado desde fuente no potable (~w) [trazabilidad: ~w].",
        [Fuente, Traza]).

explicar_factor_deducido(factor('R2', _, _, Traza, _), Texto) :-
    carga_kb:hecho(refrigeracion_hogar, no),
    format(string(Texto),
        "Ausencia de refrigeración doméstica reportada (criterio inicial del prototipo) [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R3', _, _, Traza, _), Texto) :-
    carga_kb:hecho(exposicion_ocupacional, Tipo),
    carga_kb:hecho(anios_exposicion, Anios),
    format(string(Texto),
        "Exposición ocupacional a ~w por ~w años (umbral inicial >= 5 años) [trazabilidad: ~w].",
        [Tipo, Anios, Traza]).

explicar_factor_deducido(factor('R4', _, _, Traza, _), Texto) :-
    carga_kb:hecho(zona_residencia, alta_incidencia),
    format(string(Texto),
        "Residencia en zona de alta incidencia endémica [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R10', _, _, Traza, _), Texto) :-
    carga_kb:hecho(edad, Edad),
    format(string(Texto),
        "Edad reportada de ~w años (umbral inicial >= 50 años) [trazabilidad: ~w].",
        [Edad, Traza]).

explicar_factor_deducido(factor('R11', _, _, Traza, _), Texto) :-
    carga_kb:hecho(antecedente_familiar_cg, primer_grado),
    format(string(Texto),
        "Antecedente familiar de primer grado con cáncer gástrico [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R12', _, _, Traza, _), Texto) :-
    carga_kb:hecho(antecedente_familiar_cg, segundo_grado),
    format(string(Texto),
        "Antecedente familiar de segundo grado con cáncer gástrico [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R20', _, _, Traza, _), Texto) :-
    carga_kb:hecho(consumo_sal, alto),
    format(string(Texto),
        "Consumo alto de sal reportado [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R21', _, _, Traza, _), Texto) :-
    carga_kb:hecho(frecuencia_ahumados_semana, Dias),
    format(string(Texto),
        "Consumo de ahumados o nitritos ~w días/semana (umbral inicial >= 3 días/semana) [trazabilidad: ~w].",
        [Dias, Traza]).

explicar_factor_deducido(factor('R22', _, _, Traza, _), Texto) :-
    carga_kb:hecho(porciones_frutas_verduras_dia, Porciones),
    format(string(Texto),
        "Consumo de ~w porciones/día de frutas y verduras (umbral inicial < 2 porciones/día) [trazabilidad: ~w].",
        [Porciones, Traza]).

explicar_factor_deducido(factor('R23', _, _, Traza, _), Texto) :-
    carga_kb:hecho(estado_tabaquismo, fumador_activo),
    carga_kb:hecho(paquetes_anio, PA),
    format(string(Texto),
        "Tabaquismo activo con ~w paquetes-año (umbral inicial >= 10 paquetes-año) [trazabilidad: ~w].",
        [PA, Traza]).

explicar_factor_deducido(factor('R24', _, _, Traza, _), Texto) :-
    carga_kb:hecho(consumo_alcohol, elevado),
    format(string(Texto),
        "Consumo elevado de alcohol reportado [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R25', _, _, Traza, protector), Texto) :-
    carga_kb:hecho(frutas_verduras, alto),
    motor:etapa_actual(Etapa),
    (   memberchk(Etapa, [im, dys, gc]) ->
        format(string(Texto),
            "Consumo alto de frutas/verduras (factor protector) presente, pero sin efecto reductor en la etapa '~w' [trazabilidad: ~w].",
            [Etapa, Traza])
    ;   Etapa == etapa_no_confirmada ->
        format(string(Texto),
            "Consumo alto de frutas/verduras registrado, pero no se aplica como reductor sin una etapa histopatológica confirmada [trazabilidad: ~w].",
            [Traza])
    ;   format(string(Texto),
            "Consumo alto de frutas/verduras registrado como factor protector (criterio inicial del prototipo) [trazabilidad: ~w].",
            [Traza])
    ).

explicar_factor_deducido(factor('R30', _, _, Traza, _), Texto) :-
    carga_kb:hecho(h_pylori, positivo),
    carga_kb:hecho(tratamiento_erradicacion, no),
    format(string(Texto),
        "Infección por H. pylori positiva sin tratamiento de erradicación reportado [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R31', _, _, Traza, _), Texto) :-
    carga_kb:hecho(h_pylori, positivo),
    carga_kb:hecho(cepa_caga, positivo),
    format(string(Texto),
        "Infección por H. pylori con cepa CagA positiva [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R32', _, _, Traza, _), Texto) :-
    carga_kb:hecho(veb_gastrico, positivo),
    format(string(Texto),
        "Positividad para Virus de Epstein-Barr (VEB) gástrico [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R40', _, _, Traza, _), Texto) :-
    format(string(Texto),
        "Interacción informativa entre H. pylori activo (R30) y dieta alta en sal (R20); no suma puntaje adicional [trazabilidad: ~w].",
        [Traza]).

explicar_factor_deducido(factor('R41', _, _, Traza, _), Texto) :-
    format(string(Texto),
        "Interacción informativa entre H. pylori activo (R30) y tabaquismo significativo (R23); no suma puntaje adicional [trazabilidad: ~w].",
        [Traza]).

% Respaldo genérico para cualquier regla adicional
explicar_factor_deducido(factor(Id, Dim, Factor, Traza, Riesgo), Texto) :-
    format(string(Texto),
        "Regla ~w activada para '~w' (dimensión: ~w, categoría: ~w) [trazabilidad: ~w].",
        [Id, Factor, Dim, Riesgo, Traza]).

% ------------------------------------------------------------------------------
% Explicación del nivel global: explicar_evaluacion(+Etapa, +NR, +NP, +Neto, +Nivel, -Texto)
% ------------------------------------------------------------------------------
explicar_evaluacion(_, _, _, _, informacion_insuficiente, Texto) :-
    !,
    Texto = "No se ingresaron datos para esta evaluación; no es posible asignar un nivel de riesgo.".

explicar_evaluacion(gc, _, _, _, remision_oncologia, Texto) :-
    !,
    Texto = "Etapa histopatológica 'gc' (cáncer gástrico confirmado): se orienta a remisión oncológica fuera del tamizaje preventivo.".

explicar_evaluacion(etapa_no_confirmada, NR, NP, Neto, Nivel, Texto) :-
    !,
    format(string(Texto),
        "No hay una etapa histopatológica confirmada. El nivel '~w' se calcula con ~w factores de riesgo y ~w protectores efectivos (neto: ~w); revise los datos faltantes antes de interpretarlo.",
        [Nivel, NR, NP, Neto]).

explicar_evaluacion(Etapa, _, _, _, alto, Texto) :-
    memberchk(Etapa, [im, dys]),
    !,
    format(string(Texto),
        "Nivel global 'alto': la etapa de Correa '~w' opera como umbral avanzado/de no retorno en el modelo y los factores protectores no reducen el nivel.",
        [Etapa]).

explicar_evaluacion(magwm, NR, _, _, alto, Texto) :-
    NR >= 3,
    !,
    format(string(Texto),
        "Nivel global 'alto': en etapa 'magwm' se registraron ~w factores de riesgo (>= 3 en la parametrización inicial del prototipo).",
        [NR]).

explicar_evaluacion(magwm, NR, _, _, moderado, Texto) :-
    !,
    format(string(Texto),
        "Nivel global 'moderado': en etapa 'magwm' se registraron ~w factores de riesgo (< 3 para escala alta en el prototipo).",
        [NR]).

explicar_evaluacion(Etapa, NR, NP, Neto, Nivel, Texto) :-
    format(string(Texto),
        "Nivel global '~w': con etapa '~w', ~w factores de riesgo y ~w protectores efectivos, el puntaje neto (NR - NP) es ~w [umbrales operativos del prototipo].",
        [Nivel, Etapa, NR, NP, Neto]).