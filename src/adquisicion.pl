:- module(adquisicion, [validar_kb/0]).

:- use_module(library(readutil)).
:- use_module('../kb/carga_kb').
:- use_module('../kb/dominios').

regla(Id, Traza, Cuerpo) :-
    clause(carga_kb:regla_factor(Id, _, _, Traza, _), Cuerpo).
regla(Id, Traza, Cuerpo) :-
    clause(carga_kb:regla_compuesta(Id, _, _, Traza, _), Cuerpo).

goal_en((A, B), Goal) :-
    !,
    ( goal_en(A, Goal)
    ; goal_en(B, Goal)
    ).
goal_en((A ; B), Goal) :-
    !,
    ( goal_en(A, Goal)
    ; goal_en(B, Goal)
    ).
goal_en((Module:Goal), Module:Subgoal) :-
    atom(Module),
    !,
    goal_en(Goal, Subgoal).
goal_en(\+ Goal, Subgoal) :-
    !,
    goal_en(Goal, Subgoal).
goal_en(Goal, Goal).

variable_de_entrada(Cuerpo, Clave) :-
    goal_en(Cuerpo, carga_kb:hecho(Clave, _)).

validar_kb :-
    read_file_to_string('docs/protocolo.md', Protocolo, []),
    read_file_to_string('web/index.html', Interfaz, []),
    findall(Id, regla(Id, _, _), Ids),
    sort(Ids, IdsUnicos),
    findall(Id,
        ( member(Id, IdsUnicos),
          include(==(Id), Ids, Coincidencias),
          length(Coincidencias, Cantidad),
          Cantidad > 1
        ),
        Duplicados),
    sort(Duplicados, DuplicadosUnicos),
    findall(Id, (regla(Id, Traza, _), sub_atom(Traza, _, _, _, 'P?')), Pendientes),
    sort(Pendientes, PendientesUnicos),
    findall(Id-Traza,
        ( regla(Id, Traza, _),
          \+ traza_formada(Id, Traza)
        ),
        TrazasMalformadas0),
    sort(TrazasMalformadas0, TrazasMalformadas),
    findall(Id-Clave,
        ( regla(Id, _, Cuerpo),
          variable_de_entrada(Cuerpo, Clave),
          \+ dominios:dominio(Clave, _)
        ),
        SinDominio0),
    sort(SinDominio0, SinDominio),
    findall(Id-PRef,
        ( regla(Id, Traza, _),
          referencia_parrafo(Traza, PRef),
          format(string(Marcador), "[~w]", [PRef]),
          \+ sub_string(Protocolo, _, _, _, Marcador)
        ),
        SinParrafo0),
    sort(SinParrafo0, SinParrafo),
    findall(Id-Clave,
        ( regla(Id, _, Cuerpo),
          variable_de_entrada(Cuerpo, Clave),
          \+ campo_en_interfaz(Clave, Interfaz)
        ),
        SinCampo0),
    sort(SinCampo0, SinCampo),
    length(Ids, CantidadReglas),
    format("Reglas: ~w~nIDs duplicados: ~w~nTrazabilidad P?: ~w~nTrazas malformadas: ~w~n", [
        CantidadReglas, DuplicadosUnicos, PendientesUnicos, TrazasMalformadas
    ]),
    format("Variables sin dominio: ~w~nReferencias sin párrafo: ~w~n", [
        SinDominio, SinParrafo
    ]),
    format("Variables de reglas sin campo en interfaz: ~w~n", [SinCampo]),
    (   DuplicadosUnicos == [],
        PendientesUnicos == [],
    TrazasMalformadas == [],
        SinDominio == [],
        SinParrafo == [],
        SinCampo == []
    ->  true
    ;   throw(error(validacion_kb_fallida, _))
    ).

referencia_parrafo(Traza, PRef) :-
    sub_atom(Traza, PosDosPuntos, 1, _, ':'),
    Inicio is PosDosPuntos + 1,
    sub_atom(Traza, Inicio, _, 0, PRef),
    PRef \== '?'.

traza_formada(Id, Traza) :-
    format(atom(Prefijo), "~w:P", [Id]),
    atom_concat(Prefijo, Numero, Traza),
    atom_chars(Numero, Digitos),
    Digitos \== [],
    maplist(es_digito, Digitos).

es_digito(Caracter) :-
    char_type(Caracter, digit).

campo_en_interfaz(Clave, Interfaz) :-
    format(string(Atributo), 'name="~w"', [Clave]),
    sub_string(Interfaz, _, _, _, Atributo).
