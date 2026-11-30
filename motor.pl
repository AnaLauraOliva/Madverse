% Definición de los hechos 
:- dynamic universe/1.         % universe(U)
:- dynamic active_universe/1.  % active_universe(U)

:- dynamic def_property/3.     % def_property(U, Name, Type)
:- dynamic def_role/3.         % def_role(U, Name, Principal)
:- dynamic def_group/2.        % def_group(U, Name)
:- dynamic def_relationship/2. % def_relationship(U, Type)

:- dynamic character/2.        % character(U, P)
:- dynamic belongs_to/3.       % belongs_to(U, P, Group)
:- dynamic has_role/3.         % has_role(U, P, Role)
:- dynamic property/4.         % property(U, P, Name, Value)
:- dynamic relationship/4.     % relationship(U, Type, P1, P2)

universe_table(universe, 1).
universe_table(def_property, 3).
universe_table(def_role, 3).
universe_table(def_group, 2).
universe_table(def_relationship, 2).
universe_table(character, 2).
universe_table(belongs_to, 3).
universe_table(has_role, 3).
universe_table(property, 4).
universe_table(relationship, 4).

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
    (   def_role(U, R, _) 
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

define_role(U, Role, Principal) :- 
    (   def_role(U, Role, _) 
    ->  warning('Ese rol ya está definido.'), fail
    ;   assertz(def_role(U, Role, Principal))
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
