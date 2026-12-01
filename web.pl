:- encoding(utf8).

% Punto de entrada de la versión web: carga el motor y la API HTTP, y arranca
% el servidor.
%
%   swipl web.pl
%   MADVERSE_PORT=9000 swipl web.pl

:- prolog_load_context(directory, Dir),
   atomic_list_concat([Dir, '/main.pl'], MainFile),
   consult(MainFile),
   atomic_list_concat([Dir, '/backend/server.pl'], ServerFile),
   consult(ServerFile).

:- initialization(main, main).

main :-
    ensure_active_universe,
    server_port(Port),
    start_server(Port),
    wait_forever.

wait_forever :-
    thread_get_message(_).

ensure_active_universe :-
    (   active_universe(_)
    ->  true
    ;   universes_on_disk([First | _])
    ->  catch(load_universe(First), _, true),
        activate(First)
    ;   true
    ).

server_port(Port) :-
    (   getenv('MADVERSE_PORT', Text),
        atom_number(Text, Configured)
    ->  Port = Configured
    ;   Port = 8080
    ).
