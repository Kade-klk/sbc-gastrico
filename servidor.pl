:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_header)).

:- use_module('kb/carga_kb').
:- use_module('kb/dominios').
:- use_module('src/motor').
:- use_module('src/validacion').
:- use_module('src/explicacion').

% Rutas HTTP
:- http_handler(root(.), http_reply_file('web/index.html', []), []).
:- http_handler(root('api/evaluar'), manejar_evaluar, [method(post)]).

% Manejador POST /api/evaluar
manejar_evaluar(Request) :-
    catch(
        evaluar_peticion(Request),
        entrada_invalida(Errores),
        reply_json_dict(_{errores: Errores}, [status(400)])
    ).

evaluar_peticion(Request) :-
    http_read_json_dict(Request, Datos),
    validacion:validar_entrada(Datos),
    carga_kb:limpiar_hechos,
    cargar_hechos_desde_dict(Datos),
    motor:evaluar_paciente(resultado(NivelGlobal, PuntajeTotal, ResumenDims, Factores)),
    motor:etapa_actual(Etapa),
    contar_riesgo_protector_efectivo(Etapa, NR, NP),
    explicacion:explicar_evaluacion(Etapa, NR, NP, PuntajeTotal, NivelGlobal, ExplicacionGlobal),
    formatear_dimensiones(ResumenDims, DimsDict),
    formatear_factores(Factores, FactoresLista),
    validacion:datos_no_ingresados(Datos, DatosNoIngresados),
    Respuesta = _{
        nivel_global: NivelGlobal,
        puntaje_total: PuntajeTotal,
        protectores_efectivos: NP,
        explicacion_global: ExplicacionGlobal,
        dimensiones: DimsDict,
        factores_activos: FactoresLista,
        datos_no_ingresados: DatosNoIngresados
    },
    reply_json_dict(Respuesta).

contar_riesgo_protector_efectivo(Etapa, NR, NP) :-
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
            explicacion:explicar_factor(Term, Explicacion)
        ),
        ListaDicts
    ).

% Por defecto usa 8080; SBC_PORT permite elegir otro puerto local.
servidor_puerto(Puerto) :-
    (   getenv('SBC_PORT', Texto)
    ->  atom_number(Texto, Puerto)
    ;   Puerto = 8080
    ).

:- servidor_puerto(Puerto),
   http_server(http_dispatch, [port('127.0.0.1':Puerto)]),
   format("Servidor activo en http://127.0.0.1:~w~n", [Puerto]).