% tests/test_persistence.pl

:- use_module(library(lists)).
:- use_module(library(filesex)).   % para delete_file/1

p_ok(Nombre) :-
    format("  [OK]    ~w~n", [Nombre]).

p_fail(Nombre, Msg) :-
    format("  [FALLA] ~w: ~w~n", [Nombre, Msg]),
    fail.

p_expect(Test, Esperado, Obtenido) :-
    (   Esperado == Obtenido
    ->  p_ok(Test)
    ;   format("  [FALLA] ~w:~n           esperaba ~w~n           obtuve   ~w~n",
               [Test, Esperado, Obtenido]),
        fail
    ).

must_fail(Goal) :-
    \+ call(Goal).

clean_all :-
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

clean_file(U) :-
    universe_file(U, Ruta),
    (   exists_file(Ruta)
    ->  catch(delete_file(Ruta), _, true)
    ;   true
    ).


setup_persist_universe :-
    clean_all,
    clean_file(test_persist),
    create_universe(test_persist),
    activate(test_persist),
    define_group(test_persist, g1),
    define_group(test_persist, g2),
    define_role(test_persist, cap),
    define_role(test_persist, sword),
    define_mainity(test_persist, cap, g1),
    define_property(test_persist, power, number),
    define_property(test_persist, fruit, text),
    define_relationship(test_persist, enemy),
    define_relationship(test_persist, ally),
    add_character(test_persist, alice),
    add_character(test_persist, bob),
    add_character(test_persist, carol),
    assign_group(test_persist, alice, g1),
    assign_group(test_persist, bob, g1),
    assign_group(test_persist, bob, g2),
    assign_role(test_persist, alice, cap),
    assign_role(test_persist, bob, sword),
    add_property_value(test_persist, alice, power, 100),
    add_property_value(test_persist, bob, power, 200),
    add_property_value(test_persist, alice, fruit, paramecia),
    add_property_value(test_persist, bob, fruit, logia),
    register_relationship(test_persist, enemy, alice, bob),
    register_relationship(test_persist, ally, bob, carol).

verify_universe_file :-
    universe_file(test_persist, Ruta),
    (   sub_atom(Ruta, _, _, _, 'test_persist.pl')
    ->  p_ok(universe_file)
    ;   p_fail(universe_file, 'la ruta no contiene test_persist.pl')
    ).


verify_save_creates_file :-
    save_universe(test_persist),
    universe_file(test_persist, Ruta),
    (   exists_file(Ruta)
    ->  p_ok(save_creates_file)
    ;   p_fail(save_creates_file, 'el archivo no se creó')
    ).

verify_saved_file_readable :-
    universe_file(test_persist, Ruta),
    setup_call_cleanup(
        open(Ruta, read, Stream),
        (   read_term(Stream, T1, []),
            read_term(Stream, T2, [])
        ),
        close(Stream)
    ),
    (   T1 \== end_of_file, T2 \== end_of_file
    ->  p_ok(saved_file_readable)
    ;   p_fail(saved_file_readable, 'el archivo no tiene al menos 2 términos')
    ).

verify_saved_contains_universe :-
    universe_file(test_persist, Ruta),
    setup_call_cleanup(
        open(Ruta, read, Stream),
        read_all_terms(Stream, Terms),
        close(Stream)
    ),
    (   member(universe(test_persist), Terms)
    ->  p_ok(saved_contains_universe)
    ;   p_fail(saved_contains_universe, 'no contiene universe(test_persist)')
    ).

verify_saved_contains_character :-
    universe_file(test_persist, Ruta),
    setup_call_cleanup(
        open(Ruta, read, Stream),
        read_all_terms(Stream, Terms),
        close(Stream)
    ),
    (   member(character(test_persist, alice), Terms)
    ->  p_ok(saved_contains_character)
    ;   p_fail(saved_contains_character, 'no contiene character(test_persist, alice)')
    ).

verify_saved_contains_property :-
    universe_file(test_persist, Ruta),
    setup_call_cleanup(
        open(Ruta, read, Stream),
        read_all_terms(Stream, Terms),
        close(Stream)
    ),
    (   member(property(test_persist, alice, power, 100), Terms)
    ->  p_ok(saved_contains_property)
    ;   p_fail(saved_contains_property, 'no contiene property(test_persist, alice, power, 100)')
    ).

verify_saved_contains_relationship :-
    universe_file(test_persist, Ruta),
    setup_call_cleanup(
        open(Ruta, read, Stream),
        read_all_terms(Stream, Terms),
        close(Stream)
    ),
    (   member(relationship(test_persist, enemy, alice, bob), Terms)
    ->  p_ok(saved_contains_relationship)
    ;   p_fail(saved_contains_relationship, 'no contiene relationship(test_persist, enemy, alice, bob)')
    ).

% Helper: leer todos los términos de un stream
read_all_terms(Stream, Terms) :-
    read_term(Stream, T, []),
    (   T == end_of_file
    ->  Terms = []
    ;   Terms = [T|Rest],
        read_all_terms(Stream, Rest)
    ).

verify_load_roundtrip :-
    save_universe(test_persist),
    clean_all,
    load_universe(test_persist),
    (   universe(test_persist),
        character(test_persist, alice),
        character(test_persist, bob),
        character(test_persist, carol),
        belongs_to(test_persist, alice, g1),
        belongs_to(test_persist, bob, g2),
        has_role(test_persist, alice, cap),
        property(test_persist, alice, power, 100),
        property(test_persist, bob, fruit, logia),
        relationship(test_persist, enemy, alice, bob)
    ->  p_ok(load_roundtrip)
    ;   p_fail(load_roundtrip, 'faltan datos después de cargar')
    ).

verify_load_preserves_schema :-
    save_universe(test_persist),
    clean_all,
    load_universe(test_persist),
    (   def_group(test_persist, g1),
        def_role(test_persist, cap),
        is_principal(test_persist, cap, g1),
        def_property(test_persist, power, number),
        def_relationship(test_persist, enemy)
    ->  p_ok(load_preserves_schema)
    ;   p_fail(load_preserves_schema, 'el esquema no se preservó')
    ).

verify_load_missing_file :-
    clean_file(test_persist),
    (   must_fail(load_universe(test_persist))
    ->  p_ok(load_missing_file)
    ;   p_fail(load_missing_file, 'debería fallar con archivo inexistente')
    ).

verify_forget_universe :-
    setup_persist_universe,
    forget_universe(test_persist),
    (   \+ universe(test_persist),
        \+ character(test_persist, _),
        \+ belongs_to(test_persist, _, _),
        \+ property(test_persist, _, _, _),
        \+ relationship(test_persist, _, _, _),
        \+ is_principal(test_persist, _, _)
    ->  p_ok(forget_universe)
    ;   p_fail(forget_universe, 'quedaron hechos en memoria')
    ).
verify_forget_does_not_touch_other_universes :-
    setup_persist_universe,
    create_universe(other_uni),
    add_character(other_uni, x),
    forget_universe(test_persist),
    (   \+ universe(test_persist),
        universe(other_uni),
        character(other_uni, x)
    ->  p_ok(forget_does_not_touch_other_universes)
    ;   p_fail(forget_does_not_touch_other_universes, 'borró datos de otro universo')
    ).


verify_universes_on_disk :-
    setup_persist_universe,
    save_universe(test_persist),
    universes_on_disk(List),
    (   member(test_persist, List)
    ->  p_ok(universes_on_disk)
    ;   p_fail(universes_on_disk, 'test_persist no aparece en la lista')
    ).

verify_universes_on_disk_empty :-
    clean_file(test_persist),
    universes_on_disk(List),
    (   \+ member(test_persist, List)
    ->  p_ok(universes_on_disk_empty)
    ;   p_fail(universes_on_disk_empty, 'test_persist aparece sin archivo')
    ).


verify_multiple_universes :-
    clean_all,
    clean_file(uni_a),
    clean_file(uni_b),
    % Crear uni_a
    create_universe(uni_a),
    define_group(uni_a, ga),
    add_character(uni_a, pa),
    % Crear uni_b
    create_universe(uni_b),
    define_group(uni_b, gb),
    add_character(uni_b, pb),
    % Guardar ambos
    save_universe(uni_a),
    save_universe(uni_b),
    % Limpiar memoria
    clean_all,
    % Cargar ambos
    load_universe(uni_a),
    load_universe(uni_b),
    % Verificar que no se mezclan
    (   character(uni_a, pa),
        character(uni_b, pb),
        \+ character(uni_a, pb),
        \+ character(uni_b, pa)
    ->  p_ok(multiple_universes)
    ;   p_fail(multiple_universes, 'los universos se mezclaron')
    ),
    % Limpiar archivos
    clean_file(uni_a),
    clean_file(uni_b).


cleanup_test_files :-
    clean_file(test_persist),
    clean_file(uni_a),
    clean_file(uni_b).


run_persistence_tests :-
    format("~n=== Tests de persistence.pl (Fase 5) ===~n~n", []),
    setup_persist_universe,
    findall(Nombre,
            ( member(Nombre, [ verify_universe_file,
                               verify_save_creates_file,
                               verify_saved_file_readable,
                               verify_saved_contains_universe,
                               verify_saved_contains_character,
                               verify_saved_contains_property,
                               verify_saved_contains_relationship,
                               verify_load_roundtrip,
                               verify_load_preserves_schema,
                               verify_load_missing_file,
                               verify_forget_universe,
                               verify_forget_does_not_touch_other_universes,
                               verify_universes_on_disk,
                               verify_universes_on_disk_empty,
                               verify_multiple_universes ]),
              call(Nombre) ),
            Pasados),
    length(Pasados, NPasados),
    cleanup_test_files,
    (   NPasados =:= 15
    ->  format("~nResultado: ~w/15 tests pasaron.~n", [NPasados])
    ;   format("~nResultado: ~w/15 tests pasaron.~n", [NPasados]),
        fail
    ).