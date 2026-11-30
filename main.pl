:- encoding(utf8).

:- prolog_load_context(directory, Dir),
    asserta(user:file_search_path(backend, Dir/backend)),
    asserta(user:file_search_path(frontend, Dir/frontend)),
    asserta(user:file_search_path(tui, Dir/frontend/tui)).

:- consult(backend(motor)).
:- consult(backend(persistence)).
:- consult(backend(queries)).

:- consult(tui(menu)).