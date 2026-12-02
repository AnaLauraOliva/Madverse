% backend/server.pl — API HTTP para la GUI web de Madverse.

:- style_check(-singleton).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_files)).
:- use_module(library(http/http_parameters)).
:- use_module(library(lists)).
:- use_module(library(uri)).

:- dynamic web_root/1.

:- prolog_load_context(directory, ServerDir),
   directory_file_path(ServerDir, '..', Root0),
   absolute_file_name(Root0, Root),
   assertz(web_root(Root)).

% ---------------------------------------------------------------------------
% Utilidades
% ---------------------------------------------------------------------------

as_atom(Value, Atom) :-
    (   atom(Value)
    ->  Atom = Value
    ;   string(Value)
    ->  atom_string(Atom, Value)
    ;   number(Value)
    ->  number_string(Value, Text),
        atom_string(Atom, Text)
    ;   term_to_atom(Value, Atom)
    ).

normalize_name(Raw, Atom) :-
    as_atom(Raw, A0),
    normalize_space(atom(A1), A0),
    downcase_atom(A1, A2),
    atomic_list_concat(Parts, ' ', A2),
    atomic_list_concat(Parts, '_', Atom).

body_atom(Dict, Key, Atom) :-
    (   get_dict(Key, Dict, Raw)
    ->  normalize_name(Raw, Atom)
    ;   Atom = ''
    ).

value_for_type(number, Raw, Value) :-
    (   number(Raw)
    ->  Value = Raw
    ;   as_atom(Raw, Atom),
        atom_number(Atom, Value)
    ).
value_for_type(text, Raw, Value) :-
    normalize_name(Raw, Value).

attempt(Goal, Result) :-
    catch(
        with_output_to(string(Out),
            (   call(Goal)
            ->  Result = ok
            ;   Result = error(Out)
            )),
        Error,
        (   message_to_string(Error, Msg),
            Result = error(Msg)
        )).

reply_error(Message) :-
    reply_json_dict(_{error: Message}, [status(400)]).

reply_result(ok) :-
    reply_json_dict(_{ok: true}).
reply_result(error(Message)) :-
    clean_message(Message, Clean),
    reply_error(Clean).

clean_message(Message, Clean) :-
    (   string(Message)
    ->  Text = Message
    ;   atom_string(Text, Message)
    ),
    normalize_space(string(Normalized0), Text),
    (   sub_string(Normalized0, 0, 4, _, "[!] ")
    ->  sub_string(Normalized0, 4, _, 0, Body)
    ;   Body = Normalized0
    ),
    normalize_space(string(Normalized), Body),
    (   Normalized == ""
    ->  Clean = "La operación no se pudo completar."
    ;   Clean = Normalized
    ).

% ---------------------------------------------------------------------------
% Serialización del universo
% ---------------------------------------------------------------------------

universe_state(U, Dict) :-
    findall(_{name: N, type: T}, def_property(U, N, T), Properties),
    findall(_{name: R, principalGroups: PrincipalGroups},
            (   def_role(U, R),
                findall(G, is_principal(U, R, G), RawGroups),
                sort(RawGroups, PrincipalGroups)
            ),
            Roles),
    findall(_{name: G}, def_group(U, G), Groups),
    findall(_{name: T}, def_relationship(U, T), RelationshipTypes),
    findall(Char, character_json(U, _, Char), Characters),
    Dict = _{
        name: U,
        properties: Properties,
        roles: Roles,
        groups: Groups,
        relationshipTypes: RelationshipTypes,
        characters: Characters
    }.

character_json(U, C, Dict) :-
    character(U, C),
    findall(_{name: G}, belongs_to(U, C, G), Groups),
    findall(_{name: R}, has_role(U, C, R), Roles),
    findall(Prop, character_property_json(U, C, Prop), Properties),
    findall(Rel, character_relationship_json(U, C, Rel), Relationships0),
    sort(Relationships0, Relationships),
    Dict = _{name: C, groups: Groups, roles: Roles, properties: Properties, relationships: Relationships}.

character_property_json(U, C, _{name: N, type: T, values: Values}) :-
    def_property(U, N, T),
    findall(V, property(U, C, N, V), Values),
    Values \== [].

character_relationship_json(U, C, _{type: T, other: O}) :-
    related(U, T, C, O).

ranking_json([], []).
ranking_json([Value-Character | Rest], [_{character: Character, value: Value} | Json]) :-
    ranking_json(Rest, Json).

pairs_json([], []).
pairs_json(Pairs0, Json) :-
    Pairs0 \== [],
    maplist(canonical_pair, Pairs0, Canonical0),
    sort(Canonical0, Canonical),
    pairs_json_(Canonical, Json).

pairs_json_([], []).
pairs_json_([A-B | Rest], [_{a: A, b: B} | Json]) :-
    pairs_json_(Rest, Json).

canonical_pair(A-B, Pair) :-
    (   A @< B
    ->  Pair = A-B
    ;   Pair = B-A
    ).

% ---------------------------------------------------------------------------
% Consultas
% ---------------------------------------------------------------------------

api_query(U, Type, Body, Result) :-
    (   Type == belongs
    ->  body_atom(Body, character, C),
        body_atom(Body, group, G),
        (   def_group(U, G)
        ->  (   belongs_to(U, C, G)
            ->  Result = _{result: true}
            ;   Result = _{result: false}
            )
        ;   Result = error('El grupo no está definido.')
        )
    ;   Type == total
    ->  body_atom(Body, group, G),
        body_atom(Body, property, P),
        (   def_group(U, G)
        ->  (   def_property(U, P, number)
            ->  total_group(U, G, P, Total),
                Result = _{total: Total}
            ;   Result = error('La propiedad no existe o no es numérica.')
            )
        ;   Result = error('El grupo no está definido.')
        )
    ;   Type == shared
    ->  body_atom(Body, a, A),
        body_atom(Body, b, B),
        body_atom(Body, property, P),
        (   A == B
        ->  Result = error('Debes elegir dos personajes distintos.')
        ;   def_property(U, P, _)
        ->  shared_values(U, A, B, P, Values),
            Result = _{values: Values}
        ;   Result = error('La propiedad no está definida.')
        )
    ;   Type == roles
    ->  body_atom(Body, group, G),
        (   def_group(U, G)
        ->  principal_roles(U, G, Principal),
            missing_roles(U, G, Missing),
            Result = _{principal: Principal, missing: Missing}
        ;   Result = error('El grupo no está definido.')
        )
    ;   Type == ranking
    ->  body_atom(Body, property, P),
        (   def_property(U, P, number)
        ->  ranking(U, P, desc, Pairs),
            ranking_json(Pairs, Json),
            Result = _{ranking: Json}
        ;   Result = error('La propiedad no existe o no es numérica.')
        )
    ;   Type == count
    ->  body_atom(Body, group, G),
        body_atom(Body, property, P),
        (   get_dict(value, Body, RawValue)
        ->  true
        ;   RawValue = ''
        ),
        (   def_group(U, G)
        ->  (   def_property(U, P, PropType)
            ->  (   value_for_type(PropType, RawValue, Value)
                ->  members_with_value(U, G, P, Value, Members),
                    length(Members, Count),
                    Result = _{count: Count, members: Members}
                ;   Result = error('El valor no corresponde al tipo de la propiedad.')
                )
            ;   Result = error('La propiedad no está definida.')
            )
        ;   Result = error('El grupo no está definido.')
        )
    ;   Type == relationships
    ->  body_atom(Body, relationship, T),
        body_atom(Body, groupA, G1),
        body_atom(Body, groupB, G2),
        (   def_relationship(U, T)
        ->  (   def_group(U, G1)
            ->  (   def_group(U, G2)
                ->  relationships_between_groups(U, T, G1, G2, Pairs),
                    pairs_json(Pairs, Json),
                    Result = _{pairs: Json}
                ;   Result = error('El segundo grupo no está definido.')
                )
            ;   Result = error('El primer grupo no está definido.')
            )
        ;   Result = error('El tipo de relación no está definido.')
        )
    ;   Result = error('Consulta no válida.')
    ).

% ---------------------------------------------------------------------------
% Handlers
% ---------------------------------------------------------------------------

health(_Request) :-
    reply_json_dict(_{ok: true, service: "madverse"}).

universes_handler(_Request) :-
    findall(U, universe(U), Memory0),
    sort(Memory0, Memory),
    universes_on_disk(Disk),
    (   active_universe(Active0)
    ->  Active = Active0
    ;   Active = ""
    ),
    reply_json_dict(_{memory: Memory, disk: Disk, active: Active}).

create_universe_handler(Request) :-
    http_read_json_dict(Request, Body),
    body_atom(Body, name, U),
    (   U == ''
    ->  reply_error('El nombre del universo no puede estar vacío.')
    ;   attempt((create_universe(U), activate(U)), Result),
        (   Result == ok
        ->  reply_json_dict(_{ok: true, name: U})
        ;   reply_result(Result)
        )
    ).

load_universe_handler(_Request, Name) :-
    normalize_name(Name, U),
    (   universe_file(U, Path),
        exists_file(Path)
    ->  attempt((load_universe(U), activate(U)), Result),
        reply_result(Result)
    ;   reply_error('No hay un archivo guardado con ese nombre.')
    ).

activate_universe_handler(_Request, Name) :-
    normalize_name(Name, U),
    (   universe(U)
    ->  activate(U),
        reply_json_dict(_{ok: true})
    ;   reply_error('Ese universo no está cargado en memoria.')
    ).

save_universe_handler(_Request, Name) :-
    normalize_name(Name, U),
    attempt(save_universe(U), Result),
    reply_result(Result).

delete_universe_handler(Request, Name) :-
    normalize_name(Name, U),
    http_parameters(Request, [file(File, [default(false), boolean])]),
    (   universe(U)
    ->  discard_universe(U)
    ;   true
    ),
    (   File == true
    ->  attempt(delete_universe_file(U), Result)
    ;   Result = ok
    ),
    reply_result(Result).

universe_state_handler(_Request, Name) :-
    normalize_name(Name, U),
    (   universe(U)
    ->  universe_state(U, State),
        reply_json_dict(State)
    ;   reply_error('Ese universo no está cargado en memoria.')
    ).

add_property_handler(Request, Name) :-
    normalize_name(Name, U),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, Property),
    body_atom(Body, type, Type),
    (   Property == ''
    ->  reply_error('El nombre de la propiedad no puede estar vacío.')
    ;   memberchk(Type, [number, text])
    ->  attempt(define_property(U, Property, Type), Result),
        reply_result(Result)
    ;   reply_error('El tipo de propiedad debe ser "number" o "text".')
    ).

remove_property_handler(_Request, Name, Property) :-
    normalize_name(Name, U),
    normalize_name(Property, P),
    attempt(remove_property(U, P), Result),
    reply_result(Result).

% Renombrado genérico: el cuerpo trae el nombre nuevo en `name`.
rename_handler(Request, Name, RawOld, Predicate) :-
    normalize_name(Name, U),
    normalize_name(RawOld, Old),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, New),
    (   New == ''
    ->  reply_error('El nombre nuevo no puede estar vacío.')
    ;   attempt(call(Predicate, U, Old, New), Result),
        (   Result == ok
        ->  reply_json_dict(_{ok: true, name: New})
        ;   reply_result(Result)
        )
    ).

rename_property_handler(Request, Name, Property) :-
    rename_handler(Request, Name, Property, modify_property_name).

add_role_handler(Request, Name) :-
    normalize_name(Name, U),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, Role),
    (   Role == ''
    ->  reply_error('El nombre del rol no puede estar vacío.')
    ;   attempt(define_role(U, Role), Result),
        reply_result(Result)
    ).

mark_principal_handler(Request, Name, Role) :-
    normalize_name(Name, U),
    normalize_name(Role, R),
    http_read_json_dict(Request, Body),
    body_atom(Body, group, Group),
    (   Group == ''
    ->  reply_error('Debes indicar un grupo.')
    ;   attempt(define_mainity(U, R, Group), Result),
        reply_result(Result)
    ).

unmark_principal_handler(_Request, Name, Role, Group) :-
    normalize_name(Name, U),
    normalize_name(Role, R),
    normalize_name(Group, G),
    attempt(remove_is_principal(U, R, G), Result),
    reply_result(Result).

rename_role_handler(Request, Name, Role) :-
    rename_handler(Request, Name, Role, modify_role_name).

remove_role_handler(_Request, Name, Role) :-
    normalize_name(Name, U),
    normalize_name(Role, R),
    attempt(remove_role(U, R), Result),
    reply_result(Result).

add_group_handler(Request, Name) :-
    normalize_name(Name, U),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, Group),
    (   Group == ''
    ->  reply_error('El nombre del grupo no puede estar vacío.')
    ;   attempt(define_group(U, Group), Result),
        reply_result(Result)
    ).

remove_group_handler(_Request, Name, Group) :-
    normalize_name(Name, U),
    normalize_name(Group, G),
    attempt(remove_group(U, G), Result),
    reply_result(Result).

rename_group_handler(Request, Name, Group) :-
    rename_handler(Request, Name, Group, modify_group_name).

add_relationship_type_handler(Request, Name) :-
    normalize_name(Name, U),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, Type),
    (   Type == ''
    ->  reply_error('El nombre del tipo de relación no puede estar vacío.')
    ;   attempt(define_relationship(U, Type), Result),
        reply_result(Result)
    ).

remove_relationship_type_handler(_Request, Name, Type) :-
    normalize_name(Name, U),
    normalize_name(Type, T),
    attempt(remove_relationship_type(U, T), Result),
    reply_result(Result).

rename_relationship_type_handler(Request, Name, Type) :-
    rename_handler(Request, Name, Type, modify_relationship_type_name).

add_character_handler(Request, Name) :-
    normalize_name(Name, U),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, Character),
    (   Character == ''
    ->  reply_error('El nombre del personaje no puede estar vacío.')
    ;   attempt(add_character(U, Character), Result),
        (   Result == ok
        ->  reply_json_dict(_{ok: true, name: Character})
        ;   reply_result(Result)
        )
    ).

remove_character_handler(_Request, Name, Character) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    attempt(remove_character(U, C), Result),
    reply_result(Result).

rename_character_handler(Request, Name, Character) :-
    rename_handler(Request, Name, Character, modify_character_name).

assign_group_handler(Request, Name, Character) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, Group),
    attempt(assign_group(U, C, Group), Result),
    reply_result(Result).

unassign_group_handler(_Request, Name, Character, Group) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    normalize_name(Group, G),
    attempt(remove_belongs_to(U, C, G), Result),
    reply_result(Result).

assign_role_handler(Request, Name, Character) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, Role),
    attempt(assign_role(U, C, Role), Result),
    reply_result(Result).

unassign_role_handler(_Request, Name, Character, Role) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    normalize_name(Role, R),
    attempt(remove_has_role(U, C, R), Result),
    reply_result(Result).

add_property_value_handler(Request, Name, Character) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    http_read_json_dict(Request, Body),
    body_atom(Body, name, Property),
    (   get_dict(value, Body, RawValue)
    ->  true
    ;   RawValue = ''
    ),
    add_property_value_op(U, C, Property, RawValue, Result),
    reply_result(Result).

add_property_value_op(U, C, Property, RawValue, Result) :-
    (   Property == ''
    ->  Result = error('Debes indicar una propiedad.')
    ;   def_property(U, Property, Type)
    ->  (   value_for_type(Type, RawValue, Value)
        ->  attempt(add_property_value(U, C, Property, Value), Result)
        ;   Result = error('El valor no corresponde al tipo de la propiedad.')
        )
    ;   Result = error('La propiedad no está definida.')
    ).

remove_property_values_handler(_Request, Name, Character, Property) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    normalize_name(Property, P),
    attempt(remove_property_values(U, C, P), Result),
    reply_result(Result).

remove_property_value_handler(_Request, Name, Character, Property, RawValue) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    normalize_name(Property, P),
    (   def_property(U, P, Type)
    ->  (   value_for_type(Type, RawValue, Value)
        ->  attempt(remove_property_value(U, C, P, Value), Result),
            reply_result(Result)
        ;   reply_error('El valor no corresponde al tipo de la propiedad.')
        )
    ;   reply_error('La propiedad no está definida.')
    ).

add_relationship_handler(Request, Name, Character) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    http_read_json_dict(Request, Body),
    body_atom(Body, type, Type),
    body_atom(Body, other, Other),
    attempt(register_relationship(U, Type, C, Other), Result),
    reply_result(Result).

remove_relationship_handler(_Request, Name, Character, Type, Other) :-
    normalize_name(Name, U),
    normalize_name(Character, C),
    normalize_name(Type, T),
    normalize_name(Other, O),
    attempt(remove_relationship(U, T, C, O), Result),
    reply_result(Result).

query_handler(Request, Name) :-
    normalize_name(Name, U),
    http_read_json_dict(Request, Body),
    body_atom(Body, type, Type),
    api_query(U, Type, Body, Result),
    (   Result = error(Message)
    ->  reply_error(Message)
    ;   reply_json_dict(Result)
    ).

% ---------------------------------------------------------------------------
% GUI compilada (opcional, tras `npm run build`)
% ---------------------------------------------------------------------------

serve_gui(Request) :-
    gui_dist(Dir),
    (   exists_directory(Dir)
    ->  request_path(Request, Path),
        (   Path == ''
        ->  Rel = 'index.html'
        ;   atom_concat('/', Rel0, Path)
        ->  Rel = Rel0
        ;   Rel = Path
        ),
        atomic_list_concat([Dir, '/', Rel], File),
        (   exists_file(File)
        ->  http_reply_file(File, [unsafe(true)], Request)
        ;   atomic_list_concat([Dir, '/index.html'], Index),
            http_reply_file(Index, [unsafe(true)], Request)
        )
    ;   reply_json_dict(
            _{error: "La GUI no está compilada. Ejecuta `npm run build` dentro de frontend/gui."},
            [status(404)]
        )
    ).

request_path(Request, Path) :-
    (   memberchk(path_info(Info), Request)
    ->  as_atom(Info, Path)
    ;   Path = ''
    ).

gui_dist(Dir) :-
    web_root(Root),
    atomic_list_concat([Root, '/frontend/gui/dist'], Dir).

% ---------------------------------------------------------------------------
% Rutas
% ---------------------------------------------------------------------------

:- http_handler(root(api/health), health, [method(get)]).

% Un solo punto de entrada con `prefix`: así un nombre de universo nunca se
% "come" los segmentos siguientes (p. ej. /schema/property).
:- http_handler(root(api/universes), universes_api, [prefix]).

universes_api(Request) :-
    memberchk(method(Method), Request),
    path_segments(Request, Info),
    (   Info = [Name, Action | _],
        Action \== load,
        normalize_name(Name, U),
        \+ universe(U)
    ->  reply_error('Ese universo no está cargado en memoria.')
    ;   api_route(Method, Info, Request)
    ).

path_segments(Request, Segments) :-
    (   memberchk(path_info(Info), Request)
    ->  as_atom(Info, Atom)
    ;   Atom = ''
    ),
    (   Atom == ''
    ->  Segments = []
    ;   atomic_list_concat(Parts0, '/', Atom),
        exclude(==(''), Parts0, Parts),
        maplist(uri_decode, Parts, Segments)
    ).

uri_decode(Part, Decoded) :-
    catch(uri_encoded(path, Value, Part), _, fail),
    !,
    Decoded = Value.
uri_decode(Part, Part).

api_route(get, [], Request) :- !, universes_handler(Request).
api_route(post, [], Request) :- !, create_universe_handler(Request).

api_route(get, [Name], Request) :- !, universe_state_handler(Request, Name).
api_route(delete, [Name], Request) :- !, delete_universe_handler(Request, Name).

api_route(post, [Name, load], Request) :- !, load_universe_handler(Request, Name).
api_route(post, [Name, activate], Request) :- !, activate_universe_handler(Request, Name).
api_route(post, [Name, save], Request) :- !, save_universe_handler(Request, Name).
api_route(get, [Name, state], Request) :- !, universe_state_handler(Request, Name).
api_route(post, [Name, query], Request) :- !, query_handler(Request, Name).

api_route(post, [Name, schema, property], Request) :- !, add_property_handler(Request, Name).
api_route(delete, [Name, schema, property, Property], Request) :-
    !,
    remove_property_handler(Request, Name, Property).
api_route(post, [Name, schema, property, Property, rename], Request) :-
    !,
    rename_property_handler(Request, Name, Property).

api_route(post, [Name, schema, role], Request) :- !, add_role_handler(Request, Name).
api_route(delete, [Name, schema, role, Role], Request) :- !, remove_role_handler(Request, Name, Role).
api_route(post, [Name, schema, role, Role, principal], Request) :-
    !,
    mark_principal_handler(Request, Name, Role).
api_route(delete, [Name, schema, role, Role, principal, Group], Request) :-
    !,
    unmark_principal_handler(Request, Name, Role, Group).
api_route(post, [Name, schema, role, Role, rename], Request) :-
    !,
    rename_role_handler(Request, Name, Role).

api_route(post, [Name, schema, group], Request) :- !, add_group_handler(Request, Name).
api_route(delete, [Name, schema, group, Group], Request) :-
    !,
    remove_group_handler(Request, Name, Group).
api_route(post, [Name, schema, group, Group, rename], Request) :-
    !,
    rename_group_handler(Request, Name, Group).

api_route(post, [Name, schema, relationship_type], Request) :-
    !,
    add_relationship_type_handler(Request, Name).
api_route(delete, [Name, schema, relationship_type, Type], Request) :-
    !,
    remove_relationship_type_handler(Request, Name, Type).
api_route(post, [Name, schema, relationship_type, Type, rename], Request) :-
    !,
    rename_relationship_type_handler(Request, Name, Type).

api_route(post, [Name, character], Request) :- !, add_character_handler(Request, Name).
api_route(delete, [Name, character, Character], Request) :-
    !,
    remove_character_handler(Request, Name, Character).
api_route(post, [Name, character, Character, rename], Request) :-
    !,
    rename_character_handler(Request, Name, Character).

api_route(post, [Name, character, Character, group], Request) :-
    !,
    assign_group_handler(Request, Name, Character).
api_route(delete, [Name, character, Character, group, Group], Request) :-
    !,
    unassign_group_handler(Request, Name, Character, Group).

api_route(post, [Name, character, Character, role], Request) :-
    !,
    assign_role_handler(Request, Name, Character).
api_route(delete, [Name, character, Character, role, Role], Request) :-
    !,
    unassign_role_handler(Request, Name, Character, Role).

api_route(post, [Name, character, Character, property], Request) :-
    !,
    add_property_value_handler(Request, Name, Character).
api_route(delete, [Name, character, Character, property, Property], Request) :-
    !,
    remove_property_values_handler(Request, Name, Character, Property).
api_route(delete, [Name, character, Character, property, Property, Value], Request) :-
    !,
    remove_property_value_handler(Request, Name, Character, Property, Value).

api_route(post, [Name, character, Character, relationship], Request) :-
    !,
    add_relationship_handler(Request, Name, Character).
api_route(delete, [Name, character, Character, relationship, Type, Other], Request) :-
    !,
    remove_relationship_handler(Request, Name, Character, Type, Other).

api_route(_, _, _) :-
    reply_json_dict(_{error: "Ruta no encontrada."}, [status(404)]).

:- http_handler(root(.), serve_gui, [prefix]).

% ---------------------------------------------------------------------------
% Arranque
% ---------------------------------------------------------------------------

start_server(Port) :-
    format("Madverse API escuchando en http://localhost:~w~n", [Port]),
    format("GUI compilada: http://localhost:~w/ (si existe frontend/gui/dist)~n", [Port]),
    http_server(http_dispatch, [port(Port)]).
