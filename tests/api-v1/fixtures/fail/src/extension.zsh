cze_cybercore_test_fail____activate() {
    cze_register_command "test-fail" \
        "cze_cybercore_test_fail____command" \
        "Failure test command" || return 1

    return 1
}

cze_cybercore_test_fail____command() {
    print -r -- "FAIL_SHOULD_NOT_REGISTER"
}

cze_cybercore_test_fail____cleanup() {
    CZE_FAIL_CLEANED=1
}
