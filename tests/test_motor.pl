:- use_module(library(plunit)).
:- use_module('../kb/carga_kb').
:- use_module('../src/motor').
:- use_module('../src/validacion').
:- use_module('../src/explicacion').

:- begin_tests(motor_riesgo).

% ------------------------------------------------------------------------------
% Casos clave de lógica clínica y reglas de borde
% ------------------------------------------------------------------------------

test(caso1_hpylori_y_sal_sin_etapa, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == moderado),
    true(Neto == 2),
    true(memberchk(factor('R40', _, _, _, _), Factores))
]) :-
    carga_kb:registrar_hecho(h_pylori, positivo),
    carga_kb:registrar_hecho(tratamiento_erradicacion, no),
    carga_kb:registrar_hecho(consumo_sal, alto),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, Factores)).

test(h_pylori_sin_otros_factores_no_es_alto, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == bajo),
    true(Neto == 1)
]) :-
    carga_kb:registrar_hecho(h_pylori, positivo),
    carga_kb:registrar_hecho(tratamiento_erradicacion, no),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, _)).

test(caso2_magwm_con_tres_factores_riesgo, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == alto),
    true(Neto == 3)
]) :-
    carga_kb:registrar_hecho(etapa_correa, magwm),
    carga_kb:registrar_hecho(edad, 55),
    carga_kb:registrar_hecho(consumo_sal, alto),
    carga_kb:registrar_hecho(h_pylori, positivo),
    carga_kb:registrar_hecho(tratamiento_erradicacion, no),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, _)).

test(caso3_protector_anulado_en_im, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == alto),
    true(Neto == 0),
    true(memberchk(factor('R25', _, _, _, protector), Factores))
]) :-
    carga_kb:registrar_hecho(etapa_correa, im),
    carga_kb:registrar_hecho(frutas_verduras, alto),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, Factores)).

test(caso4_gc_remision_oncologia, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == remision_oncologia),
    true(Neto == 0)
]) :-
    carga_kb:registrar_hecho(etapa_correa, gc),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, _)).

test(gc_solo_remision_sin_puntaje_de_factores, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == remision_oncologia),
    true(Neto == 0),
    true(Factores == [])
]) :-
    carga_kb:registrar_hecho(etapa_correa, gc),
    carga_kb:registrar_hecho(edad, 55),
    carga_kb:registrar_hecho(consumo_sal, alto),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, Factores)).

% ------------------------------------------------------------------------------
% Perfiles de prueba: Túquerres, Pasto y Tumaco (PROVISIONALES para calibrar)
% ------------------------------------------------------------------------------

test(perfil_tuquerres_zona_alta_incidencia_y_dieta, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == moderado),
    true(Neto == 2)
]) :-
    carga_kb:registrar_hecho(zona_residencia, alta_incidencia),
    carga_kb:registrar_hecho(consumo_sal, alto),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, _)).

test(perfil_pasto_sin_biopsia_con_protector, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == bajo),
    true(Neto == 1)
]) :-
    carga_kb:registrar_hecho(zona_residencia, alta_incidencia),
    carga_kb:registrar_hecho(frutas_verduras, alto),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, _)).

test(perfil_tumaco_baja_incidencia_sin_factores, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == bajo),
    true(Neto == 0),
    true(Factores == [])
]) :-
    carga_kb:registrar_hecho(zona_residencia, baja_incidencia),
    carga_kb:registrar_hecho(fuente_agua, red_potable),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, Factores)).

test(protector_no_efectivo_sin_etapa_confirmada, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Neto == 0),
    true(Nivel == bajo)
]) :-
    carga_kb:registrar_hecho(frutas_verduras, alto),
    motor:evaluar_paciente(resultado(Nivel, Neto, _, _)),
    motor:etapa_actual(etapa_no_confirmada).

test(sin_datos_informacion_insuficiente, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Nivel == informacion_insuficiente),
    true(Neto == 0),
    true(Factores == [])
]) :-
    motor:evaluar_paciente(resultado(Nivel, Neto, _, Factores)).

test(hechos_deducidos_se_conservan, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(carga_kb:deducido(
        'R20',
        factor(conductual, dieta_alta_en_sal, alto),
        'R20:P7'
    ))
]) :-
    carga_kb:registrar_hecho(consumo_sal, alto),
    motor:evaluar_paciente(_).

test(cada_factor_tiene_una_sola_explicacion, [
    setup(carga_kb:limpiar_hechos),
    cleanup(carga_kb:limpiar_hechos),
    true(Cantidad == 1)
]) :-
    carga_kb:registrar_hecho(consumo_sal, alto),
    motor:evaluar_paciente(resultado(_, _, _, [Factor])),
    findall(Texto, explicacion:explicar_factor(Factor, Texto), Textos),
    length(Textos, Cantidad).

test(rechaza_edad_no_numerica, [
    throws(entrada_invalida(_))
]) :-
    validacion:validar_entrada(_{edad:"abc"}).

test(rechaza_clave_desconocida, [
    throws(entrada_invalida(_))
]) :-
    validacion:validar_entrada(_{clave_inexistente:valor}).

test(rechaza_valor_fuera_de_dominio, [
    throws(entrada_invalida(_))
]) :-
    validacion:validar_entrada(_{h_pylori:tal_vez}).

:- end_tests(motor_riesgo).