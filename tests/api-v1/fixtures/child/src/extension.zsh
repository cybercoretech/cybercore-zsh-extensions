cze_cybercore_test_child____initialize() {
    CZE_CHILD_INITIALIZED=1
    return 0
}

cze_cybercore_test_child____activate() {
    cze_register_command "test-child" \
        "cze_cybercore_test_child____command" \
        "Child test command"
}

cze_cybercore_test_child____command() {
    print -r -- "CHILD_OK"
}

cze_cybercore_test_child____cleanup() {
    CZE_CHILD_CLEANED=1
    return 0
}
