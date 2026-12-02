cze_cybercore_test_base____initialize() {
    CZE_BASE_INITIALIZED=1
    return 0
}

cze_cybercore_test_base____activate() {
    cze_register_command "test-base" \
        "cze_cybercore_test_base____command" \
        "Base test command"
}

cze_cybercore_test_base____command() {
    print -r -- "BASE_OK"
}

cze_cybercore_test_base____deactivate() {
    CZE_BASE_DEACTIVATED=1
    return 0
}

cze_cybercore_test_base____cleanup() {
    CZE_BASE_CLEANED=1
    return 0
}
