:- module(dominios, [dominio/2]).

dominio(etapa_correa, [sin_biopsia, mg, nacg, magwm, im, dys, gc]).
dominio(edad, entero(0, 120)).
dominio(antecedente_familiar_cg, [ninguno, primer_grado, segundo_grado]).
dominio(fuente_agua, [red_potable, pozo_sin_tratar, rio_quebrada, cisterna_sin_cloro]).
dominio(refrigeracion_hogar, [si, no]).
dominio(zona_residencia, [baja_incidencia, alta_incidencia]).
dominio(exposicion_ocupacional, [pesticidas, polvo_carbon_metal, industria_caucho]).
dominio(anios_exposicion, entero(0, 60)).
dominio(consumo_sal, [bajo, alto]).
dominio(frecuencia_ahumados_semana, entero(0, 7)).
dominio(porciones_frutas_verduras_dia, numero(0, 15)).
dominio(frutas_verduras, [bajo, alto]).
dominio(consumo_alcohol, [ninguno, moderado, elevado]).
dominio(estado_tabaquismo, [nunca, exfumador, fumador_activo]).
dominio(paquetes_anio, numero(0, 150)).
dominio(h_pylori, [negativo, positivo]).
dominio(tratamiento_erradicacion, [si, no]).
dominio(cepa_caga, [no, positivo]).
dominio(veb_gastrico, [negativo, positivo]).
