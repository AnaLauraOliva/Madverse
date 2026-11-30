:-[test_motor, test_universo_minimo, test_queries, test_motor_ops,test_persist].

run_all:- verify_dynamic_predicates,
    run_all_tests,
    run_query_tests,
    run_motor_ops_tests,
    run_persistence_tests.