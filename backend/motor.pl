% Definición de los hechos 
:- dynamic universe/1.         % universe(U)
:- dynamic active_universe/1.  % active_universe(U)

:- dynamic def_property/3.     % def_property(U, Name, Type)
:- dynamic def_role/2.         % def_role(U, Name)
:- dynamic def_group/2.        % def_group(U, Name)
:- dynamic def_relationship/2. % def_relationship(U, Type)

:- dynamic character/2.        % character(U, P)
:- dynamic belongs_to/3.       % belongs_to(U, P, Group)
:- dynamic has_role/3.         % has_role(U, P, Role)
:- dynamic property/4.         % property(U, P, Name, Value)
:- dynamic relationship/4.     % relationship(U, Type, P1, P2)
:- dynamic is_principal/3.

universe_table(universe, 1).
universe_table(def_property, 3).
universe_table(def_role, 2).
universe_table(def_group, 2).
universe_table(def_relationship, 2).
universe_table(character, 2).
universe_table(belongs_to, 3).
universe_table(has_role, 3).
universe_table(property, 4).
universe_table(relationship, 4).
universe_table(is_principal, 3).

% Avisos y comprobaciones

warning(Message) :- 
    format(" [!] ~w~n", [Message]).

require_character(U, C):- 
    (   character(U, C) 
    ->  true
    ;   format(" [!] El personaje '~w' no existe. ~n", [C]), 
    fail
    ).

require_group(U, G) :- 
    (   def_group(U, G) 
    ->  true
    ;   format(" [!] El grupo '~w' no está definido.~n", [G]), 
    fail
    ).

require_role(U, R) :- 
    (   def_role(U, R) 
    ->  true
    ;   format(" [!] El rol '~w' no está definido.~n", [R]), 
    fail
    ).

require_relationship(U, T) :- 
    (   def_relationship(U, T) 
    ->  true
    ;   format(" [!] La relación de tipo '~w' no está definida.~n", [T]), 
    fail
    ).

require_property(U, Name, Type) :- 
    (   def_property(U, Name, T) 
    ->  Type=T
    ;   format(" [!] La propiedad '~w' no está definida.~n", [Name]),
    fail
    ).

require_numeric(U, Name) :- 
    require_property(U, Name, Type), 
    (   Type == number 
    ->  true
    ; warning('Esa propiedad no es numérica.'),
    fail
    ).

% Operaciones sobre universos
create_universe(U) :- 
    (   universe(U) 
    ->  warning('Ya hay un universo cargado con ese nombre.'), fail
    ;   universe_file(U, Path), exists_file(Path) 
    ->  warning('Ya existe un archivo con ese nombre; cárgalo en vez de crearlo.'), fail
    ;   assertz(universe(U))
    ).

activate(U) :- 
    retractall(active_universe(_)),
    assertz(active_universe(U)).

% Definir esquema: primero se comprueba que no exista ya para evitar duplicados
define_property(U, Name, Type) :- 
    (   def_property(U, Name, _) 
    ->  warning('Esa propiedad ya está definida.'), fail
    ;   assertz(def_property(U, Name, Type))
    ).

define_role(U, Role) :- 
    (   def_role(U, Role) 
    ->  warning('Ese rol ya está definido.'), fail
    ;   assertz(def_role(U, Role))
    ).

define_group(U, G) :- 
    (   def_group(U, G) 
    ->  warning('Ese grupo ya está definido.'), fail
    ;   assertz(def_group(U, G))
    ).

define_relationship(U, Type) :- 
    (   def_relationship(U, Type) 
    ->  warning('Ese tipo de relación ya está definido.'), fail; 
    assertz(def_relationship(U, Type))
    ).

define_mainity(U, R, G):-
    require_group(U,G),
    require_role(U, R),
    (   is_principal(U, R, G)
    ->  warning('El rol ya es principal para ese grupo.'), fail
    ;   assertz(is_principal(U, R, G))
    ).
% Operaciones para agregar personajes y sus datos

add_character(U, C) :- 
    (   character(U, C) 
    ->  warning('Ese personaje ya existe.'), fail
    ;   assertz(character(U, C))
    ).

assign_group(U, C, G) :- 
    require_character(U, C),
    require_group(U, G), 
    (   belongs_to(U, C, G) 
    ->  warning('El personaje ya pertenece a ese grupo.'), fail
    ;   assertz(belongs_to(U, C, G))
    ).

assign_role(U, C, R) :- 
    require_character(U, C), 
    require_role(U, R), 
    (   has_role(U, C, R)
    ->  warning('El personaje ya tiene ese rol.'), fail
    ;   assertz(has_role(U, C, R))
    ).

value_of_type(number, V):- number(V), !.

value_of_type(text, V) :- atom(V), !.

value_of_type(_, _) :- 
    warning('El valor no corresponde al tipo de la propiedad'), 
    fail.

add_property_value(U, C, Name, V) :- 
    require_character(U,C), 
    require_property(U, Name, T), 
    value_of_type(T, V), 
    (   property(U, C, Name, V)
    ->  warning('Ese valor ya estaba registrado.'), fail
    ;   assertz(property(U, C, Name, V))
    ).

remove_property_values(U, C, Name) :- 
    require_character(U, C), 
    retractall(property(U, C, Name, _)).

register_relationship(U, Type, A, B) :- 
    require_relationship(U, Type), 
    require_character(U, A), 
    require_character(U, B), 
    (   A == B 
    ->  warning('Un personaje no puede relacionarse consigo mismo.'), fail
    ;   (relationship(U, Type, A, B) ; relationship(U, Type, B, A))
    ->  warning('Esa relación ya estaba registrada.'), fail
    ;   assertz(relationship(U, Type, A, B))
    ).

remove_character(U, C) :- 
    require_character(U, C),
    retractall(character(U, C)), 
    retractall(belongs_to(U, C, _)), 
    retractall(has_role(U, C, _)), 
    retractall(property(U, C, _, _)), 
    retractall(relationship(U, _, C, _)), 
    retractall(relationship(U, _, _, C)).

% Resto de eliminaciones de personaje

remove_belongs_to(U, C, G):-
    require_character(U, C),
    require_group(U, G),
    (   belongs_to(U, C, G)
    ->  retract(belongs_to(U, C, G))
    ;   warning('El personaje no pertenece a ese grupo.'), fail
    ).

remove_has_role(U, C, R):-
    require_character(U, C),
    require_role(U, R),
    (   has_role(U, C, R)
    ->  retract(has_role(U, C, R))
    ;   warning('El personaje no tiene ese rol.'), fail
    ).

remove_property_value(U, C, Name, Value):-
    require_character(U, C),
    require_property(U, Name, _),
    (   property(U, C, Name, Value)
    ->  retract(property(U, C, Name, Value))
    ;   warning('El personaje no tiene ese valor de propiedad.'), fail
    ).

remove_relationship(U, Type, A, B):-
    require_relationship(U, Type),
    require_character(U, A),
    require_character(U, B),
    (   relationship(U, Type, A, B)
    ->  retract(relationship(U, Type, A, B))
    ;   relationship(U, Type, B, A)
    ->  retract(relationship(U, Type, B, A))
    ;   warning('Esa relación no está registrada'), fail
    ).

remove_is_principal(U, R, G):-
    require_group(U, G),
    require_role(U, R),
    (   is_principal(U, R, G)
    ->  retract(is_principal(U, R, G))
    ;   warning('El rol no es principal en ese grupo.'), fail
    ).
% Eliminaciones del esquema
remove_property(U, Name):-
    require_property(U, Name, _),
    retractall(property(U, _, Name, _)),
    retractall(def_property(U, Name, _)).

remove_role(U, R):-
    require_role(U, R),
    retractall(has_role(U, _, R)),
    retractall(is_principal(U, R, _)),
    retractall(def_role(U, R)).

remove_group(U, G):-
    require_group(U, G),
    retractall(belongs_to(U, _, G)),
    retractall(is_principal(U, _, G)),
    retractall(def_group(U, G)).

remove_relationship_type(U, T):-
    require_relationship(U, T),
    retractall(relationship(U, T, _, _)),
    retractall(def_relationship(U, T)).

% Descartar un universo de la memoria

discard_universe(U):-
    forget_universe(U),
    (   active_universe(U)
    ->  retractall(active_universe(_))
    ; true
    ).

% Modificaciones
% Para modificar se borra el anterior y se reemplaza con el nuevo, además se debe modificar en cascada para que no hayan dependencias huérfanas

% Character está en character, belongs_to, relationship, has_role
modify_character_name(U, Old, New):-
    require_character(U, Old),
    (   character(U, New)
    ->  warning('Ya existe un personaje con ese nombre.'), fail
    ;   retract(character(U, Old)),
        assertz(character(U, New)),
        forall(retract(belongs_to(U, Old, G)), assertz(belongs_to(U, New, G))),
        forall(retract(has_role(U, Old, R)), assertz(has_role(U, New, R))),
        forall(retract(property(U, Old, P, V)), assertz(property(U, New, P, V))),
        forall(retract(relationship(U, Type, Old, B)), assertz(relationship(U, Type, New, B))),
        forall(retract(relationship(U, Type, A, Old)), assertz(relationship(U, Type, A, New)))
    ).

% Modificar el nombre de una propiedad
modify_property_name(U, Old, New):-
    require_property(U, Old, _),
    (   def_property(U, New, _)
    ->  warning('Ya existe una propiedad con ese nombre.'), fail
    ;   retract(def_property(U, Old, T)),
        assertz(def_property(U, New, T)),
        forall(retract(property(U, C, Old, V)),
               assertz(property(U, C, New, V)))
    ).
% Modificar el nombre de un grupo
modify_group_name(U, Old, New):-
    require_group(U, Old),
    (   def_group(U, New)
    ->  warning('Ya existe un grupo con ese nombre.'), fail
    ;   retract(def_group(U, Old)),
        assertz(def_group(U, New)),
        forall(retract(belongs_to(U, C, Old)),
               assertz(belongs_to(U, C, New))),
        forall(retract(is_principal(U, R, Old)),
               assertz(is_principal(U, R, New)))
    ).
% Modificar el nombre de un rol
modify_role_name(U, Old, New):-
    require_role(U, Old),
    (   def_role(U, New)
    ->  warning('Ya existe un rol con ese nombre.'), fail
    ;   retract(def_role(U, Old)),
        assertz(def_role(U, New)),
        forall(retract(has_role(U, C, Old)),
               assertz(has_role(U, C, New))),
        forall(retract(is_principal(U, Old, G)),
               assertz(is_principal(U, New, G)))
    ).
% Modificar el nombre de tipo de relación
modify_relationship_type_name(U, Old, New):-
    require_relationship(U, Old),
    (   def_relationship(U, New)
    ->  warning('Ya existe un tipo de relación con ese nombre.'), fail
    ;   retract(def_relationship(U, Old)),
        assertz(def_relationship(U, New)),
        forall(retract(relationship(U, Old, A, B)),
               assertz(relationship(U, New, A, B)))
    ).
