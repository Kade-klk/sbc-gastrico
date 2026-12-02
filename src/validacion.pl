:- module(validacion, [
    validar_entrada/1,
    datos_no_ingresados/2
]).

:- use_module('../kb/dominios').

validar_entrada(Datos) :-
    (   is_dict(Datos)
    ->  dict_pairs(Datos, _, Pares),
        findall(Mensaje,
            ( member(Clave-Valor, Pares),
              error_entrada(Clave, Valor, Mensaje)
            ),
            Errores)
    ;   Errores = ["El cuerpo JSON debe ser un objeto."]
    ),
    (   Errores == []
    ->  true
    ;   throw(entrada_invalida(Errores))
    ).

error_entrada(Clave, _, Mensaje) :-
    \+ dominios:dominio(Clave, _),
    !,
    format(string(Mensaje), "Variable desconocida: ~w", [Clave]).
error_entrada(Clave, Valor, Mensaje) :-
    dominios:dominio(Clave, Dominio),
    \+ valor_valido(Dominio, Valor),
    format(string(Mensaje), "Valor no válido para ~w: ~w", [Clave, Valor]).

valor_valido(entero(Minimo, Maximo), Valor) :-
    integer(Valor),
    Valor >= Minimo,
    Valor =< Maximo.
valor_valido(numero(Minimo, Maximo), Valor) :-
    number(Valor),
    Valor >= Minimo,
    Valor =< Maximo.
valor_valido(Opciones, Valor) :-
    is_list(Opciones),
    normalizar_opcion(Valor, Atom),
    memberchk(Atom, Opciones).

normalizar_opcion(Valor, Atom) :-
    string(Valor),
    !,
    atom_string(Atom, Valor).
normalizar_opcion(Valor, Valor) :-
    atom(Valor).

datos_no_ingresados(Datos, Faltantes) :-
    findall(Clave,
        ( dominios:dominio(Clave, _),
          \+ get_dict(Clave, Datos, _)
        ),
        Faltantes).
