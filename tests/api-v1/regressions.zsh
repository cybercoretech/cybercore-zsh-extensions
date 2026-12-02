#!/usr/bin/env zsh

setopt NO_UNSET

ROOT="${0:A:h}"
CORE="$ROOT/core/cze-core.zsh"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT

source "$CORE"

CZE_ROOT="$TMP"
CZE_META=()
CZE_DEPS=()
CZE_DIR=()
CZE_STATE=()
CZE_CMD=()
CZE_CMD_OWNER=()
CZE_CURRENT=""
CZE_LOAD_ERROR=""

typeset -g RB_INIT_CLEANED=0
typeset -g RB_INIT_CONTEXT=""
typeset -g RB_ACT_CLEANED=0
typeset -g RB_ACT_CONTEXT=""

typeset -gi PASS=0 FAIL=0

assert() {
    local description="$1"
    shift

    if "$@"; then
        (( PASS++ ))
        print "PASS: $description"
    else
        (( FAIL++ ))
        print "FAIL: $description"
    fi
}

make_fixture() {
    mkdir -p "$TMP/fixtures/$1"
}

# Dependency lifecycle guard fixtures.
make_fixture guardbase

cat > "$TMP/fixtures/guardbase/extension.conf" <<'EOF'
id=test.guardbase
name=Dependency Guard Base
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/guardbase/extension.zsh" <<'EOF'
cze_test_guardbase____command() { print GUARDBASE_OK; }

cze_test_guardbase____activate() {
    cze_register_command guard-base cze_test_guardbase____command
}
EOF

make_fixture guardchild

cat > "$TMP/fixtures/guardchild/extension.conf" <<'EOF'
id=test.guardchild
name=Dependency Guard Child
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=test.guardbase
EOF

cat > "$TMP/fixtures/guardchild/extension.zsh" <<'EOF'
cze_test_guardchild____command() { print GUARDCHILD_OK; }

cze_test_guardchild____activate() {
    cze_register_command guard-child cze_test_guardchild____command
}
EOF

# Initialization failure must roll back registered commands.
make_fixture initfail

cat > "$TMP/fixtures/initfail/extension.conf" <<'EOF'
id=test.initfail
name=Initialization Failure
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/initfail/extension.zsh" <<'EOF'
cze_test_initfail____command() { print INITFAIL_COMMAND; }

cze_test_initfail____initialize() {
    cze_register_command initfail cze_test_initfail____command
    return 1
}

cze_test_initfail____cleanup() {
    RB_INIT_CLEANED=1
    RB_INIT_CONTEXT="$CZE_CURRENT"
}
EOF

# Activation failure must also run cleanup in extension context.
make_fixture activatefail

cat > "$TMP/fixtures/activatefail/extension.conf" <<'EOF'
id=test.activatefail
name=Activation Failure
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/activatefail/extension.zsh" <<'EOF'
cze_test_activatefail____command() { print ACTIVATEFAIL_COMMAND; }

cze_test_activatefail____activate() {
    cze_register_command activatefail cze_test_activatefail____command
    return 1
}

cze_test_activatefail____cleanup() {
    RB_ACT_CLEANED=1
    RB_ACT_CONTEXT="$CZE_CURRENT"
}
EOF

# Rollback cleanup failures must preserve the original error.
make_fixture initrollbackfail

cat > "$TMP/fixtures/initrollbackfail/extension.conf" <<'EOF'
id=test.initrollbackfail
name=Initialization Rollback Cleanup Failure
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/initrollbackfail/extension.zsh" <<'EOF'
cze_test_initrollbackfail____command() { print INITROLLBACK_COMMAND; }

cze_test_initrollbackfail____initialize() {
    cze_register_command initrollbackfail cze_test_initrollbackfail____command
    return 1
}

cze_test_initrollbackfail____cleanup() {
    RB_INIT_ROLLBACK_CONTEXT="$CZE_CURRENT"
    return 1
}
EOF

make_fixture activaterollbackfail

cat > "$TMP/fixtures/activaterollbackfail/extension.conf" <<'EOF'
id=test.activaterollbackfail
name=Activation Rollback Cleanup Failure
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/activaterollbackfail/extension.zsh" <<'EOF'
cze_test_activaterollbackfail____command() { print ACTIVEROLLBACK_COMMAND; }

cze_test_activaterollbackfail____activate() {
    cze_register_command activaterollbackfail cze_test_activaterollbackfail____command
    return 1
}

cze_test_activaterollbackfail____cleanup() {
    RB_ACT_ROLLBACK_CONTEXT="$CZE_CURRENT"
    return 1
}
EOF

# Cleanup failure must leave the extension in failed state.
make_fixture cleanupfail

cat > "$TMP/fixtures/cleanupfail/extension.conf" <<'EOF'
id=test.cleanupfail
name=Cleanup Failure
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/cleanupfail/extension.zsh" <<'EOF'
cze_test_cleanupfail____command() { print CLEANUPFAIL_COMMAND; }

cze_test_cleanupfail____activate() {
    cze_register_command cleanupfail cze_test_cleanupfail____command
}

cze_test_cleanupfail____cleanup() {
    return 1
}
EOF

# A harmless filename containing two dots must be accepted.
make_fixture dots

cat > "$TMP/fixtures/dots/extension.conf" <<'EOF'
id=test.dots
name=Double Dot Filename
version=1.0.0
api_version=1
entrypoint=src..zsh
EOF

cat > "$TMP/fixtures/dots/src..zsh" <<'EOF'
cze_test_dots____command() { print DOTS_OK; }
EOF

# Actual traversal must still be rejected.
make_fixture traversal

cat > "$TMP/fixtures/traversal/extension.conf" <<'EOF'
id=test.traversal
name=Traversal
version=1.0.0
api_version=1
entrypoint=../outside.zsh
EOF

cat > "$TMP/fixtures/outside.zsh" <<'EOF'
cze_test_traversal____command() { print TRAVERSAL_EXECUTED; }
EOF

# Parent fixture used to verify nested dependency rollback propagation.
mkdir -p "$TMP/fixtures/rollbackparent"

cat > "$TMP/fixtures/rollbackparent/extension.conf" <<'EOF'
id=test.initrollbackparent
name=Initialization Rollback Parent
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=test.initrollbackfail
EOF

: > "$TMP/fixtures/rollbackparent/extension.zsh"

cze_find_extensions

print "\nCyberCore API v1 Regression Tests"
print "================================="

# 1. Initialization rollback
cze_load test.initfail >/dev/null 2>&1
INIT_STATUS=$?

assert "initialization failure is rejected" test "$INIT_STATUS" -ne 0
assert "initialization failure sets failed state" \
    test "${CZE_STATE[test.initfail]-}" = failed
assert "initialization failure unregisters owned command" \
    test -z "${CZE_CMD[initfail]-}"
assert "initialization rollback invokes cleanup" \
    test "$RB_INIT_CLEANED" -eq 1
assert "initialization rollback preserves extension context" \
    test "$RB_INIT_CONTEXT" = test.initfail

# 2. Activation rollback
cze_load test.activatefail >/dev/null 2>&1
ACTIVATE_STATUS=$?

assert "activation failure is rejected" test "$ACTIVATE_STATUS" -ne 0
assert "activation failure sets failed state" \
    test "${CZE_STATE[test.activatefail]-}" = failed
assert "activation failure unregisters owned command" \
    test -z "${CZE_CMD[activatefail]-}"
assert "activation rollback invokes cleanup" \
    test "$RB_ACT_CLEANED" -eq 1
assert "activation rollback preserves extension context" \
    test "$RB_ACT_CONTEXT" = test.activatefail

# 3. Rollback cleanup failures
cze_load test.initrollbackfail >/dev/null 2>&1
INIT_ROLLBACK_STATUS=$?

assert "initialization rollback cleanup failure is reported" \
    test "$INIT_ROLLBACK_STATUS" -ne 0
assert "initialization rollback preserves primary error" \
    test "$CZE_LOAD_ERROR" = "Initialization failed: test.initrollbackfail"
assert "initialization rollback records cleanup failure" \
    test "${CZE_ROLLBACK_ERROR-}" = "Cleanup failed: test.initrollbackfail"
assert "initialization rollback cleanup retains extension context" \
    test "$RB_INIT_ROLLBACK_CONTEXT" = test.initrollbackfail
assert "initialization rollback cleanup failure unregisters command" \
    test -z "${CZE_CMD[initrollbackfail]-}"

cze_load test.activaterollbackfail >/dev/null 2>&1
ACTIVATE_ROLLBACK_STATUS=$?

assert "activation rollback cleanup failure is reported" \
    test "$ACTIVATE_ROLLBACK_STATUS" -ne 0
assert "activation rollback preserves primary error" \
    test "$CZE_LOAD_ERROR" = "Activation failed: test.activaterollbackfail"
assert "activation rollback records cleanup failure" \
    test "${CZE_ROLLBACK_ERROR-}" = "Cleanup failed: test.activaterollbackfail"
assert "activation rollback cleanup retains extension context" \
    test "$RB_ACT_ROLLBACK_CONTEXT" = test.activaterollbackfail
assert "activation rollback cleanup failure unregisters command" \
    test -z "${CZE_CMD[activaterollbackfail]-}"

# 4. Cleanup failure state
cze_load test.cleanupfail >/dev/null 2>&1
LOAD_STATUS=$?

assert "cleanup fixture loads successfully" test "$LOAD_STATUS" -eq 0

cze_deactivate test.cleanupfail >/dev/null 2>&1
DEACTIVATE_STATUS=$?

assert "cleanup failure is reported" test "$DEACTIVATE_STATUS" -ne 0
assert "cleanup failure sets failed state" \
    test "${CZE_STATE[test.cleanupfail]-}" = failed
assert "cleanup failure leaves command unregistered" \
    test -z "${CZE_CMD[cleanupfail]-}"

# 5. Nested dependency rollback propagation
cze_load test.initrollbackparent >/dev/null 2>&1
PARENT_ROLLBACK_STATUS=$?

assert "parent load fails when required dependency rollback fails" \
    test "$PARENT_ROLLBACK_STATUS" -ne 0
assert "nested dependency rollback error survives parent load" \
    test "${CZE_ROLLBACK_ERROR-}" = "Cleanup failed: test.initrollbackfail"
assert "nested dependency primary error is preserved" \
    test "$CZE_LOAD_ERROR" = "Initialization failed: test.initrollbackfail"

# 6. A new successful top-level load clears stale rollback errors.
cze_load test.dots >/dev/null 2>&1
DOTS_STATUS=$?

assert "harmless double-dot filename is accepted" test "$DOTS_STATUS" -eq 0
assert "successful top-level load clears previous rollback error" \
    test -z "${CZE_ROLLBACK_ERROR-}"

cze_load test.traversal >/dev/null 2>&1
TRAVERSAL_STATUS=$?

assert "parent-directory traversal is rejected" test "$TRAVERSAL_STATUS" -ne 0

# 7. Dependency deactivation guard.
cze_load test.guardchild >/dev/null 2>&1
GUARD_LOAD_STATUS=$?

assert "dependent fixture loads successfully" test "$GUARD_LOAD_STATUS" -eq 0
assert "dependency is active after dependent load" \
    test "${CZE_STATE[test.guardbase]-}" = active
assert "dependent is active after load" \
    test "${CZE_STATE[test.guardchild]-}" = active

cze_deactivate test.guardbase >/dev/null 2>&1
GUARD_BLOCK_STATUS=$?

assert "active dependency deactivation is rejected" \
    test "$GUARD_BLOCK_STATUS" -ne 0
assert "deactivation error identifies active dependent" \
    test "$CZE_LOAD_ERROR" = "Cannot deactivate test.guardbase; active dependents: test.guardchild"
assert "blocked deactivation leaves dependency active" \
    test "${CZE_STATE[test.guardbase]-}" = active
assert "blocked deactivation leaves dependent active" \
    test "${CZE_STATE[test.guardchild]-}" = active
assert "blocked deactivation preserves dependent command" \
    test -n "${CZE_CMD[guard-child]-}"

cze_deactivate test.guardchild >/dev/null 2>&1
GUARD_CHILD_DEACTIVATE_STATUS=$?

assert "dependent can be deactivated first" \
    test "$GUARD_CHILD_DEACTIVATE_STATUS" -eq 0

cze_deactivate test.guardbase >/dev/null 2>&1
GUARD_BASE_DEACTIVATE_STATUS=$?

assert "dependency can then be deactivated" \
    test "$GUARD_BASE_DEACTIVATE_STATUS" -eq 0

# 8. Discovery registry refresh.
mkdir -p "$TMP/fixtures/discoveryrefresh"

cat > "$TMP/fixtures/discoveryrefresh/extension.conf" <<'EOF'
id=test.discoveryrefresh
name=Discovery Refresh
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

: > "$TMP/fixtures/discoveryrefresh/extension.zsh"

cze_find_extensions

assert "new extension is discovered on rescan" \
    test -n "${CZE_DIR[test.discoveryrefresh]-}"

assert "rescan retains existing extension entries" \
    test -n "${CZE_DIR[test.guardbase]-}"

rm -rf "$TMP/fixtures/discoveryrefresh"
cze_find_extensions

assert "deleted extension is removed from discovery registry" \
    test -z "${CZE_DIR[test.discoveryrefresh]-}"

# 9. Manifest validation.
MANIFEST_TMP="$TMP/manifests"
mkdir -p "$MANIFEST_TMP"

cat > "$MANIFEST_TMP/valid.conf" <<'EOF'
id=test.manifestvalid
name=Manifest Validation
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=test.guardbase
EOF

CZE_LOAD_ERROR="stale parser error"
cze_parse_manifest "$MANIFEST_TMP/valid.conf" >/dev/null 2>&1
MANIFEST_VALID_STATUS=$?

assert "valid manifest parses successfully" \
    test "$MANIFEST_VALID_STATUS" -eq 0
assert "successful parse clears stale parser error" \
    test -z "$CZE_LOAD_ERROR"
assert "valid dependency is retained" \
    test "${CZE_DEPS[1]-}" = test.guardbase
assert "valid manifest metadata is committed" \
    test "${CZE_META[manifest:id]-}" = test.manifestvalid

# Duplicate dependency declarations must be rejected.
cat > "$MANIFEST_TMP/duplicate-dependency.conf" <<'EOF'
id=test.manifestduplicate
name=Duplicate Dependency
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=test.guardbase
dependency.required=test.guardbase
EOF

CZE_META[sentinel]=preserved
CZE_DEPS=(sentinel-dependency)

cze_parse_manifest "$MANIFEST_TMP/duplicate-dependency.conf" \
    >/dev/null 2>&1
DUPLICATE_DEP_STATUS=$?

assert "duplicate dependency declarations are rejected" \
    test "$DUPLICATE_DEP_STATUS" -ne 0
assert "duplicate dependency produces a specific error" \
    test "$CZE_LOAD_ERROR" = \
    "Duplicate dependency declaration: test.guardbase"
assert "failed parse preserves previous metadata" \
    test "${CZE_META[sentinel]-}" = preserved
assert "failed parse preserves previous dependencies" \
    test "${CZE_DEPS[1]-}" = sentinel-dependency

# Dependency IDs must follow the extension ID format.
cat > "$MANIFEST_TMP/invalid-dependency.conf" <<'EOF'
id=test.manifestinvaliddep
name=Invalid Dependency
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=bad/dependency
EOF

cze_parse_manifest "$MANIFEST_TMP/invalid-dependency.conf" \
    >/dev/null 2>&1
INVALID_DEP_STATUS=$?

assert "malformed dependency IDs are rejected" \
    test "$INVALID_DEP_STATUS" -ne 0
assert "invalid dependency ID is identified" \
    test "$CZE_LOAD_ERROR" = "Invalid dependency ID: bad/dependency"

# Leading and trailing whitespace are rejected.
cat > "$MANIFEST_TMP/leading-whitespace.conf" <<'EOF'
id=test.manifestleading
name= Leading
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cze_parse_manifest "$MANIFEST_TMP/leading-whitespace.conf" \
    >/dev/null 2>&1
LEADING_WS_STATUS=$?

assert "leading value whitespace is rejected" \
    test "$LEADING_WS_STATUS" -ne 0

cat > "$MANIFEST_TMP/trailing-whitespace.conf" <<'EOF'
id=test.manifesttrailing
name=Trailing 
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cze_parse_manifest "$MANIFEST_TMP/trailing-whitespace.conf" \
    >/dev/null 2>&1
TRAILING_WS_STATUS=$?

assert "trailing value whitespace is rejected" \
    test "$TRAILING_WS_STATUS" -ne 0

cat > "$MANIFEST_TMP/whitespace-only.conf" <<'EOF'
id=test.manifestblank
name=   
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cze_parse_manifest "$MANIFEST_TMP/whitespace-only.conf" \
    >/dev/null 2>&1
WHITESPACE_ONLY_STATUS=$?

assert "whitespace-only required values are rejected" \
    test "$WHITESPACE_ONLY_STATUS" -ne 0

cat > "$MANIFEST_TMP/whitespace-key.conf" <<'EOF'
id=test.manifestkey
name =Invalid Key
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cze_parse_manifest "$MANIFEST_TMP/whitespace-key.conf" \
    >/dev/null 2>&1
WHITESPACE_KEY_STATUS=$?

assert "whitespace around manifest keys is rejected" \
    test "$WHITESPACE_KEY_STATUS" -ne 0

# Ordinary duplicate keys remain rejected.
cat > "$MANIFEST_TMP/duplicate-key.conf" <<'EOF'
id=test.manifestduplicatekey
name=First Name
name=Second Name
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cze_parse_manifest "$MANIFEST_TMP/duplicate-key.conf" \
    >/dev/null 2>&1
DUPLICATE_KEY_STATUS=$?

assert "duplicate ordinary manifest keys remain rejected" \
    test "$DUPLICATE_KEY_STATUS" -ne 0

# Required fields must be present.
cat > "$MANIFEST_TMP/missing-required.conf" <<'EOF'
id=test.manifestmissing
name=Missing Required Field
version=1.0.0
api_version=1
EOF

cze_parse_manifest "$MANIFEST_TMP/missing-required.conf" \
    >/dev/null 2>&1
MISSING_REQUIRED_STATUS=$?

assert "missing required fields are rejected" \
    test "$MISSING_REQUIRED_STATUS" -ne 0
assert "missing required field is identified" \
    test "$CZE_LOAD_ERROR" = \
    "Manifest missing required field: entrypoint"

# CRLF manifests remain supported.
printf '%s\r\n' \
    'id=test.manifestcrlf' \
    'name=CRLF Manifest' \
    'version=1.0.0' \
    'api_version=1' \
    'entrypoint=extension.zsh' \
    > "$MANIFEST_TMP/crlf.conf"

cze_parse_manifest "$MANIFEST_TMP/crlf.conf" >/dev/null 2>&1
CRLF_STATUS=$?

assert "CRLF manifest files remain valid" \
    test "$CRLF_STATUS" -eq 0

# Discovery must skip invalid manifests without losing valid extensions.
mkdir -p "$TMP/fixtures/manifestvalidation-invalid"

cat > "$TMP/fixtures/manifestvalidation-invalid/extension.conf" <<'EOF'
id=test.manifest.invalid
name=Invalid Discovery Manifest
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=test.guardbase
dependency.required=test.guardbase
EOF

cze_find_extensions

assert "discovery skips manifests with duplicate dependencies" \
    test -z "${CZE_DIR[test.manifest.invalid]-}"
assert "discovery retains valid extension entries" \
    test -n "${CZE_DIR[test.guardbase]-}"


print "\n================================="
print "Passed: $PASS"
print "Failed: $FAIL"
print "================================="

(( FAIL == 0 )) || exit 1
