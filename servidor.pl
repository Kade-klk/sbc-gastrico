:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_header)).

:- use_module('kb/carga_kb').
:- use_module('src/motor').
:- use_module('src/explicacion').

% Rutas HTTP
:- http_handler(root(.), http_reply_file('web/index.html', []), []).
:- http_handler(root('api/evaluar'), manejar_evaluar, [method(post)]).

% Manejador POST /api/evaluar
manejar_evaluar(Request) :-
    http_read_json_dict(Request, Datos),
    carga_kb:limpiar_hechos,
    cargar_hechos_desde_dict(Datos),
    motor:evaluar_paciente(resultado(NivelGlobal, PuntajeTotal, ResumenDims, Factores)),
    motor:etapa_actual(Etapa),
    contar_riesgo_protector_efectivo(Etapa, Factores, NR, NP),
    explicacion:explicar_evaluacion(Etapa, NR, NP, PuntajeTotal, NivelGlobal, ExplicacionGlobal),
    formatear_dimensiones(ResumenDims, DimsDict),
    formatear_factores(Factores, FactoresLista),
    Respuesta = _{
        nivel_global: NivelGlobal,
        puntaje_total: PuntajeTotal,
        explicacion_global: ExplicacionGlobal,
        dimensiones: DimsDict,
        factores_activos: FactoresLista
    },
    reply_json_dict(Respuesta).

contar_riesgo_protector_efectivo(Etapa, Factores, NR, NP) :-
    findall(F, (
        member(F, Factores),
        F = factor(_, _, _, _, Riesgo),
        Riesgo \== sinergia_informativa,
        \+ carga_kb:regla_compuesta(_, _, FFactor, _, _),
        FFactor \== ''
    ), _),
    findall(factor(I, D, F, T, R), carga_kb:regla_factor(I, D, F, T, R), L0),
    sort(L0, Base),
    include(motor:es_riesgo, Base, Rs),
    include(motor:es_protector, Base, Ps),
    motor:protectores_efectivos(Etapa, Ps, PsEf),
    length(Rs, NR),
    length(PsEf, NP).

% Convierte cada par clave-valor del JSON entrante en un hecho dinámico
cargar_hechos_desde_dict(Dict) :-
    dict_pairs(Dict, _, Pares),
    forall(
        member(Clave-Valor, Pares),
        (
            normalizar_valor(Valor, ValorNormalizado),
            carga_kb:registrar_hecho(Clave, ValorNormalizado)
        )
    ).

normalizar_valor(Valor, ValorNormalizado) :-
    string(Valor),
    !,
    atom_string(ValorNormalizado, Valor).
normalizar_valor(Valor, Valor).

% Convierte [ambiental-0, ...] en un dict JSON limpio
formatear_dimensiones(ResumenDims, DimsDict) :-
    findall(Clave-Cantidad, member(Clave-Cantidad, ResumenDims), Pares),
    dict_create(DimsDict, dimensiones, Pares).

% Convierte términos factor/5 en objetos JSON legibles con su explicación
formatear_factores(Factores, ListaDicts) :-
    findall(
        _{
            id: Id,
            dimension: Dim,
            factor: Factor,
            trazabilidad: Traza,
            riesgo: Riesgo,
            explicacion: Explicacion
        },
        (
            member(Term, Factores),
            Term = factor(Id, Dim, Factor, Traza, Riesgo),
            explicacion:explicacion_factor(Term, Explicacion)
        ),
        ListaDicts
    ).

% Arrancar servidor en el puerto 8080
:- http_server(http_dispatch, [port(8080)]).
:- format("Servidor activo en http://localhost:8080~n").