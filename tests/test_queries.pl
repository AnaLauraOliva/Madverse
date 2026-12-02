% tests/test_queries.pl — verificación manual de queries.pl (sin plunit)

:- use_module(library(lists)).   % sum_list/2

q_ok(Nombre) :-
    format("  [OK]    ~w~n", [Nombre]).

q_fail_msg(Nombre, Mensaje) :-
    format("  [FALLA] ~w: ~w~n", [Nombre, Mensaje]),
    fail.

q_expect(Test, Esperado, Obtenido) :-
    (   Esperado == Obtenido
    ->  q_ok(Test)
    ;   format("  [FALLA] ~w:~n           esperaba ~w~n           obtuve   ~w~n",
               [Test, Esperado, Obtenido]),
        fail
    ).

load_test_data :-
    % Limpieza
    retractall(universe(one_piece)),
    retractall(def_group(one_piece, _)),
    retractall(def_property(one_piece, _, _)),
    retractall(def_role(one_piece, _)),
    retractall(def_relationship(one_piece, _)),
    retractall(character(one_piece, _)),
    retractall(belongs_to(one_piece, _, _)),
    retractall(has_role(one_piece, _, _)),
    retractall(property(one_piece, _, _, _)),
    retractall(relationship(one_piece, _, _, _)),
    retractall(is_principal(one_piece, _, _)),

    % Universo
    assertz(universe(one_piece)),

    % Esquema
    assertz(def_group(one_piece, sombrero_de_paja)),
    assertz(def_group(one_piece, marina)),
    assertz(def_property(one_piece, recompensa, numerica)),
    assertz(def_property(one_piece, tipo_fruta, texto)),
    assertz(def_role(one_piece, capitan)),
    assertz(def_role(one_piece, espadachin)),
    assertz(def_role(one_piece, cocinero)),
    assertz(def_relationship(one_piece, enemigo)),
    assertz(def_relationship(one_piece, aliado)),

    % Roles principales por grupo
    assertz(is_principal(one_piece, capitan, sombrero_de_paja)),
    assertz(is_principal(one_piece, espadachin, sombrero_de_paja)),
    assertz(is_principal(one_piece, cocinero, sombrero_de_paja)),
    assertz(is_principal(one_piece, capitan, marina)),

    % Personajes
    assertz(character(one_piece, luffy)),
    assertz(character(one_piece, zoro)),
    assertz(character(one_piece, sanji)),
    assertz(character(one_piece, smoker)),

    % Grupos
    assertz(belongs_to(one_piece, luffy,  sombrero_de_paja)),
    assertz(belongs_to(one_piece, zoro,   sombrero_de_paja)),
    assertz(belongs_to(one_piece, sanji,  sombrero_de_paja)),
    assertz(belongs_to(one_piece, smoker, marina)),

    % Roles
    assertz(has_role(one_piece, luffy, capitan)),
    assertz(has_role(one_piece, zoro,  espadachin)),
    assertz(has_role(one_piece, sanji, cocinero)),

    % Recompensas (numéricas)
    assertz(property(one_piece, luffy,  recompensa, 3000000000)),
    assertz(property(one_piece, zoro,   recompensa, 1111000000)),
    assertz(property(one_piece, sanji,  recompensa, 1032000000)),
    assertz(property(one_piece, smoker, recompensa, 500000000)),

    % Frutas (texto)
    assertz(property(one_piece, luffy,  tipo_fruta, paramecia)),
    assertz(property(one_piece, zoro,   tipo_fruta, ninguna)),
    assertz(property(one_piece, sanji,  tipo_fruta, ninguna)),
    assertz(property(one_piece, smoker, tipo_fruta, logia)),

    % Relaciones
    assertz(relationship(one_piece, enemigo, luffy, smoker)),
    assertz(relationship(one_piece, enemigo, zoro,  smoker)),
    assertz(relationship(one_piece, aliado,  luffy, zoro)).

verify_characters :-
    characters(one_piece, L),
    q_expect(characters, [luffy, sanji, smoker, zoro], L).

verify_groups :-
    groups(one_piece, L),
    q_expect(groups, [marina, sombrero_de_paja], L).

verify_roles :-
    roles(one_piece, L),
    q_expect(roles, [capitan, cocinero, espadachin], L).

verify_members :-
    members(one_piece, sombrero_de_paja, L),
    q_expect(members_sombrero, [luffy, sanji, zoro], L).

verify_members_empty :-
    members(one_piece, grupo_inexistente, L),
    q_expect(members_empty, [], L).

verify_total_group :-
    total_group(one_piece, sombrero_de_paja, recompensa, T),
    q_expect(total_group_sombrero, 5143000000, T).

verify_total_empty_group :-
    total_group(one_piece, grupo_inexistente, recompensa, T),
    q_expect(total_group_empty, 0, T).

verify_shared_values_true :-
    shared_values(one_piece, zoro, sanji, tipo_fruta, L),
    q_expect(shared_values_zoro_sanji_ninguna, [ninguna], L).

verify_shared_values_false :-
    shared_values(one_piece, luffy, zoro, tipo_fruta, L),
    q_expect(shared_values_luffy_zoro_diferentes, [], L).

verify_shared_values_self :-
    shared_values(one_piece, luffy, luffy, tipo_fruta, L),
    q_expect(shared_values_mismo_personaje, [paramecia], L).


verify_role_covered :-
    (   role_covered(one_piece, sombrero_de_paja, capitan)
    ->  q_ok(role_covered_capitan_sombrero)
    ;   q_fail_msg(role_covered_capitan_sombrero, 'debería ser true')
    ).

verify_role_not_covered :-
    (   \+ role_covered(one_piece, marina, capitan)
    ->  q_ok(role_not_covered_capitan_marina)
    ;   q_fail_msg(role_not_covered_capitan_marina, 'debería ser false')
    ).

verify_missing_roles_all :-
    missing_roles(one_piece, marina, M),
    q_expect(missing_roles_marina, [capitan], M).

verify_missing_roles_none :-
    missing_roles(one_piece, sombrero_de_paja, M),
    q_expect(missing_roles_sombrero, [], M).

verify_principal_roles_group :-
    principal_roles(one_piece, sombrero_de_paja, R),
    q_expect(principal_roles_sombrero, [capitan, cocinero, espadachin], R).

verify_groups_where_principal :-
    groups_where_is_principal(one_piece, capitan, Gs),
    q_expect(groups_where_capitan, [marina, sombrero_de_paja], Gs).

verify_ranking_desc :-
    ranking(one_piece, recompensa, R),
    q_expect(ranking_desc,
             [3000000000-luffy, 1111000000-zoro,
              1032000000-sanji, 500000000-smoker],
             R).

verify_ranking_asc :-
    ranking(one_piece, recompensa, asc, R),
    q_expect(ranking_asc,
             [500000000-smoker, 1032000000-sanji,
              1111000000-zoro, 3000000000-luffy],
             R).

verify_members_with_value :-
    members_with_value(one_piece, sombrero_de_paja, tipo_fruta, ninguna, M),
    msort(M, Ms),   % msort: ordena sin quitar duplicados
    q_expect(members_with_value_ninguna, [sanji, zoro], Ms).

verify_members_with_value_empty :-
    members_with_value(one_piece, marina, tipo_fruta, ninguna, M),
    q_expect(members_with_value_marina, [], M).

verify_related_direct :-
    (   related(one_piece, enemigo, luffy, smoker)
    ->  q_ok(related_enemigo_luffy_smoker)
    ;   q_fail_msg(related_enemigo_luffy_smoker, 'debería ser true')
    ).

verify_related_symmetric :-
    (   related(one_piece, enemigo, smoker, luffy)
    ->  q_ok(related_enemigo_smoker_luffy)
    ;   q_fail_msg(related_enemigo_smoker_luffy,
                   'debería ser true (simétrica)')
    ).

verify_related_false :-
    (   \+ related(one_piece, enemigo, zoro, sanji)
    ->  q_ok(related_no_zoro_sanji)
    ;   q_fail_msg(related_no_zoro_sanji, 'debería ser false')
    ).

verify_conflicts_between_groups :-
    relationships_between_groups(one_piece, enemigo, sombrero_de_paja, marina, P),
    msort(P, Ps),
    q_expect(conflicts_sombrero_marina,
             [luffy-smoker, zoro-smoker],
             Ps).

run_query_tests :-
    format("~n=== Tests de queries.pl ===~n~n", []),
    load_test_data,
    findall(Nombre,
            ( member(Nombre, [ verify_characters,
                               verify_groups,
                               verify_roles,
                               verify_members,
                               verify_members_empty,
                               verify_total_group,
                               verify_total_empty_group,
                               verify_shared_values_true,
                               verify_shared_values_false,
                               verify_shared_values_self,
                               verify_role_covered,
                               verify_role_not_covered,
                               verify_missing_roles_all,
                               verify_missing_roles_none,
                               verify_principal_roles_group,
                               verify_groups_where_principal,
                               verify_ranking_desc,
                               verify_ranking_asc,
                               verify_members_with_value,
                               verify_members_with_value_empty,
                               verify_related_direct,
                               verify_related_symmetric,
                               verify_related_false,
                               verify_conflicts_between_groups ]),
              call(Nombre) ),
            Pasados),
    length(Pasados, NPasados),
    (   NPasados =:= 24
    ->  format("~nResultado: ~w/24 tests pasaron.~n", [NPasados])
    ;   format("~nResultado: ~w/24 tests pasaron.~n", [NPasados]),
        fail
    ).