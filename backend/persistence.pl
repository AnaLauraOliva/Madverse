% Carpeta donde vive el proyecto

:- dynamic base_folder/1.

:- prolog_load_context(directory, Dir), 
   retractall(base_folder(_)), 
   assertz(base_folder(Dir)).

universe_file(U, Path) :- 
    base_folder(Base), 
    atomic_list_concat([Base, '/universes/', U, '.pl'], Path).

folder_exists :- 
    base_folder(Base), 
    atomic_list_concat([Base, '/universes'], Folder), 
    (   exists_directory(Folder)
    ->  true
    ;   make_directory(Folder)
    ).

% Guardar

save_universe(U) :- 
    folder_exists, 
    universe_file(U, Path), 
    setup_call_cleanup(
        open(Path, write, Flow,[encoding(utf8)]), 
        write_facts(Flow, U), 
        close(Flow)).

write_facts(Flow, U) :- 
    forall(universe_table(Name, Arity), 
           (    functor(Mold, Name, Arity), 
                arg(1, Mold, U), 
                forall(call(Mold), portray_clause(Flow, Mold))
           )).

% Cargar
forget_universe(U) :- 
    forall(universe_table(Name, Arity), 
           (    functor(Mold, Name, Arity), 
                arg(1, Mold, U), 
                retractall(Mold)
           )).

valid_fact(Term) :- 
    callable(Term), 
    ground(Term), 
    functor(Term, Name, Arity), 
    universe_table(Name, Arity).

read_facts(Flow) :- 
    read_term(Flow, Term, []), 
    (   Term == end_of_file 
    ->  true
    ;   (   valid_fact(Term)
        ->  assertz(Term)
        ;   true
        ),
        read_facts(Flow)
    ).

load_universe(U) :- 
    universe_file(U, Path), 
    exists_file(Path), 
    forget_universe(U), 
    setup_call_cleanup(
        open(Path, read, Flow, [encoding(utf8)]),
        read_facts(Flow), 
        close(Flow)).

% Universos en disco
universes_on_disk(List) :- 
    base_folder(Base), 
    atomic_list_concat([Base, '/universes'], Folder), 
    (   exists_directory(Folder)
    ->  directory_files(Folder, Files), 
        findall(Name, 
                ( member(F, Files), 
                  file_name_extension(Name, pl, F)),
                L), 
        sort(L, List)
    ;   List = []
    ).

% Borrar archivo de universo

delete_universe_file(U) :-
    universe_file(U, Path),
    (   exists_file(Path)
    ->  delete_file(Path)
    ;   true
    ).