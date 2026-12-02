read_text(Question, Text) :-
    format("~w: ", [Question]),
    flush_output,
    read_line_to_string(user_input, Line),
    (   Line == end_of_file
    ->  nl, halt
    ;   normalize_space(atom(Text), Line)
    ).

a_id(Text, Id) :-
    downcase_atom(Text, Lowercase),
    atomic_list_concat(Parts, ' ', Lowercase),
    atomic_list_concat(Parts, '_', Id).

read_id(Question, Id) :-
    read_text(Question, Text),
    (   Text == ''
    ->  warning('Entrada vacía; operación cancelada.'), fail
    ;   a_id(Text, Id)  
    ).

read_number(Question, N) :-
    read_text(Question, Text),
    (   atom_number(Text, N0), number(N0)
    ->  N = N0
    ;   warning('Eso no es un número.'), fail
    ).

read_option(Op) :-
    read_text('Elige una opción', Text),
    (   atom_number(Text, N)
    ->  Op = N
    ;   Op = -1
    ).

confirm(Question) :-
    format("~w (s/n)", [Question]),
    read_text('', Text),
    downcase_atom(Text, Lowercase),
    memberchk(Lowercase, [s, si, 'sí']).

read_type(Type) :-
    writeln('Tipo de valor: 1 = número (se puede sumar y rankear), 2 = texto'),
    read_option(Op),
    (   Op =:= 1 -> Type = number
    ;   Op =:= 2 -> Type = text
    ;   warning('Opción no válida.'), fail
    ).

read_value(number, V) :- read_number('Valor (número)', V).

read_value(text, V) :- read_id('Valor (texto)', V).

read_order(Order) :-
    read_text('Orden (asc o desc; vacío = desc)', Text),
    downcase_atom(Text, Lowercase),
    (   Lowercase == ''
    ->  Order = desc
    ;   memberchk(Lowercase, [asc, desc])
    ->  Order = Lowercase
    ;   warning('Orden no válido. Escribe asc o desc.'), fail
    ).

show_list(Title, List) :-
    (   List == []
    ->  format("~w: (ninguno)~n", [Title])
    ;   atomic_list_concat(List, ', ', Text),
        format("~w: ~w~n", [Title, Text])
    ).

show_num(N) :-
    (   integer(N)
    ->  format("~D", [N])
    ;   format("~w", [N])
    ).

print_ranking([], _).
print_ranking([V-P|Rest], I) :-
    format("    ~d. ~w: ", [I, P]),
    show_num(V),
    nl,
    I1 is I + 1,
    print_ranking(Rest, I1).

show_active :-
    (   active_universe(U)
    ->  format("Universo activo: ~w~n", [U])
    ;   writeln('Universo activo: (ninguno)')
    ).

assurance(Meta) :-
    catch((call(Meta) -> true; true),
          Error,
          print_message(error, Error)).

with_active(Meta) :-
    (   active_universe(U)
    ->  call(Meta, U)
    ;   warning('No hay universo activo. Crea o carga uno primero.')
    ).

start :- 
    writeln('Bienvenid@ a Madverse.'),
    main_menu.

main_menu :-
    nl,
    writeln('================ MENÚ PRINCIPAL ================'),
    show_active,
    writeln(' 1.  Crear un universo nuevo'),
    writeln(' 2.  Cargar un universo desde archivo'),
    writeln(' 3.  Guardar el universo activo en archivo'),
    writeln(' 4.  Cambiar de universo activo'),
    writeln(' 5.  Definir el esquema (propiedades, roles, grupos, relaciones)'),
    writeln(' 6.  Agregar o editar personajes'),
    writeln(' 7.  Hacer consultas'),
    writeln(' 8.  Ver el esquema del universo activo'),
    writeln(' 9.  Eliminar datos o elementos del esquema del universo activo.'),
    writeln(' 10. Eliminar un universo (memoria y/o archivo)'),
    writeln(' 11. Modificar el esquema'),
    writeln(' 0. Salir'),
    read_option(Op),
    (   Op =:= 0
    ->  writeln('¡Hasta luego!')
    ;   main_action(Op),
        main_menu
    ).

main_action(1) :- !, assurance(create_universe_menu).
main_action(2) :- !, assurance(load_universe_menu).
main_action(3) :- !, assurance(with_active(save_menu)).
main_action(4) :- !, assurance(change_active_menu).
main_action(5) :- !, assurance(with_active(schema_menu)).
main_action(6) :- !, assurance(with_active(characters_menu)).
main_action(7) :- !, assurance(with_active(queries_menu)).
main_action(8) :- !, assurance(with_active(show_schema)).
main_action(9) :- !, assurance(with_active(delete_menu)).
main_action(10):- !, assurance(delete_universe_menu).
main_action(11):- !, assurance(with_active(modify_menu)).
main_action(_) :- warning('Opción no válida').

create_universe_menu :-
    read_id('Nombre del universo', U),
    create_universe(U),
    activate(U),
    format("Universo '~w' creado y activado.~n", [U]).

load_universe_menu :- 
    universes_on_disk(List),
    show_list('Universos disponibles en disco', List),
    (   List == []
    ->  true
    ;   read_id('Nombre del universo a cargar', U),
        (   universe(U)
        ->  confirm('Ya está cargado; recargarlo descarta los cambios sin guardar. ¿Continuar?')
        ;   true
        ),
        (   load_universe(U)
        ->  activate(U),
            format("Universo '~w' cargado y activado. ~n", [U])
        ;   warning('No existe un archivo con ese nombre.')
        )
    ).
save_menu(U) :-
    save_universe(U),
    universe_file(U, Path),
    format("Universo '~w' guardado en ~w~n", [U, Path]).

change_active_menu :-
    findall(U, universe(U), List),
    show_list('Universos cargados', List),
    (   List == []
    ->  true
    ;   read_id('Universo que quieres activar', Selected),
        (   universe(Selected)
        ->  activate(Selected),
            format("Ahora el universo activo es '~w'.~n", [Selected])
        ;   warning('Ese universo no está cargado.')
        )
    ).

schema_menu(U) :- 
    nl, 
    format("--- ESQUEMA de '~w' ---~n", [U]),
    writeln(' 1. Definir una propiedad de personaje'),
    writeln(' 2. Definir un rol'),
    writeln(' 3. Definir un grupo'),
    writeln(' 4. Definir un tipo de relación'),
    writeln(' 5. Hacer principal un rol en un grupo'),
    writeln(' 0. Volver'),
    read_option(Op),
    (   Op =:= 0
    ->  true
    ;   schema_action(Op, U),
        schema_menu(U)
    ).

schema_action(1, U) :- !, assurance(def_property_menu(U)).
schema_action(2, U) :- !, assurance(def_role_menu(U)).
schema_action(3, U) :- !, assurance(def_group_menu(U)).
schema_action(4, U) :- !, assurance(def_relationship_menu(U)).
schema_action(5, U) :- !, assurance(define_mainity_menu(U)).
schema_action(_, _) :- warning('Opción no válida.').

def_property_menu(U):-
    read_id('Nombre de la propiedad', Name),
    read_type(Type),
    define_property(U, Name, Type),
    writeln('Propiedad definida.').

def_role_menu(U):-
    read_id('Nombre del rol', Role),
    define_role(U, Role),
    writeln('Rol definido.').

define_mainity_menu(U):-
    roles(U, Rs),
    show_list('Roles definidos', Rs),
    read_id('Nombre del rol', R),
    groups(U, Gs),
    show_list('Grupos definidos', Gs),
    read_id('Nombre del grupo', G),
    define_mainity(U, R, G),
    writeln('Rol marcado como principal en el grupo.').

def_group_menu(U) :-
    read_id('Nombre del grupo', Group),
    define_group(U, Group),
    writeln('Grupo definido.').

def_relationship_menu(U) :- 
    read_id('Tipo de relación', Type),
    define_relationship(U, Type),
    writeln('Tipo de relación definido.').

show_schema(U) :-
    nl,
    format("Esquema del universo '~w':~n", [U]),
    writeln('Propiedades:'),
    forall(def_property(U, N, T), format("  - ~w (~w)~n", [N, T])),
    writeln('Roles (* = principal):'),
    forall(def_role(U, R),
            (   groups_where_is_principal(U, R, List),
                List \== []
            ->  atomic_list_concat(List, ', ', Text),
                format("    * ~w [~w]~n", [R, Text])
            ;   format("    - ~w~n", [R])
            )),
    groups(U, Gs),
    show_list('Grupos', Gs),
    findall(T, def_relationship(U, T), Ts),
    show_list('Tipos de relación', Ts).
characters_menu(U) :-
    nl,
    format("--- PERSONAJES de '~w' ---~n", [U]),
    writeln(' 1.  Agregar un personaje'),
    writeln(' 2.  Asignar un personaje a un grupo'),
    writeln(' 3.  Asignar un rol a un personaje'),
    writeln(' 4.  Agregar un valor de propiedad a un personaje'),
    writeln(' 5.  Borrar los valores de una propiedad de un personaje'),
    writeln(' 6.  Registrar una relación o conflicto entre dos personajes'),
    writeln(' 7.  Eliminar un personaje'),
    writeln(' 8.  Renombrar personaje'),
    writeln(' 9.  Ver la ficha de un personaje'),
    writeln(' 10. Listar los personajes'),
    writeln(' 0. Volver'),
    read_option(Op),
    (   Op =:= 0
    ->  true
    ;   characters_action(Op, U),
        characters_menu(U)
    ).
characters_action(1, U) :- !, assurance(add_character_menu(U)).
characters_action(2, U) :- !, assurance(assign_group_menu(U)).
characters_action(3, U) :- !, assurance(assign_role_menu(U)).
characters_action(4, U) :- !, assurance(add_property_value_menu(U)).
characters_action(5, U) :- !, assurance(remove_property_values_menu(U)).
characters_action(6, U) :- !, assurance(register_relationship_menu(U)).
characters_action(7, U) :- !, assurance(remove_character_menu(U)).
characters_action(8, U) :- !, assurance(rename_character_menu(U)).
characters_action(9, U) :- !, assurance(sheet_menu(U)).
characters_action(10, U) :- !, assurance(list_menu(U)).
characters_action(_, _) :- warning('Opción no válida.').

rename_character_menu(U) :-
    list_menu(U),
    read_id('Personaje a renombrar', Old),
    require_character(U, Old),
    read_id('Nuevo nombre', New),
    modify_character_name(U, Old, New),
    format("Personaje renombrado: ~w -> ~w~n", [Old, New]).

add_character_menu(U) :-
    read_id('Nombre del personaje', C),
    add_character(U, C),
    writeln('Personaje agregado.').

assign_group_menu(U) :-
    groups(U, Gs),
    show_list('Grupos definidos', Gs),
    read_id('Personaje', C),
    read_id('Grupo', G),
    assign_group(U, C, G),
    writeln('Asignado.').

assign_role_menu(U) :-
    roles(U, Rs),
    show_list('Roles definidos', Rs),
    read_id('Personajes', C),
    read_id('Rol', R),
    assign_role(U, C, R),
    writeln('Rol asignado.').

add_property_value_menu(U) :-
    findall(N,def_property(U, N, _), Ns),
    show_list('Propiedades definidas', Ns),
    read_id('Personaje', C),
    read_id('Propiedad', Name),
    require_property(U, Name, Type),
    read_value(Type, Value),
    add_property_value(U, C, Name, Value),
    writeln('Valor agregado.').

remove_property_values_menu(U) :-
    read_id('Personaje', C),
    read_id('Propiedad cuyos valores se borrarán', Name),
    require_property(U, Name, _),
    remove_property_values(U, C, Name),
    writeln('Valores borrados.').

register_relationship_menu(U):-
    findall(T, def_relationship(U, T), Ts),
    show_list('Tipos de relación', Ts),
    read_id('Tipo de relación', Type),
    read_id('Primer personaje', A),
    read_id('Segundo personaje', B),
    register_relationship(U, Type, A, B),
    writeln('Relación registrada.').

remove_character_menu(U):-
    read_id('Personaje a eliminar', C),
    require_character(U, C),
    (   confirm('Se borrarán todos sus datos. ¿Segur@?')
    ->  remove_character(U, C),
        writeln('Personaje eliminado.')
    ;   writeln('Cancelado.')
    ).

sheet_menu(U) :-
    read_id('Personaje', C),
    require_character(U, C),
    format("~nFicha de ~w~n", [C]),
    forall(belongs_to(U, C, G), format("    Grupo: ~w~n", [G])),
    forall(has_role(U, C, R), format("    Rol: ~w~n", [R])),
    forall(property(U, C, N, V),
            (   format("    ~w: ", [N]), show_num(V), nl)),
    forall(related(U, T, C, O), format("    ~w con ~w~n", [T, O])).

list_menu(U) :- 
    characters(U, Cs),
    show_list('Personajes', Cs).

queries_menu(U) :-
    nl,
    format("--- CONSULTAS sobre '~w' ---~n", [U]),
    writeln(' 1. ¿Un personaje pertenece a un grupo?'),
    writeln(' 2. Total de una propiedad numérica de un grupo'),
    writeln(' 3. ¿Dos personajes comparten valor en una propiedad?'),
    writeln(' 4. ¿Están cubiertos los roles principales de un grupo?'),
    writeln(' 5. Ranking de personajes por una propiedad numérica'),
    writeln(' 6. Miembros de un grupo con cierto valor de una propiedad'),
    writeln(' 7. Relaciones entre dos grupos'),
    writeln(' 0. Volver'),
    read_option(Op),
    (   Op =:= 0
    ->  true
    ;   query_action(Op, U),
        queries_menu(U)
    ).

query_action(1, U) :- !, assurance(belongs_to_query(U)).
query_action(2, U) :- !, assurance(total_query(U)).
query_action(3, U) :- !, assurance(share_query(U)).
query_action(4, U) :- !, assurance(roles_query(U)).
query_action(5, U) :- !, assurance(ranking_query(U)).
query_action(6, U) :- !, assurance(count_query(U)).
query_action(7, U) :- !, assurance(relationship_query(U)).
query_action(_, _) :- warning('Opción no válida.').

belongs_to_query(U):-
    read_id('Personaje', C),
    require_character(U, C),
    read_id('Group', G), 
    require_group(U, G),
    (   belongs_to(U, C, G)
    ->  format("Sí: ~w pertenece a ~w.~n", [C, G])
    ;   format("No: ~w no pertenece a ~w.~n", [C, G])
    ).
total_query(U):-
    groups(U, Gs),
    show_list('Grupos definidos', Gs),
    read_id('Grupo', G),
    require_group(U, G), 
    read_id('Propiedad numérica', Prop),
    require_numeric(U, Prop),
    total_group(U, G, Prop, Total),
    format("Total de '~w' en '~w': ", [Prop, G]),
    show_num(Total),
    nl.

share_query(U):-
    read_id('Primer personaje', A),
    require_character(U, A),
    read_id('Segundo personaje', B),
    require_character(U, B),
    read_id('Property', Prop),
    require_property(U, Prop, _),
    (   A == B
    ->  warning('Son el mismo personaje.')
    ;   shared_values(U, A, B, Prop, Values),
        (   Values == []
        ->  format("No comparte ningún valor de '~w'.~n", [Prop])
        ;   show_list('Sí comparten', Values)
        )
    ).
roles_query(U):-
    groups(U, Gs),
    show_list('Grupos definidos', Gs),
    read_id('Grupo', G),
    require_group(U, G),
    principal_roles(U, G, Principals),
    (   Principals == []
    ->  writeln('Este grupo no tiene roles principales definidos.')
    ;   missing_roles(U, G, Missings),
        (   Missings == []
        ->  writeln('Sí: todos los roles principales están cubiertos.')
        ;   writeln('No: faltan roles principales.'),
            show_list('Roles sin cubrir', Missings)
        )
    ).
ranking_query(U):-
    read_id('Propiedad numérica para el ranking', Prop),
    require_numeric(U, Prop),
    read_order(Order),
    ranking(U, Prop, Order, List),
    (   List = []
    ->  writeln('Ningún personaje tiene valores en esa propiedad.')
    ;   print_ranking(List, 1)
    ).

count_query(U):-
    groups(U, Gs),
    show_list('Grupos definidos', Gs),
    read_id('Group', G),
    require_group(U, G),
    read_id('Propiedad', Prop),
    require_property(U, Prop, Type),
    read_value(Type, Value),
    members_with_value(U, G, Prop, Value, Members),
    length(Members, N),
    format("~d miembro(s) de '~w' con ~w = ~w.~n", [N, G, Prop, Value]),
    (   Members == []
    ->  true
    ;   show_list('Son', Members)
    ).

relationship_query(U):-
    findall(T, def_relationship(U, T), Ts),
    show_list('Tipos de relación', Ts),
    read_id('Tipo de relación', Type),
    require_relationship(U, Type),
    read_id('Primer grupo', G1),
    require_group(U, G1),
    read_id('Segundo grupo', G2),
    require_group(U, G2),
    relationships_between_groups(U, Type, G1, G2, Pairs),
    (   Pairs == []
    -> format("No hay relaciones '~w' entre ~w y ~w.~n", [Type, G1, G2])
    ;  forall(member(A-B, Pairs),
              format("  ~w (~w) -- ~w (~w)~n", [A, G1, B, G2]))
    ).

delete_menu(U):-
    nl,
    format("--- ELIMINAR en '~w' ---~n", [U]),
    writeln('1.  Quitar un personaje de un grupo'),
    writeln('2.  Quitar un rol a un personaje'),
    writeln('3.  Quitar un valor concreto de una propiedad de un personaje'),
    writeln('4.  Borrar todos los valores de una propiedad de un personaje'),
    writeln('5.  Eliminar una relación entre dos personajes'),
    writeln('6.  Eliminar un personaje completo'),
    writeln('7.  Eliminar una propiedad del esquema'),
    writeln('8.  Eliminar un rol del esquema'),
    writeln('9.  Eliminar un grupo del esquema'),
    writeln('10. Eliminar un tipo de relación del esquema'),
    writeln('11. Remover principalidad de un rol en un grupo'),
    writeln('0.  Volver'),
    read_option(Op),
    (   Op =:= 0
    -> true
    ;  delete_action(Op, U),
       delete_menu(U)
    ).

delete_action(1,U) :- !, assurance(remove_group_menu(U)).
delete_action(2,U) :- !, assurance(remove_role_menu(U)).
delete_action(3,U) :- !, assurance(remove_value_menu(U)).
delete_action(4,U) :- !, assurance(remove_property_values_menu(U)).
delete_action(5,U) :- !, assurance(delete_relationship_menu(U)).
delete_action(6,U) :- !, assurance(remove_character_menu(U)).
delete_action(7,U) :- !, assurance(delete_property_menu(U)).
delete_action(8,U) :- !, assurance(delete_role_menu(U)).
delete_action(9,U) :- !, assurance(delete_group_menu(U)).
delete_action(10,U) :- !, assurance(delete_relationship_type_menu(U)).
delete_action(11,U) :- !, assurance(remove_mainity_menu(U)).
delete_action(_,_) :- warning('Opción no válida.').

remove_group_menu(U) :- 
    read_id('Personaje', C),
    require_character(U, C),
    findall(X, belongs_to(U, C, X), Gs),
    show_list('Grupos de ese personaje', Gs),
    read_id('Grupo del que se le quitará', G),
    remove_belongs_to(U, C, G),
    writeln('Personaje quitado del grupo').

remove_mainity_menu(U):-
    read_id('Grupo', G),
    require_group(U, G),
    findall(X, is_principal(U, X, G), Rs),
    show_list('Roles principales del grupo', Rs),
    read_id('Rol que dejará de ser principal', R),
    remove_is_principal(U, R, G),
    writeln('Principalidad removida').

remove_role_menu(U):-
    read_id('Personaje', C),
    require_character(U, C),
    findall(X, has_role(U, C, X), Rs),
    show_list('Roles de ese personaje', Rs),
    read_id('Rol que se le quitará', R),
    remove_has_role(U, C, R),
    writeln('Rol quitado.').

remove_value_menu(U):-
    read_id('Personaje', C),
    require_character(U, C),
    read_id('Propiedad', Name),
    require_property(U, Name, Type),
    findall(X, property(U, C, Name, X), Vs),
    show_list('Valores actuales', Vs),
    read_value(Type, Value),
    remove_property_value(U, C, Name, Value),
    writeln('Valor quitado.').

delete_relationship_menu(U):-
    findall(T, def_relationship(U, T), Ts),
    show_list('Tipos de relación', Ts),
    read_id('Tipo de relación', Type),
    read_id('Primer personaje', A),
    read_id('Segundo personaje', B),
    remove_relationship(U, Type, A, B),
    writeln('Relación eliminada.').

delete_property_menu(U):-
    findall(N, def_property(U, N, _), Ns),
    show_list('Propiedades definidas', Ns),
    read_id('Propiedad a eliminar', Name),
    require_property(U, Name, _),
    aggregate_all(count, property(U, _, Name, _), Many),
    format(atom(Q),
            "Se borrarán la propiedad y ~d valor(es) registrados. ¿Segur@?",
            [Many]),
    (   confirm(Q)
    ->  remove_property(U, Name),
        writeln('Propiedad eliminada.')
    ;   writeln('Cancelado.')
    ).

delete_role_menu(U):-
    roles(U, Rs),
    show_list('Roles definidos', Rs),
    read_id('Rol a eliminar', R),
    require_role(U, R),
    aggregate_all(count, has_role(U, _, R), Many),
    format(atom(Q),
           "Se borrarán el rol y ~d asignación(es) a personajes. ¿Segur@?",
           [Many]),
    ( confirm(Q)
    -> remove_role(U, R),
       writeln('Rol eliminado.')
    ;  writeln('Cancelado.')
    ).

delete_group_menu(U):-
    groups(U, Gs),
    show_list('Grupos definidos', Gs),
    read_id('Grupo a eliminar', G),
    require_group(U, G),
    aggregate_all(count, belongs_to(U, _, G), Many),
    format(atom(Q),
           "Se borrarán el grupo y ~d pertenencia(s); los personajes se conservan. ¿Segur@?",
           [Many]),
    (  confirm(Q)
    -> remove_group(U, G),
       writeln('Grupo eliminado.')
    ;  writeln('Cancelado.')
    ).

delete_relationship_type_menu(U) :-
    findall(T, def_relationship(U, T), Ts),
    show_list('Tipos de relación', Ts),
    read_id('Tipo de relación a eliminar', Type),
    require_relationship(U, Type),
    aggregate_all(count, relationship(U, Type, _, _), Many),
    format(atom(Q),
           "Se borrarán el tipo y ~d relación(es) registradas. ¿Segur@?",
           [Many]),
    (  confirm(Q)
    -> remove_relationship_type(U, Type),
       writeln('Tipo de relación eliminado.')
    ;  writeln('Cancelado.')
    ).

delete_universe_menu :-
    universes_on_disk(Disk),
    findall(X, universe(X), Mem),
    append(Disk, Mem, All0),
    sort(All0, All),
    show_list('Universos (en memoria o en disco)', All),
    (   All == []
    ->  true
    ;   read_id('Universo a eliminar', U),
        (  memberchk(U, All)
        -> delete_universe_interactive(U, Disk)
        ;  warning('Ese universo no existe.')
        )
    ).

delete_universe_interactive(U, Disk) :-
    (   universe(U)
    ->  (  confirm('Se quitará de la memoria, con sus cambios sin guardar. ¿Continuar?')
        -> discard_universe(U),
           writeln('Universo descartado de la memoria.')
        ;  writeln('Cancelado'), fail)
    ; true
    ),
    (   memberchk(U, Disk)
    ->  (  confirm('Su archivo en disco se borrará para siempre. ¿Borrarlo?')
        -> delete_universe_file(U),
           writeln('Archivo borrado.')
        ;  writeln('El archivo se conserva; puedes cargarlo de nuevo.')
        )
    ;   true
    ).

modify_menu(U):-
    nl,
    format("--- MODIFICAR ESQUEMA de '~w' ---~n", [U]),
    writeln('1.  Renombrar una propiedad'),
    writeln('2.  Renombrar un rol'),
    writeln('3.  Renombrar un grupo'),
    writeln('4.  Renombrar un tipo de relación'),
    writeln('0.  Volver'),
    read_option(Op),
    (   Op =:= 0
    -> true
    ;  modify_action(Op, U),
       modify_menu(U)
    ).

modify_action(1, U) :- assurance(rename_property_menu(U)).
modify_action(2, U) :- assurance(rename_role_menu(U)).
modify_action(3, U) :- assurance(rename_group_menu(U)).
modify_action(4, U) :- assurance(rename_relationship_type_menu(U)).
modify_action(_, _):- warning('Opción no válida.').

rename_property_menu(U):-
    findall(N, def_property(U, N, _), Ns),
    show_list('Propiedades definidas', Ns),
    read_id('Propiedad a renombrar', Old),
    require_property(U, Old, _),
    read_id('Nuevo nombre', New),
    modify_property_name(U, Old, New),
    format("Propiedad renombrada: ~w -> ~w~n", [Old, New]).

rename_role_menu(U):-
    roles(U, Ns),
    show_list('Roles definidos', Ns),
    read_id('Rol a renombrar', Old),
    require_role(U, Old),
    read_id('Nuevo nombre', New),
    modify_role_name(U, Old, New),
    format("Rol renombrado: ~w -> ~w~n", [Old, New]).

rename_group_menu(U):-
    groups(U, Ns),
    show_list('Grupos definidos', Ns),
    read_id('Grupo a renombrar', Old),
    require_group(U, Old),
    read_id('Nuevo nombre', New),
    modify_group_name(U, Old, New),
    format("Grupo renombrado: ~w -> ~w~n", [Old, New]).

rename_relationship_type_menu(U):-
    findall(N, def_relationship(U, N), Ns),
    show_list('Tipos de relaciones definidos', Ns),
    read_id('Tipo de relación a renombrar', Old),
    require_relationship(U, Old),
    read_id('Nuevo nombre', New),
    modify_relationship_type_name(U, Old, New),
    format("Tipo de relación renombrado: ~w -> ~w~n", [Old, New]).