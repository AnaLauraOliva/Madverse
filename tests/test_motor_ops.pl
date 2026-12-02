% tests/test_motor_ops.pl

:- use_module(library(lists)).

m_ok(Nombre) :-
    format("  [OK]    ~w~n", [Nombre]).

m_fail(Nombre, Msg) :-
    format("  [FALLA] ~w: ~w~n", [Nombre, Msg]),
    fail.

m_expect(Test, Esperado, Obtenido) :-
    (   Esperado == Obtenido
    ->  m_ok(Test)
    ;   format("  [FALLA] ~w:~n           esperaba ~w~n           obtuve   ~w~n",
               [Test, Esperado, Obtenido]),
        fail
    ).

must_fail_ops(Goal) :-
    \+ call(Goal).

clean_all_ops :-
    retractall(universe(_)),
    retractall(active_universe(_)),
    retractall(def_property(_, _, _)),
    retractall(def_role(_, _)),
    retractall(def_group(_, _)),
    retractall(def_relationship(_, _)),
    retractall(character(_, _)),
    retractall(belongs_to(_, _, _)),
    retractall(has_role(_, _, _)),
    retractall(property(_, _, _, _)),
    retractall(relationship(_, _, _, _)),
    retractall(is_principal(_, _, _)).

setup_universe :-
    clean_all_ops,
    create_universe(test_uni),
    activate(test_uni),
    define_group(test_uni, g1),
    define_group(test_uni, g2),
    define_role(test_uni, cap),
    define_role(test_uni, sword),
    define_mainity(test_uni, cap, g1),
    define_property(test_uni, power, number),
    define_property(test_uni, fruit, text),
    define_relationship(test_uni, enemy),
    define_relationship(test_uni, ally),
    add_character(test_uni, alice),
    add_character(test_uni, bob),
    add_character(test_uni, carol).


verify_warning_prints :-
    with_output_to(string(S), warning('test message')),
    (   sub_string(S, _, _, _, "test message")
    ->  m_ok(warning_prints)
    ;   m_fail(warning_prints, 'no imprimió el mensaje')
    ).

verify_create_universe_ok :-
    (   universe(test_uni)
    ->  m_ok(create_universe_ok)
    ;   m_fail(create_universe_ok, 'universe(test_uni) no existe')
    ).

verify_create_universe_duplicate :-
    (   must_fail_ops(create_universe(test_uni))
    ->  m_ok(create_universe_duplicate)
    ;   m_fail(create_universe_duplicate, 'debería fallar con duplicado')
    ).

verify_activate_ok :-
    activate(test_uni),
    findall(U, active_universe(U), Us),
    m_expect(activate_single, [test_uni], Us).


verify_define_group_ok :-
    (   def_group(test_uni, g1)
    ->  m_ok(define_group_ok)
    ;   m_fail(define_group_ok, 'g1 no fue definido')
    ).

verify_define_group_duplicate :-
    (   must_fail_ops(define_group(test_uni, g1))
    ->  m_ok(define_group_duplicate)
    ;   m_fail(define_group_duplicate, 'debería fallar con duplicado')
    ).

verify_define_role_ok :-
    (   def_role(test_uni, cap)
    ->  m_ok(define_role_ok)
    ;   m_fail(define_role_ok, 'cap no fue definido')
    ).

verify_define_role_duplicate :-
    (   must_fail_ops(define_role(test_uni, cap))
    ->  m_ok(define_role_duplicate)
    ;   m_fail(define_role_duplicate, 'debería fallar con duplicado')
    ).

verify_define_mainity_ok :-
    (   is_principal(test_uni, cap, g1)
    ->  m_ok(define_mainity_ok)
    ;   m_fail(define_mainity_ok, 'cap no quedó como principal de g1')
    ).

verify_define_mainity_duplicate :-
    (   must_fail_ops(define_mainity(test_uni, cap, g1))
    ->  m_ok(define_mainity_duplicate)
    ;   m_fail(define_mainity_duplicate, 'debería fallar con duplicado')
    ).

verify_remove_mainity :-
    (   remove_is_principal(test_uni, cap, g1),
        \+ is_principal(test_uni, cap, g1)
    ->  m_ok(remove_mainity)
    ;   m_fail(remove_mainity, 'no se quitó la principalidad')
    ).

verify_define_property_ok :-
    (   def_property(test_uni, power, number)
    ->  m_ok(define_property_ok)
    ;   m_fail(define_property_ok, 'power no fue definido')
    ).

verify_define_property_duplicate :-
    (   must_fail_ops(define_property(test_uni, power, text))
    ->  m_ok(define_property_duplicate)
    ;   m_fail(define_property_duplicate, 'debería fallar con duplicado')
    ).

verify_define_relationship_ok :-
    (   def_relationship(test_uni, enemy)
    ->  m_ok(define_relationship_ok)
    ;   m_fail(define_relationship_ok, 'enemy no fue definido')
    ).

verify_define_relationship_duplicate :-
    (   must_fail_ops(define_relationship(test_uni, enemy))
    ->  m_ok(define_relationship_duplicate)
    ;   m_fail(define_relationship_duplicate, 'debería fallar con duplicado')
    ).

verify_add_character_ok :-
    (   character(test_uni, alice)
    ->  m_ok(add_character_ok)
    ;   m_fail(add_character_ok, 'alice no fue agregado')
    ).

verify_add_character_duplicate :-
    (   must_fail_ops(add_character(test_uni, alice))
    ->  m_ok(add_character_duplicate)
    ;   m_fail(add_character_duplicate, 'debería fallar con duplicado')
    ).

verify_assign_group_ok :-
    (   assign_group(test_uni, alice, g1),
        belongs_to(test_uni, alice, g1)
    ->  m_ok(assign_group_ok)
    ;   m_fail(assign_group_ok, 'no se asignó alice a g1')
    ).

verify_assign_group_duplicate :-
    (   must_fail_ops(assign_group(test_uni, alice, g1))
    ->  m_ok(assign_group_duplicate)
    ;   m_fail(assign_group_duplicate, 'debería fallar con duplicado')
    ).

verify_assign_group_missing_group :-
    (   must_fail_ops(assign_group(test_uni, alice, no_group))
    ->  m_ok(assign_group_missing_group)
    ;   m_fail(assign_group_missing_group, 'debería fallar con grupo inexistente')
    ).

verify_assign_group_missing_character :-
    (   must_fail_ops(assign_group(test_uni, no_char, g1))
    ->  m_ok(assign_group_missing_character)
    ;   m_fail(assign_group_missing_character, 'debería fallar con personaje inexistente')
    ).

verify_assign_role_ok :-
    (   assign_role(test_uni, bob, cap),
        has_role(test_uni, bob, cap)
    ->  m_ok(assign_role_ok)
    ;   m_fail(assign_role_ok, 'no se asignó cap a bob')
    ).

verify_assign_role_missing_role :-
    (   must_fail_ops(assign_role(test_uni, bob, no_role))
    ->  m_ok(assign_role_missing_role)
    ;   m_fail(assign_role_missing_role, 'debería fallar con rol inexistente')
    ).

verify_add_property_value_numeric_ok :-
    (   add_property_value(test_uni, alice, power, 100),
        property(test_uni, alice, power, 100)
    ->  m_ok(add_property_value_numeric_ok)
    ;   m_fail(add_property_value_numeric_ok, 'no se agregó power=100')
    ).

verify_add_property_value_numeric_wrong_type :-
    (   must_fail_ops(add_property_value(test_uni, alice, power, "texto"))
    ->  m_ok(add_property_value_numeric_wrong_type)
    ;   m_fail(add_property_value_numeric_wrong_type, 'debería fallar texto en numérica')
    ).

verify_add_property_value_text_ok :-
    (   add_property_value(test_uni, bob, fruit, paramecia),
        property(test_uni, bob, fruit, paramecia)
    ->  m_ok(add_property_value_text_ok)
    ;   m_fail(add_property_value_text_ok, 'no se agregó fruit=paramecia')
    ).

verify_add_property_value_text_wrong_type :-
    (   must_fail_ops(add_property_value(test_uni, bob, fruit, 42))
    ->  m_ok(add_property_value_text_wrong_type)
    ;   m_fail(add_property_value_text_wrong_type, 'debería fallar número en texto')
    ).

verify_add_property_value_duplicate :-
    (   must_fail_ops(add_property_value(test_uni, alice, power, 100))
    ->  m_ok(add_property_value_duplicate)
    ;   m_fail(add_property_value_duplicate, 'debería fallar con valor duplicado')
    ).

verify_add_property_value_undefined_property :-
    (   must_fail_ops(add_property_value(test_uni, alice, no_prop, 1))
    ->  m_ok(add_property_value_undefined_property)
    ;   m_fail(add_property_value_undefined_property, 'debería fallar con propiedad inexistente')
    ).

verify_remove_property_values :-
    add_property_value(test_uni, carol, power, 200),
    remove_property_values(test_uni, carol, power),
    (   \+ property(test_uni, carol, power, _)
    ->  m_ok(remove_property_values)
    ;   m_fail(remove_property_values, 'los valores no se borraron')
    ).

verify_register_relationship_ok :-
    (   register_relationship(test_uni, enemy, alice, bob),
        relationship(test_uni, enemy, alice, bob)
    ->  m_ok(register_relationship_ok)
    ;   m_fail(register_relationship_ok, 'no se registró la relación')
    ).

verify_register_relationship_self :-
    (   must_fail_ops(register_relationship(test_uni, enemy, alice, alice))
    ->  m_ok(register_relationship_self)
    ;   m_fail(register_relationship_self, 'debería fallar autorrelación')
    ).

verify_register_relationship_duplicate :-
    (   must_fail_ops(register_relationship(test_uni, enemy, alice, bob))
    ->  m_ok(register_relationship_duplicate)
    ;   m_fail(register_relationship_duplicate, 'debería fallar duplicado directo')
    ).

verify_register_relationship_duplicate_reverse :-
    (   must_fail_ops(register_relationship(test_uni, enemy, bob, alice))
    ->  m_ok(register_relationship_duplicate_reverse)
    ;   m_fail(register_relationship_duplicate_reverse, 'debería fallar duplicado reverso')
    ).

verify_register_relationship_undefined :-
    (   must_fail_ops(register_relationship(test_uni, no_rel, alice, bob))
    ->  m_ok(register_relationship_undefined)
    ;   m_fail(register_relationship_undefined, 'debería fallar tipo inexistente')
    ).


verify_mainity_multiple_groups :-
    setup_universe,
    define_mainity(test_uni, cap, g2),
    (   is_principal(test_uni, cap, g1),
        is_principal(test_uni, cap, g2)
    ->  m_ok(mainity_multiple_groups)
    ;   m_fail(mainity_multiple_groups, 'el rol no quedó principal en ambos grupos')
    ).

verify_modify_character_cascade :-
    setup_universe,
    assign_group(test_uni, alice, g1),
    assign_role(test_uni, alice, cap),
    add_property_value(test_uni, alice, power, 100),
    register_relationship(test_uni, enemy, alice, bob),
    modify_character_name(test_uni, alice, alicia),
    (   character(test_uni, alicia),
        \+ character(test_uni, alice),
        belongs_to(test_uni, alicia, g1),
        has_role(test_uni, alicia, cap),
        property(test_uni, alicia, power, 100),
        relationship(test_uni, enemy, alicia, bob),
        \+ belongs_to(test_uni, alice, _),
        \+ has_role(test_uni, alice, _),
        \+ property(test_uni, alice, _, _)
    ->  m_ok(modify_character_cascade)
    ;   m_fail(modify_character_cascade, 'no se renombró el personaje en cascada')
    ).

verify_modify_character_relationship_both_sides :-
    setup_universe,
    register_relationship(test_uni, enemy, alice, bob),
    register_relationship(test_uni, ally, bob, carol),
    modify_character_name(test_uni, bob, bobby),
    (   relationship(test_uni, enemy, alice, bobby),
        relationship(test_uni, ally, bobby, carol),
        \+ relationship(test_uni, _, _, bob),
        \+ relationship(test_uni, _, bob, _)
    ->  m_ok(modify_character_relationship_both_sides)
    ;   m_fail(modify_character_relationship_both_sides, 'las relaciones no se actualizaron en ambos lados')
    ).

verify_modify_character_duplicate :-
    setup_universe,
    (   must_fail_ops(modify_character_name(test_uni, alice, bob)),
        character(test_uni, alice)
    ->  m_ok(modify_character_duplicate)
    ;   m_fail(modify_character_duplicate, 'debería fallar al renombrar a uno existente')
    ).

verify_modify_property_cascade :-
    setup_universe,
    add_property_value(test_uni, alice, power, 100),
    modify_property_name(test_uni, power, fuerza),
    (   def_property(test_uni, fuerza, number),
        property(test_uni, alice, fuerza, 100),
        \+ def_property(test_uni, power, _),
        \+ property(test_uni, _, power, _)
    ->  m_ok(modify_property_cascade)
    ;   m_fail(modify_property_cascade, 'no se renombró la propiedad en cascada')
    ).

verify_modify_group_cascade :-
    setup_universe,
    assign_group(test_uni, alice, g1),
    modify_group_name(test_uni, g1, guild),
    (   def_group(test_uni, guild),
        belongs_to(test_uni, alice, guild),
        is_principal(test_uni, cap, guild),
        \+ def_group(test_uni, g1),
        \+ belongs_to(test_uni, _, g1),
        \+ is_principal(test_uni, _, g1)
    ->  m_ok(modify_group_cascade)
    ;   m_fail(modify_group_cascade, 'no se renombró el grupo en cascada')
    ).

verify_modify_role_cascade :-
    setup_universe,
    assign_role(test_uni, alice, cap),
    modify_role_name(test_uni, cap, capitan),
    (   def_role(test_uni, capitan),
        has_role(test_uni, alice, capitan),
        is_principal(test_uni, capitan, g1),
        \+ def_role(test_uni, cap),
        \+ has_role(test_uni, _, cap),
        \+ is_principal(test_uni, cap, _)
    ->  m_ok(modify_role_cascade)
    ;   m_fail(modify_role_cascade, 'no se renombró el rol en cascada')
    ).

verify_modify_relationship_type_cascade :-
    setup_universe,
    register_relationship(test_uni, enemy, alice, bob),
    modify_relationship_type_name(test_uni, enemy, rival),
    (   def_relationship(test_uni, rival),
        relationship(test_uni, rival, alice, bob),
        \+ def_relationship(test_uni, enemy),
        \+ relationship(test_uni, enemy, _, _)
    ->  m_ok(modify_relationship_type_cascade)
    ;   m_fail(modify_relationship_type_cascade, 'no se renombró el tipo de relación en cascada')
    ).

verify_remove_character_cascade :-
    % Preparar: alice con grupo, rol, propiedad y relación
    setup_universe,
    assign_group(test_uni, alice, g1),
    assign_role(test_uni, alice, cap),
    (   property(test_uni, alice, power, _)
    ->  true
    ;   add_property_value(test_uni, alice, power, 100)
    ),
    register_relationship(test_uni, enemy, alice, bob),
    % Borrar
    remove_character(test_uni, alice),
    % Verificar que TODO desapareció
    (   \+ character(test_uni, alice),
        \+ belongs_to(test_uni, alice, _),
        \+ has_role(test_uni, alice, _),
        \+ property(test_uni, alice, _, _),
        \+ relationship(test_uni, _, alice, _),
        \+ relationship(test_uni, _, _, alice)
    ->  m_ok(remove_character_cascade)
    ;   m_fail(remove_character_cascade, 'quedaron hechos huérfanos de alice')
    ).


run_motor_ops_tests :-
    format("~n=== Tests de motor.pl (Fase 4) ===~n~n", []),
    setup_universe,
    findall(Nombre,
            ( member(Nombre, [ verify_warning_prints,
                               verify_create_universe_ok,
                               verify_create_universe_duplicate,
                               verify_activate_ok,
                               verify_define_group_ok,
                               verify_define_group_duplicate,
                               verify_define_role_ok,
                               verify_define_role_duplicate,
                               verify_define_mainity_ok,
                               verify_define_mainity_duplicate,
                               verify_remove_mainity,
                               verify_define_property_ok,
                               verify_define_property_duplicate,
                               verify_define_relationship_ok,
                               verify_define_relationship_duplicate,
                               verify_add_character_ok,
                               verify_add_character_duplicate,
                               verify_assign_group_ok,
                               verify_assign_group_duplicate,
                               verify_assign_group_missing_group,
                               verify_assign_group_missing_character,
                               verify_assign_role_ok,
                               verify_assign_role_missing_role,
                               verify_add_property_value_numeric_ok,
                               verify_add_property_value_numeric_wrong_type,
                               verify_add_property_value_text_ok,
                               verify_add_property_value_text_wrong_type,
                               verify_add_property_value_duplicate,
                               verify_add_property_value_undefined_property,
                               verify_remove_property_values,
                               verify_register_relationship_ok,
                               verify_register_relationship_self,
                               verify_register_relationship_duplicate,
                               verify_register_relationship_duplicate_reverse,
                               verify_register_relationship_undefined,
                               verify_mainity_multiple_groups,
                               verify_modify_character_cascade,
                               verify_modify_character_relationship_both_sides,
                               verify_modify_character_duplicate,
                               verify_modify_property_cascade,
                               verify_modify_group_cascade,
                               verify_modify_role_cascade,
                               verify_modify_relationship_type_cascade,
                               verify_remove_character_cascade ]),
              call(Nombre) ),
            Pasados),
    length(Pasados, NPasados),
    (   NPasados =:= 44
    ->  format("~nResultado: ~w/44 tests pasaron.~n", [NPasados])
    ;   format("~nResultado: ~w/44 tests pasaron.~n", [NPasados]),
        fail
    ).