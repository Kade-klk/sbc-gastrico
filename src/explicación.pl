:- module(explicacion, [
    explicar_factor/2,
    explicar_evaluacion/5
]).

:- use_module('../kb/carga_kb').
:- use_module('motor').

% ------------------------------------------------------------------------------
% Explicación de cada regla/factor activo: explicar_factor(+FactorTerm, -Texto)
% ------------------------------------------------------------------------------
explicar_factor(factor('R1', _, _, Traza, _), Texto) :-
    carga_kb:hecho(fuente_agua, Fuente),
    format(string(Texto),
        "Se detectó consumo de agua de fuente no potable (~w) [trazabilidad: ~w].",
        [Fuente, Traza]).

explicar_factor(factor('R2', _, _, Traza, _), Texto) :-
    carga_kb:hecho(refrigeracion_hogar, no),
    format(string(Texto),
        "Se reportó ausencia de refrigeración en el hogar [trazabilidad: ~w; PROVISIONAL].",
        [Traza]).

explicar_factor(factor('R3', _, _, Traza, _), Texto) :-
    carga_kb:hecho(exposicion_ocupacional, Tipo),
    carga_kb:hecho(anios_exposicion, Anios),
    format(string(Texto),
        "Se registró exposición ocupacional a ~w durante ~w años (>= 5 años, PROVISIONAL) [trazabilidad: ~w].",
        [Tipo, Anios, Traza]).

explicar_factor(factor('R4', _, _, Traza, _), Texto) :-
    carga_kb:hecho(zona_residencia, alta_incidencia),
    format(string(Texto),
        "El paciente reside en una zona de alta incidencia endémica [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R10', _, _, Traza, _), Texto) :-
    carga_kb:hecho(edad, Edad),
    format(string(Texto),
        "La edad reportada es ~w años (umbral actual >= 50 años, PROVISIONAL) [trazabilidad: ~w].",
        [Edad, Traza]).

explicar_factor(factor('R11', _, _, Traza, _), Texto) :-
    carga_kb:hecho(antecedente_familiar_cg, primer_grado),
    format(string(Texto),
        "Existe antecedente familiar de primer grado con cáncer gástrico [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R12', _, _, Traza, _), Texto) :-
    carga_kb:hecho(antecedente_familiar_cg, segundo_grado),
    format(string(Texto),
        "Existe antecedente familiar de segundo grado con cáncer gástrico [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R14', _, _, Traza, _), Texto) :-
    carga_kb:hecho(antecedente_gastrico, Condicion),
    format(string(Texto),
        "Se reportó antecedente gástrico de ~w [trazabilidad: ~w; PROVISIONAL].",
        [Condicion, Traza]).

explicar_factor(factor('R20', _, _, Traza, _), Texto) :-
    carga_kb:hecho(consumo_sal, alto),
    format(string(Texto),
        "Se reportó consumo alto de sal [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R21', _, _, Traza, _), Texto) :-
    carga_kb:hecho(frecuencia_ahumados_semana, Dias),
    format(string(Texto),
        "Se reportaron ~w días/semana con ahumados o nitritos (>= 3 días/sem, PROVISIONAL) [trazabilidad: ~w].",
        [Dias, Traza]).

explicar_factor(factor('R22', _, _, Traza, _), Texto) :-
    carga_kb:hecho(porciones_frutas_verduras_dia, Porciones),
    format(string(Texto),
        "El consumo de frutas/verduras es de ~w porciones/día (< 2 porciones/día, PROVISIONAL) [trazabilidad: ~w].",
        [Porciones, Traza]).

explicar_factor(factor('R23', _, _, Traza, _), Texto) :-
    carga_kb:hecho(estado_tabaquismo, fumador_activo),
    carga_kb:hecho(paquetes_anio, PA),
    format(string(Texto),
        "Tabaquismo activo con ~w paquetes-año (>= 10 paquetes-año, PROVISIONAL) [trazabilidad: ~w].",
        [PA, Traza]).

explicar_factor(factor('R24', _, _, Traza, _), Texto) :-
    carga_kb:hecho(consumo_alcohol, elevado),
    format(string(Texto),
        "Se reportó consumo elevado de alcohol [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R25', _, _, Traza, protector), Texto) :-
    carga_kb:hecho(frutas_verduras, alto),
    motor:etapa_actual(Etapa),
    (   memberchk(Etapa, [im, dys, gc]) ->
        format(string(Texto),
            "Consumo alto de frutas/verduras (factor protector) presente, pero sin efecto reductor desde la etapa ~w [trazabilidad: ~w].",
            [Etapa, Traza])
    ;   format(string(Texto),
            "Consumo alto de frutas/verduras actúa como factor protector activo [trazabilidad: ~w; PROVISIONAL].",
            [Traza])
    ).

explicar_factor(factor('R30', _, _, Traza, _), Texto) :-
    carga_kb:hecho(h_pylori, positivo),
    carga_kb:hecho(tratamiento_erradicacion, no),
    format(string(Texto),
        "Infección por H. pylori positiva sin erradicación reportada [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R31', _, _, Traza, _), Texto) :-
    carga_kb:hecho(h_pylori, positivo),
    carga_kb:hecho(cepa_caga, positivo),
    format(string(Texto),
        "Se identificó infección por H. pylori con cepa CagA positiva [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R32', _, _, Traza, _), Texto) :-
    carga_kb:hecho(veb_gastrico, positivo),
    format(string(Texto),
        "Se reportó positividad para Virus de Epstein-Barr (VEB) gástrico [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R40', _, _, Traza, _), Texto) :-
    format(string(Texto),
        "Sinergia informativa entre H. pylori activo (R30) y dieta alta en sal (R20); no suma puntaje adicional [trazabilidad: ~w].",
        [Traza]).

explicar_factor(factor('R41', _, _, Traza, _), Texto) :-
    format(string(Texto),
        "Sinergia informativa entre H. pylori activo (R30) y tabaquismo significativo (R23); no suma puntaje adicional [trazabilidad: ~w].",
        [Traza]).

% Respaldo genérico por si se agrega una regla nueva sin explicación específica
explicar_factor(factor(Id, Dim, Factor, Traza, Riesgo), Texto) :-
    format(string(Texto),
        "Regla ~w activada para el factor '~w' (dimensión: ~w, categoría: ~w) [trazabilidad: ~w].",
        [Id, Factor, Dim, Riesgo, Traza]).

% ------------------------------------------------------------------------------
% Explicación del nivel global: explicar_evaluacion(+Etapa, +NR, +NP, +Neto, +Nivel, -ExplicacionGlobal)
% ------------------------------------------------------------------------------
explicar_evaluacion(gc, _, _, _, remision_oncologia, Texto) :-
    !,
    Texto = "La etapa histopatológica reportada es 'gc' (cáncer gástrico confirmado), por lo que el caso sale del tamizaje preventivo y se orienta a remisión oncológica [PROVISIONAL].".

explicar_evaluacion(Etapa, _, _, _, alto, Texto) :-
    memberchk(Etapa, [im, dys]),
    !,
    format(string(Texto),
        "El nivel global es 'alto' porque la etapa de Correa '~w' constituye umbral avanzado/de no retorno en el modelo y los factores protectores no reducen el nivel [PROVISIONAL].",
        [Etapa]).

explicar_evaluacion(magwm, NR, _, _, alto, Texto) :-
    NR >= 3,
    !,
    format(string(Texto),
        "En etapa 'magwm' se registraron ~w factores de riesgo (>= 3, PROVISIONAL), por lo que el nivel global asciende a 'alto'.",
        [NR]).

explicar_evaluacion(magwm, NR, _, _, moderado, Texto) :-
    !,
    format(string(Texto),
        "En etapa 'magwm' se registraron ~w factores de riesgo (< 3 para escala alta, PROVISIONAL), asignando nivel global 'moderado'.",
        [NR]).

explicar_evaluacion(Etapa, NR, NP, Neto, Nivel, Texto) :-
    format(string(Texto),
        "Con etapa '~w', ~w factores de riesgo y ~w protectores efectivos, los factores netos son ~w (NR - NP), resultando en nivel global '~w' [umbrales PROVISIONAL].",
        [Etapa, NR, NP, Neto, Nivel]).