% tests/test_motor.pl — verificación manual sin plunit

ok(Nombre) :-
    format("  [OK]    ~w~n", [Nombre]).

fail_msg(Nombre, Mensaje) :-
    format("  [FALLA] ~w: ~w~n", [Nombre, Mensaje]),
    fail.

cargar_datos_prueba :-
    assertz(universe(one_piece)),
    assertz(def_group(one_piece, sombrero_de_paja)),
    assertz(def_property(one_piece, recompensa, numerica)),
    assertz(def_role(one_piece, capitan, true)),
    assertz(def_role(one_piece, espadachin, true)),
    assertz(character(one_piece, luffy)),
    assertz(character(one_piece, zoro)),
    assertz(belongs_to(one_piece, luffy, sombrero_de_paja)),
    assertz(belongs_to(one_piece, zoro, sombrero_de_paja)),
    assertz(has_role(one_piece, luffy, capitan)),
    assertz(has_role(one_piece, zoro, espadachin)),
    assertz(property(one_piece, luffy, recompensa, 3000000000)),
    assertz(property(one_piece, zoro, recompensa, 1111000000)).

limpiar :- 
    retractall(universe(one_piece)),
    retractall(def_group(one_piece, _)),
    retractall(def_property(one_piece, _, _)),
    retractall(def_role(one_piece, _)),
    retractall(character(one_piece, _)),
    retractall(belongs_to(one_piece, _, _)),
    retractall(has_role(one_piece, _, _)),
    retractall(property(one_piece, _, _, _)).
    
verify_universe_exists :-
    (   universe(one_piece)
    ->  ok(universe_exists)
    ;   fail_msg(universe_exists, 'universe(one_piece) no existe')
    ).

verify_two_characters :-
    findall(P, character(one_piece, P), Ps0),
    sort(Ps0, Ps),
    (   Ps == [luffy, zoro]
    ->  ok(two_characters)
    ;   format("  [FALLA] two_characters: esperaba [luffy,zoro], obtuve ~w~n", [Ps]),
        fail
    ).

verify_both_in_group :-
    findall(P, belongs_to(one_piece, P, sombrero_de_paja), Ps0),
    sort(Ps0, Ps),
    (   Ps == [luffy, zoro]
    ->  ok(both_in_group)
    ;   format("  [FALLA] both_in_group: esperaba [luffy,zoro], obtuve ~w~n", [Ps]),
        fail
    ).

verify_roles_assigned :-
    findall(P-R, has_role(one_piece, P, R), PRs0),
    sort(PRs0, PRs),
    (   PRs == [luffy-capitan, zoro-espadachin]
    ->  ok(roles_assigned)
    ;   format("  [FALLA] roles_assigned: esperaba [luffy-capitan,zoro-espadachin], obtuve ~w~n", [PRs]),
        fail
    ).

verify_recompensas_sum :-
    findall(V, property(one_piece, _, recompensa, V), L),
    (   catch(sum_list(L, T), _, fail)
    ->  (   T =:= 4111000000
        ->  ok(recompensas_sum)
        ;   format("  [FALLA] recompensas_sum: esperaba 4111000000, obtuve ~w~n", [T]),
            fail
        )
    ;   fail_msg(recompensas_sum, 'sum_list falló (¿property con átomos en vez de números?)')
    ).

verify_zoro_recompensa :-
    (   property(one_piece, zoro, recompensa, 1111000000)
    ->  ok(zoro_recompensa)
    ;   fail_msg(zoro_recompensa, 'zoro no tiene recompensa 1111000000')
    ).

verify_luffy_recompensa :-
    (   property(one_piece, luffy, recompensa, 3000000000)
    ->  ok(luffy_recompensa)
    ;   fail_msg(luffy_recompensa, 'luffy no tiene recompensa 3000000000')
    ).

run_all_tests :-
    format("~n=== Tests de motor.pl ===~n~n", []),
    cargar_datos_prueba,
    findall(Nombre,
            ( member(Nombre, [verify_universe_exists,
                              verify_two_characters,
                              verify_both_in_group,
                              verify_roles_assigned,
                              verify_recompensas_sum,
                              verify_zoro_recompensa,
                              verify_luffy_recompensa]),
              call(Nombre) ),
            Pasados),
    length(Pasados, NPasados),
    (   NPasados =:= 7
    ->  format("~nResultado: ~w/7 tests pasaron.~n", [NPasados])
    ;   format("~nResultado: ~w/7 tests pasaron. Revisa los [FALLA] de arriba.~n", [NPasados]),
        fail
    ), limpiar.