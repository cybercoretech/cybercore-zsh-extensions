#!/usr/bin/env zsh

setopt NO_UNSET

ROOT="${0:A:h}"
source "$ROOT/../../lib/cze-core.zsh"

CZE_PATH="$ROOT/fixtures"
CZE_META=()
CZE_DEPS=()
CZE_CMD=()
CZE_CMD_OWNER=()
CZE_STATE=()

typeset -gi PASS=0 FAIL=0
typeset -ga RESULTS

test_pass() {
    (( PASS++ ))
    RESULTS+=("PASS: $1")
}

test_fail() {
    (( FAIL++ ))
    RESULTS+=("FAIL: $1")
}

test_assert() {
    local name="$1"
    shift

    if "$@"; then
        test_pass "$name"
    else
        test_fail "$name"
    fi
}

cze_find_extensions

# Test 1: discovery
test_assert "fixture discovery" \
    test -n "${CZE_DIR[cybercore.test-base]-}"

# Test 2: namespace mapping
if [[ "$(cze_namespace cybercore.test-base)" == \
    "cze_cybercore_test_base__" ]]; then
    test_pass "namespace mapping"
else
    test_fail "namespace mapping"
fi

# Test 3: dependency resolution / initialization
if cze_load cybercore.test-child; then
    test_pass "dependent extension loads"
else
    test_fail "dependent extension loads: $CZE_LOAD_ERROR"
fi

# Test 4: dependency activates before child
if [[ "${CZE_STATE[cybercore.test-base]-}" == "active" ]]; then
    test_pass "dependency activated"
else
    test_fail "dependency activated"
fi

# Test 5: command registry
if [[ "${CZE_CMD[test-base]-}" == \
    "cze_cybercore_test_base____command" ]]; then
    test_pass "base command registered"
else
    test_fail "base command registered"
fi

if [[ "${CZE_CMD[test-child]-}" == \
    "cze_cybercore_test_child____command" ]]; then
    test_pass "child command registered"
else
    test_fail "child command registered"
fi

# Test 6: registered command execution
if [[ "$("${CZE_CMD[test-base]}")" == "BASE_OK" ]]; then
    test_pass "base command executes"
else
    test_fail "base command executes"
fi

if [[ "$("${CZE_CMD[test-child]}")" == "CHILD_OK" ]]; then
    test_pass "child command executes"
else
    test_fail "child command executes"
fi

# Test 7: missing dependency rejection
CZE_LOAD_ERROR=""
if cze_load cybercore.test-missing; then
    test_fail "missing dependency rejected"
else
    if [[ "$CZE_LOAD_ERROR" == *"Missing dependency"* ]]; then
        test_pass "missing dependency rejected"
    else
        test_fail "missing dependency rejected (wrong error)"
    fi
fi

# Test 8: cycle rejection
CZE_LOAD_ERROR=""
if cze_load cybercore.test-cycle-a; then
    test_fail "dependency cycle rejected"
else
    if [[ "$CZE_LOAD_ERROR" == *"cycle"* ]]; then
        test_pass "dependency cycle rejected"
    else
        test_fail "dependency cycle rejected (wrong error)"
    fi
fi

# Test 9: failed activation rolls back command registration
CZE_LOAD_ERROR=""
if cze_load cybercore.test-fail; then
    test_fail "activation failure detected"
else
    test_pass "activation failure detected"
fi

if [[ -z "${CZE_CMD[test-fail]-}" ]]; then
    test_pass "failed activation command rollback"
else
    test_fail "failed activation command rollback"
fi

# Test 10: cleanup after activation failure
if [[ "${CZE_FAIL_CLEANED-}" == "1" ]]; then
    test_pass "failed activation cleanup"
else
    test_fail "failed activation cleanup"
fi

# Test 11: duplicate command rejection
CZE_CURRENT="cybercore.test-base"
if cze_register_command "test-base" \
    "cze_cybercore_test_base____command" "Duplicate"; then
    test_fail "duplicate command rejected"
else
    test_pass "duplicate command rejected"
fi
CZE_CURRENT=""

# Test 12: ownership enforcement
CZE_CURRENT="cybercore.test-child"
if cze_register_command "ownership-test" \
    "cze_cybercore_test_base____command" "Wrong owner"; then
    test_fail "namespace ownership enforced"
else
    test_pass "namespace ownership enforced"
fi
CZE_CURRENT=""

# Test 13: deactivation
if cze_deactivate cybercore.test-child; then
    test_pass "child deactivation"
else
    test_fail "child deactivation: $CZE_LOAD_ERROR"
fi

if [[ -z "${CZE_CMD[test-child]-}" ]]; then
    test_pass "deactivation unregisters command"
else
    test_fail "deactivation unregisters command"
fi

if [[ "${CZE_CHILD_CLEANED-}" == "1" ]]; then
    test_pass "deactivation cleanup"
else
    test_fail "deactivation cleanup"
fi

# Report
print
print "CyberCore API v1 Prototype Tests"
print "================================"

for result in "${RESULTS[@]}"; do
    print "$result"
done

print
print "================================"
print "Passed: $PASS"
print "Failed: $FAIL"
print "================================"

(( FAIL == 0 )) || exit 1
