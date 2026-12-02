% Agregar las listas básicas
characters(U, List) :- 
    findall(C, character(U, C), L), 
    sort(L, List).

groups(U, List) :- 
    findall(G, def_group(U,G), L), 
    sort(L,List).

roles(U, List) :- 
    findall(R, def_role(U, R), L), 
    sort(L,List).

groups_where_is_principal(U, R, List) :-
    findall(G, is_principal(U, R, G), L),
    sort(L, List).

members(U, G, Members) :-
    findall(M, belongs_to(U, M, G), L),
    sort(L, Members).

% Total de una propiedad numérica de un grupo

total_group(U, G, Prop, Total) :- 
    aggregate_all(sum(V), 
                  ( belongs_to(U, C, G), 
                    property(U, C, Prop, V), 
                    number(V)), 
                  Total).

% X y Y comparten el mismo valor

shared_values(U, C1, C2, Prop, Values):- 
    findall(V, 
            ( property(U, C1, Prop, V), 
              property(U, C2, Prop, V)), 
            L), 
    sort(L, Values).

% Roles principales cubiertos

principal_roles(U, G, Rs) :- 
    findall(R, is_principal(U, R, G), L), 
    sort(L, Rs).

role_covered(U, G, R) :- 
    belongs_to(U, P, G), 
    has_role(U, P, R), 
    !.

missing_roles(U, G, Missings) :- 
    principal_roles(U, G, Rs),
    findall(R, (member(R, Rs), \+ role_covered(U, G, R)), L), 
    sort(L, Missings).

% Ranking por propiedad numérica

ranking(U, Prop, Order, List) :- 
    findall(V-C, (property(U, C, Prop, V), number(V)), Pairs),
    (   Order == desc 
    ->  sort(0, @>=, Pairs, List)
    ;   Order == asc 
    ->  sort(0, @=<, Pairs, List)
    ).

ranking(U, Prop, List) :- ranking(U, Prop, desc, List).

% Miembros de un grupo con una propiedad determinada
members_with_value(U, G, Prop, Value, Members) :- 
    findall(C, 
            ( belongs_to(U, C, G), 
              property(U, C, Prop, Value)),
            L), 
    sort(L, Members).

% Relaciones entre grupos

related(U, Type, A, B) :- 
    relationship(U, Type, A, B).
related(U, Type, A, B) :- 
    relationship(U, Type, B, A).

relationships_between_groups(U, Type, G1, G2, Pairs) :- 
    findall(A-B, 
            ( belongs_to(U, A, G1), 
              belongs_to(U, B, G2), 
              related(U, Type, A, B)), L), 
    sort(L, Pairs).