:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_header)).

:- use_module('kb/carga_kb').
:- use_module('src/motor').

% Rutas HTTP
:- http_handler(root(.), http_reply_file('web/index.html', []), []).
:- http_handler(root('api/evaluar'), manejar_evaluar, [method(post)]).

% Manejador POST /api/evaluar
manejar_evaluar(Request) :-
    http_read_json_dict(Request, Datos),
    carga_kb:limpiar_hechos,
    cargar_hechos_desde_dict(Datos),
    motor:evaluar_paciente(resultado(NivelGlobal, PuntajeTotal, ResumenDims, Factores)),
    formatear_dimensiones(ResumenDims, DimsDict),
    formatear_factores(Factores, FactoresLista),
    Respuesta = _{
        nivel_global: NivelGlobal,
        puntaje_total: PuntajeTotal,
        dimensiones: DimsDict,
        factores_activos: FactoresLista
    },
    reply_json_dict(Respuesta).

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

% Convierte términos factor/5 en objetos JSON legibles
formatear_factores(Factores, ListaDicts) :-
    findall(
        _{
            id: Id,
            dimension: Dim,
            factor: Factor,
            trazabilidad: Traza,
            riesgo: Riesgo
        },
        member(factor(Id, Dim, Factor, Traza, Riesgo), Factores),
        ListaDicts
    ).

% Arrancar servidor en el puerto 8080
:- http_server(http_dispatch, [port(8080)]).
:- format("Servidor activo en http://localhost:8080~n").