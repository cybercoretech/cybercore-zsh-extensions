#!/usr/bin/env zsh

setopt NO_UNSET

ROOT="${0:A:h}"
CORE="$ROOT/../../lib/cze-core.zsh"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT

source "$CORE"

CZE_PATH="$TMP/fixtures"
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


# Hook rollback and deactivation fixtures.
make_fixture hookrollback

cat > "$TMP/fixtures/hookrollback/extension.conf" <<'EOF'
id=test.hookrollback
name=Hook Rollback
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/hookrollback/extension.zsh" <<'EOF'
cze_test_hookrollback____callback() {
    print HOOK_ROLLBACK_CALLBACK
}

cze_test_hookrollback____activate() {
    cze_register_hook precmd cze_test_hookrollback____callback || return 1
    return 1
}
EOF

make_fixture hookdeactivate

cat > "$TMP/fixtures/hookdeactivate/extension.conf" <<'EOF'
id=test.hookdeactivate
name=Hook Deactivation
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/hookdeactivate/extension.zsh" <<'EOF'
cze_test_hookdeactivate____callback() {
    print HOOK_DEACTIVATE_CALLBACK
}

cze_test_hookdeactivate____activate() {
    cze_register_hook precmd cze_test_hookdeactivate____callback
}
EOF


# Completion rollback and deactivation fixtures.
make_fixture completionrollback

cat > "$TMP/fixtures/completionrollback/extension.conf" <<'EOF'
id=test.completionrollback
name=Completion Rollback
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/completionrollback/extension.zsh" <<'EOF'
cze_test_completionrollback____command() { print COMPLETION_ROLLBACK_COMMAND; }
cze_test_completionrollback____completion() { print -l rollback-option; }

cze_test_completionrollback____activate() {
    cze_register_command completion-rollback cze_test_completionrollback____command || return 1
    cze_register_completion completion-rollback cze_test_completionrollback____completion || return 1
    return 1
}
EOF

make_fixture completiondeactivate

cat > "$TMP/fixtures/completiondeactivate/extension.conf" <<'EOF'
id=test.completiondeactivate
name=Completion Deactivation
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/completiondeactivate/extension.zsh" <<'EOF'
cze_test_completiondeactivate____command() { print COMPLETION_DEACTIVATE_COMMAND; }
cze_test_completiondeactivate____completion() { print -l deactivate-option; }

cze_test_completiondeactivate____activate() {
    cze_register_command completion-deactivate cze_test_completiondeactivate____command || return 1
    cze_register_completion completion-deactivate cze_test_completiondeactivate____completion
}
EOF


# Cross-extension compatibility fixtures.
typeset -gi CROSS_BASE_ACTIVATIONS=0

make_fixture crossbase
cat > "$TMP/fixtures/crossbase/extension.conf" <<'EOF'
id=test.crossbase
name=Cross Extension Shared Base
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/crossbase/extension.zsh" <<'EOF'
cze_test_crossbase____command() { print CROSS_BASE_OK; }

cze_test_crossbase____activate() {
    (( CROSS_BASE_ACTIVATIONS++ ))
    cze_register_command cross-base cze_test_crossbase____command
}
EOF

make_fixture crossalpha
cat > "$TMP/fixtures/crossalpha/extension.conf" <<'EOF'
id=test.crossalpha
name=Cross Extension Alpha
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=test.crossbase
EOF

cat > "$TMP/fixtures/crossalpha/extension.zsh" <<'EOF'
cze_test_crossalpha____command() { print CROSS_ALPHA_OK; }

cze_test_crossalpha____activate() {
    cze_register_command cross-alpha cze_test_crossalpha____command
}
EOF

make_fixture crossbeta
cat > "$TMP/fixtures/crossbeta/extension.conf" <<'EOF'
id=test.crossbeta
name=Cross Extension Beta
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=test.crossbase
EOF

cat > "$TMP/fixtures/crossbeta/extension.zsh" <<'EOF'
cze_test_crossbeta____command() { print CROSS_BETA_OK; }

cze_test_crossbeta____activate() {
    cze_register_command cross-beta cze_test_crossbeta____command
}
EOF

make_fixture crosssolo
cat > "$TMP/fixtures/crosssolo/extension.conf" <<'EOF'
id=test.crosssolo
name=Cross Extension Independent
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/crosssolo/extension.zsh" <<'EOF'
cze_test_crosssolo____command() { print CROSS_SOLO_OK; }

cze_test_crosssolo____activate() {
    cze_register_command cross-solo cze_test_crosssolo____command
}
EOF

make_fixture crossfail
cat > "$TMP/fixtures/crossfail/extension.conf" <<'EOF'
id=test.crossfail
name=Cross Extension Activation Failure
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/crossfail/extension.zsh" <<'EOF'
cze_test_crossfail____command() { print CROSS_FAIL_COMMAND; }

cze_test_crossfail____activate() {
    cze_register_command cross-fail cze_test_crossfail____command || return 1
    return 1
}
EOF

make_fixture crossdepfail
cat > "$TMP/fixtures/crossdepfail/extension.conf" <<'EOF'
id=test.crossdepfail
name=Cross Extension Shared Dependency Failure
version=1.0.0
api_version=1
entrypoint=extension.zsh
dependency.required=test.crossbase
EOF

cat > "$TMP/fixtures/crossdepfail/extension.zsh" <<'EOF'
cze_test_crossdepfail____command() { print CROSS_DEP_FAIL_COMMAND; }

cze_test_crossdepfail____activate() {
    cze_register_command cross-dep-fail cze_test_crossdepfail____command || return 1
    return 1
}
EOF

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



# 10. Hook registration contract.
autoload -Uz add-zsh-hook

cze_test_hookowner____callback() {
    print HOOK_OWNER_CALLBACK
}

cze_test_hookwrong____callback() {
    print HOOK_WRONG_OWNER_CALLBACK
}

cze_test_hook_preexisting() {
    print PREEXISTING_HOOK_CALLBACK
}

# An independently installed hook must survive extension cleanup.
add-zsh-hook precmd cze_test_hook_preexisting

CZE_CURRENT="test.hookowner"
if cze_register_hook precmd cze_test_hookowner____callback; then
    HOOK_REGISTER_STATUS=0
else
    HOOK_REGISTER_STATUS=1
fi

assert "valid hook registration succeeds" \
    test "$HOOK_REGISTER_STATUS" -eq 0
assert "registered callback appears in native precmd hook list" \
    test "${precmd_functions[(Ie)cze_test_hookowner____callback]}" -gt 0

if cze_register_hook precmd cze_test_hookowner____callback; then
    HOOK_DUPLICATE_STATUS=0
else
    HOOK_DUPLICATE_STATUS=1
fi

assert "duplicate hook registration is rejected" \
    test "$HOOK_DUPLICATE_STATUS" -ne 0

CZE_CURRENT=""
if cze_register_hook precmd cze_test_hookowner____callback; then
    HOOK_CONTEXT_STATUS=0
else
    HOOK_CONTEXT_STATUS=1
fi

assert "hook registration outside extension context is rejected" \
    test "$HOOK_CONTEXT_STATUS" -ne 0

CZE_CURRENT="test.hookowner"
if cze_register_hook invalid_hook cze_test_hookowner____callback; then
    HOOK_NAME_STATUS=0
else
    HOOK_NAME_STATUS=1
fi

assert "invalid hook names are rejected" \
    test "$HOOK_NAME_STATUS" -ne 0

if cze_register_hook precmd cze_test_hookowner____missing; then
    HOOK_MISSING_STATUS=0
else
    HOOK_MISSING_STATUS=1
fi

assert "missing hook callback functions are rejected" \
    test "$HOOK_MISSING_STATUS" -ne 0

if cze_register_hook precmd cze_test_hookwrong____callback; then
    HOOK_OWNER_STATUS=0
else
    HOOK_OWNER_STATUS=1
fi

assert "hook callback namespace ownership is enforced" \
    test "$HOOK_OWNER_STATUS" -ne 0

CZE_CURRENT=""

# Hook registrations made during failed activation must be rolled back.
cze_load test.hookrollback >/dev/null 2>&1
HOOK_ROLLBACK_STATUS=$?

assert "hook rollback fixture fails activation as intended" \
    test "$HOOK_ROLLBACK_STATUS" -ne 0
assert "failed activation removes its registered hook" \
    test "${precmd_functions[(Ie)cze_test_hookrollback____callback]}" -eq 0

# Hooks registered by an active extension must be removed on deactivation.
cze_load test.hookdeactivate >/dev/null 2>&1
HOOK_DEACTIVATE_LOAD_STATUS=$?

assert "hook deactivation fixture loads successfully" \
    test "$HOOK_DEACTIVATE_LOAD_STATUS" -eq 0
assert "active extension hook is installed" \
    test "${precmd_functions[(Ie)cze_test_hookdeactivate____callback]}" -gt 0

cze_deactivate test.hookdeactivate >/dev/null 2>&1
HOOK_DEACTIVATE_STATUS=$?

assert "hook deactivation succeeds" \
    test "$HOOK_DEACTIVATE_STATUS" -eq 0
assert "deactivation removes the extension hook" \
    test "${precmd_functions[(Ie)cze_test_hookdeactivate____callback]}" -eq 0

# Cleanup must not remove hooks installed independently of the API.
assert "independent pre-existing hook is preserved" \
    test "${precmd_functions[(Ie)cze_test_hook_preexisting]}" -gt 0


# 11. Completion registration contract.

cze_test_completionowner____command() { print COMPLETION_OWNER_COMMAND; }
cze_test_completionowner____completion() { print -l owner-option; }
cze_test_completionwrong____completion() { print -l wrong-owner-option; }
cze_test_completion_preexisting() { print -l preexisting-option; }
cze_test_completion_unrelated() { print -l unrelated-option; }

# Register an API-owned command before initializing the completion system.
CZE_CURRENT="test.completionowner"
cze_register_command completion-owned cze_test_completionowner____command
COMPLETION_NO_COMPSYS_STATUS=0
if cze_register_completion completion-owned cze_test_completionowner____completion; then
    COMPLETION_NO_COMPSYS_STATUS=1
fi

assert "completion registration requires an initialized completion system" \
    test "$COMPLETION_NO_COMPSYS_STATUS" -eq 0

# -D prevents compinit from writing a .zcompdump file into the user's home.
autoload -Uz compinit
compinit -D -i

assert "test completion system initialized" \
    test "$+functions[compdef]" -eq 1

assert "completion mapping registry is available" \
    test "$+parameters[_comps]" -eq 1

# Install an existing binding so registration cleanup can prove restoration.
compdef cze_test_completion_preexisting completion-owned
compdef cze_test_completion_unrelated completion-unrelated

COMPLETION_REGISTER_STATUS=0
if ! cze_register_completion completion-owned cze_test_completionowner____completion; then
    COMPLETION_REGISTER_STATUS=1
fi

assert "valid completion registration succeeds" \
    test "$COMPLETION_REGISTER_STATUS" -eq 0

assert "registered completion replaces the command's previous binding" \
    test "${_comps[completion-owned]-}" = cze_test_completionowner____completion

COMPLETION_DUPLICATE_STATUS=0
if cze_register_completion completion-owned cze_test_completionowner____completion; then
    COMPLETION_DUPLICATE_STATUS=1
fi

assert "duplicate completion registration is rejected" \
    test "$COMPLETION_DUPLICATE_STATUS" -eq 0

CZE_CURRENT=""
COMPLETION_CONTEXT_STATUS=0
if cze_register_completion completion-owned cze_test_completionowner____completion; then
    COMPLETION_CONTEXT_STATUS=1
fi

assert "completion registration outside extension context is rejected" \
    test "$COMPLETION_CONTEXT_STATUS" -eq 0

CZE_CURRENT="test.completionowner"
COMPLETION_UNOWNED_STATUS=0
if cze_register_completion completion-not-owned cze_test_completionowner____completion; then
    COMPLETION_UNOWNED_STATUS=1
fi

assert "completion registration for an unowned command is rejected" \
    test "$COMPLETION_UNOWNED_STATUS" -eq 0

COMPLETION_NAMESPACE_STATUS=0
if cze_register_completion completion-owned cze_test_completionwrong____completion; then
    COMPLETION_NAMESPACE_STATUS=1
fi

assert "completion callback namespace ownership is enforced" \
    test "$COMPLETION_NAMESPACE_STATUS" -eq 0

COMPLETION_MISSING_STATUS=0
if cze_register_completion completion-owned cze_test_completionowner____missing; then
    COMPLETION_MISSING_STATUS=1
fi

assert "missing completion callback functions are rejected" \
    test "$COMPLETION_MISSING_STATUS" -eq 0

# Failed activation must remove the completion mapping it registered.
CZE_CURRENT=""
cze_load test.completionrollback >/dev/null 2>&1
COMPLETION_ROLLBACK_STATUS=$?

assert "completion rollback fixture fails activation as intended" \
    test "$COMPLETION_ROLLBACK_STATUS" -ne 0

assert "failed activation removes its completion mapping" \
    test "${_comps[completion-rollback]-}" = ""

# Active extension completion mappings must be removed on deactivation.
cze_load test.completiondeactivate >/dev/null 2>&1
COMPLETION_DEACTIVATE_LOAD_STATUS=$?

assert "completion deactivation fixture loads successfully" \
    test "$COMPLETION_DEACTIVATE_LOAD_STATUS" -eq 0

assert "active extension completion mapping is installed" \
    test "${_comps[completion-deactivate]-}" = cze_test_completiondeactivate____completion

cze_deactivate test.completiondeactivate >/dev/null 2>&1
COMPLETION_DEACTIVATE_STATUS=$?

assert "completion deactivation succeeds" \
    test "$COMPLETION_DEACTIVATE_STATUS" -eq 0

assert "deactivation removes the extension completion mapping" \
    test "${_comps[completion-deactivate]-}" = ""

cze_unregister_owned_completions test.completionowner

# The pre-existing mapping must be restored, and unrelated mappings preserved.
assert "previous completion binding is restored after cleanup" \
    test "${_comps[completion-owned]-}" = cze_test_completion_preexisting

assert "unrelated completion mapping is preserved" \
    test "${_comps[completion-unrelated]-}" = cze_test_completion_unrelated


# Cross-extension compatibility and isolation tests.

print "\n=== Cross-Extension Compatibility Tests ==="

# 1. Two extensions share one dependency.
CROSS_BASE_ACTIVATIONS=0

CROSS_ALPHA_STATUS=0
cze_load test.crossalpha >/dev/null 2>&1 || CROSS_ALPHA_STATUS=$?

assert "cross-extension alpha loads successfully" \
    test "$CROSS_ALPHA_STATUS" -eq 0

CROSS_BETA_STATUS=0
cze_load test.crossbeta >/dev/null 2>&1 || CROSS_BETA_STATUS=$?

assert "cross-extension beta loads successfully" \
    test "$CROSS_BETA_STATUS" -eq 0

assert "shared dependency remains active" \
    test "${CZE_STATE[test.crossbase]-}" = active

assert "both dependent extensions remain active" \
    test "${CZE_STATE[test.crossalpha]-}" = active -a \
         "${CZE_STATE[test.crossbeta]-}" = active

assert "shared dependency initializes exactly once" \
    test "$CROSS_BASE_ACTIVATIONS" -eq 1

# 2. Independently owned commands coexist.
assert "alpha command is registered to alpha" \
    test "${CZE_CMD[cross-alpha]-}" = cze_test_crossalpha____command

assert "beta command is registered to beta" \
    test "${CZE_CMD[cross-beta]-}" = cze_test_crossbeta____command

assert "shared base command has correct ownership" \
    test "${CZE_CMD_OWNER[cross-base]-}" = test.crossbase

assert "alpha command executes independently" \
    test "$("${CZE_CMD[cross-alpha]}")" = CROSS_ALPHA_OK

assert "beta command executes independently" \
    test "$("${CZE_CMD[cross-beta]}")" = CROSS_BETA_OK

# Shared-dependency activation failure isolation.
CROSS_DEP_FAIL_PRIOR_CURRENT="$CZE_CURRENT"
CROSS_DEP_FAIL_STATUS=0
cze_load test.crossdepfail >/dev/null 2>&1 || CROSS_DEP_FAIL_STATUS=$?

assert "shared-dependency failing extension is rejected" \
    test "$CROSS_DEP_FAIL_STATUS" -ne 0

assert "shared-dependency failing extension enters failed state" \
    test "${CZE_STATE[test.crossdepfail]-}" = failed

assert "shared-dependency failure rolls back only its command" \
    test -z "${CZE_CMD[cross-dep-fail]-}"

assert "shared dependency remains active after dependent failure" \
    test "${CZE_STATE[test.crossbase]-}" = active

assert "healthy alpha remains active after dependent failure" \
    test "${CZE_STATE[test.crossalpha]-}" = active

assert "healthy beta remains active after dependent failure" \
    test "${CZE_STATE[test.crossbeta]-}" = active

assert "shared base command survives dependent failure" \
    test "${CZE_CMD[cross-base]-}" = cze_test_crossbase____command

assert "alpha command survives dependent failure" \
    test "${CZE_CMD[cross-alpha]-}" = cze_test_crossalpha____command

assert "beta command survives dependent failure" \
    test "${CZE_CMD[cross-beta]-}" = cze_test_crossbeta____command

assert "alpha remains executable after dependent failure" \
    test "$("${CZE_CMD[cross-alpha]}")" = CROSS_ALPHA_OK

assert "beta remains executable after dependent failure" \
    test "$("${CZE_CMD[cross-beta]}")" = CROSS_BETA_OK

assert "shared dependency remains executable after dependent failure" \
    test "$("${CZE_CMD[cross-base]}")" = CROSS_BASE_OK

assert "failed dependent restores the previous extension context" \
    test "$CZE_CURRENT" = "$CROSS_DEP_FAIL_PRIOR_CURRENT"

# 3. One dependent can deactivate without affecting the other.
CROSS_ALPHA_DEACTIVATE_STATUS=0
cze_deactivate test.crossalpha >/dev/null 2>&1 || \
    CROSS_ALPHA_DEACTIVATE_STATUS=$?

assert "alpha deactivates independently" \
    test "$CROSS_ALPHA_DEACTIVATE_STATUS" -eq 0

assert "alpha command is removed after deactivation" \
    test -z "${CZE_CMD[cross-alpha]-}"

assert "beta remains active after alpha deactivation" \
    test "${CZE_STATE[test.crossbeta]-}" = active

assert "beta command survives alpha deactivation" \
    test "${CZE_CMD[cross-beta]-}" = cze_test_crossbeta____command

assert "shared dependency remains active after alpha deactivation" \
    test "${CZE_STATE[test.crossbase]-}" = active

# 4. Shared dependency cannot deactivate while beta requires it.
CROSS_BASE_DEACTIVATE_STATUS=0
cze_deactivate test.crossbase >/dev/null 2>&1 || \
    CROSS_BASE_DEACTIVATE_STATUS=$?

assert "shared dependency deactivation is blocked" \
    test "$CROSS_BASE_DEACTIVATE_STATUS" -ne 0

assert "blocked shared dependency remains active" \
    test "${CZE_STATE[test.crossbase]-}" = active

assert "remaining dependent still executes" \
    test "$("${CZE_CMD[cross-beta]}")" = CROSS_BETA_OK

# 5. Unload remaining dependent, then its dependency.
CROSS_BETA_DEACTIVATE_STATUS=0
cze_deactivate test.crossbeta >/dev/null 2>&1 || \
    CROSS_BETA_DEACTIVATE_STATUS=$?

assert "beta deactivates successfully" \
    test "$CROSS_BETA_DEACTIVATE_STATUS" -eq 0

assert "beta command is removed" \
    test -z "${CZE_CMD[cross-beta]-}"

CROSS_BASE_DEACTIVATE_STATUS=0
cze_deactivate test.crossbase >/dev/null 2>&1 || \
    CROSS_BASE_DEACTIVATE_STATUS=$?

assert "shared dependency deactivates after dependents" \
    test "$CROSS_BASE_DEACTIVATE_STATUS" -eq 0

# 6. Failure in one extension does not damage unrelated extensions.
CROSS_SOLO_STATUS=0
cze_load test.crosssolo >/dev/null 2>&1 || CROSS_SOLO_STATUS=$?

assert "independent extension loads successfully" \
    test "$CROSS_SOLO_STATUS" -eq 0

CROSS_FAIL_STATUS=0
cze_load test.crossfail >/dev/null 2>&1 || CROSS_FAIL_STATUS=$?

assert "failing extension is rejected" \
    test "$CROSS_FAIL_STATUS" -ne 0

assert "failed extension enters failed state" \
    test "${CZE_STATE[test.crossfail]-}" = failed

assert "failed extension command is rolled back" \
    test -z "${CZE_CMD[cross-fail]-}"

assert "unrelated extension remains active after failure" \
    test "${CZE_STATE[test.crosssolo]-}" = active

assert "unrelated extension command remains operational" \
    test "$("${CZE_CMD[cross-solo]}")" = CROSS_SOLO_OK

# 7. Rescan while multiple extensions are active.
CROSS_ALPHA_STATUS=0
cze_load test.crossalpha >/dev/null 2>&1 || CROSS_ALPHA_STATUS=$?

assert "second independent extension loads before rescan" \
    test "$CROSS_ALPHA_STATUS" -eq 0

make_fixture crosslate
cat > "$TMP/fixtures/crosslate/extension.conf" <<'EOF'
id=test.crosslate
name=Cross Extension Late Discovery
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF

cat > "$TMP/fixtures/crosslate/extension.zsh" <<'EOF'
cze_test_crosslate____command() { print CROSS_LATE_OK; }

cze_test_crosslate____activate() {
    cze_register_command cross-late cze_test_crosslate____command
}
EOF

cze_find_extensions

assert "rescan discovers newly added extension" \
    test -n "${CZE_DIR[test.crosslate]-}"

assert "rescan retains alpha discovery entry" \
    test -n "${CZE_DIR[test.crossalpha]-}"

assert "rescan retains solo discovery entry" \
    test -n "${CZE_DIR[test.crosssolo]-}"

assert "rescan preserves alpha active state" \
    test "${CZE_STATE[test.crossalpha]-}" = active

assert "rescan preserves solo active state" \
    test "${CZE_STATE[test.crosssolo]-}" = active

CROSS_LATE_STATUS=0
cze_load test.crosslate >/dev/null 2>&1 || CROSS_LATE_STATUS=$?

assert "newly discovered extension loads successfully" \
    test "$CROSS_LATE_STATUS" -eq 0

assert "newly discovered command executes" \
    test "$("${CZE_CMD[cross-late]}")" = CROSS_LATE_OK

# 8. Deactivation remains isolated after a discovery rescan.
CROSS_LATE_DEACTIVATE_STATUS=0
cze_deactivate test.crosslate >/dev/null 2>&1 || \
    CROSS_LATE_DEACTIVATE_STATUS=$?

assert "late extension deactivates successfully" \
    test "$CROSS_LATE_DEACTIVATE_STATUS" -eq 0

assert "late command is removed" \
    test -z "${CZE_CMD[cross-late]-}"

assert "solo command survives late extension deactivation" \
    test "$("${CZE_CMD[cross-solo]}")" = CROSS_SOLO_OK

# 9. Repeated load/deactivate cycles must not leak registrations.
CROSS_SOLO_DEACTIVATE_STATUS=0
cze_deactivate test.crosssolo >/dev/null 2>&1 || \
    CROSS_SOLO_DEACTIVATE_STATUS=$?

assert "solo deactivates before lifecycle repetition" \
    test "$CROSS_SOLO_DEACTIVATE_STATUS" -eq 0

for cycle in 1 2 3; do
    CYCLE_LOAD_STATUS=0
    cze_load test.crosssolo >/dev/null 2>&1 || CYCLE_LOAD_STATUS=$?

    assert "lifecycle cycle $cycle loads successfully" \
        test "$CYCLE_LOAD_STATUS" -eq 0

    assert "lifecycle cycle $cycle registers command" \
        test "${CZE_CMD[cross-solo]-}" = cze_test_crosssolo____command

    assert "lifecycle cycle $cycle command is callable by name" \
        test "$(cross-solo 2>/dev/null)" = CROSS_SOLO_OK

    CYCLE_DEACTIVATE_STATUS=0
    cze_deactivate test.crosssolo >/dev/null 2>&1 || \
        CYCLE_DEACTIVATE_STATUS=$?

    assert "lifecycle cycle $cycle deactivates successfully" \
        test "$CYCLE_DEACTIVATE_STATUS" -eq 0

    assert "lifecycle cycle $cycle removes command registration" \
        test -z "${CZE_CMD[cross-solo]-}"

    assert "lifecycle cycle $cycle removes the command shim" \
        test "${+functions[cross-solo]}" -eq 0

    assert "lifecycle cycle $cycle leaves extension inactive" \
        test "${CZE_STATE[test.crosssolo]-}" = inactive
done

# 10. Final cleanup of remaining active fixtures.
CROSS_ALPHA_DEACTIVATE_STATUS=0
cze_deactivate test.crossalpha >/dev/null 2>&1 || \
    CROSS_ALPHA_DEACTIVATE_STATUS=$?

assert "final alpha cleanup succeeds" \
    test "$CROSS_ALPHA_DEACTIVATE_STATUS" -eq 0

CROSS_BASE_DEACTIVATE_STATUS=0
cze_deactivate test.crossbase >/dev/null 2>&1 || \
    CROSS_BASE_DEACTIVATE_STATUS=$?

assert "final shared dependency cleanup succeeds" \
    test "$CROSS_BASE_DEACTIVATE_STATUS" -eq 0

# 11. Discovery across CZE_PATH roots.
path_fixture() {
    local root="$1" dir="$2" id="$3"

    mkdir -p "$TMP/$root/$dir"
    cat > "$TMP/$root/$dir/extension.conf" <<EOF
id=$id
name=Path Fixture
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF
    : > "$TMP/$root/$dir/extension.zsh"
}

path_fixture path-a dupe test.pathdupe
path_fixture path-b dupe test.pathdupe
path_fixture path-b extra test.pathextra

CZE_PATH="$TMP/path-missing:$TMP/path-a::$TMP/path-b"
cze_find_extensions

assert "CZE_PATH discovers extensions in later roots" \
    test "${CZE_DIR[test.pathextra]-}" = "$TMP/path-b/extra"

assert "CZE_PATH gives the first root precedence for duplicate IDs" \
    test "${CZE_DIR[test.pathdupe]-}" = "$TMP/path-a/dupe"

assert "CZE_PATH excludes roots that are not listed" \
    test -z "${CZE_DIR[test.guardbase]-}"

CZE_PATH=""
cze_find_extensions

assert "empty CZE_PATH discovers nothing" \
    test "${#CZE_DIR[@]}" -eq 0

CZE_PATH="$TMP/fixtures"
cze_find_extensions

assert "restoring CZE_PATH restores discovery" \
    test -n "${CZE_DIR[test.guardbase]-}"

# 12. Registered commands are callable shell commands.
cze_test_shimowner____command() {
    print -r -- "SHIM_OK $#:$*"
}

CZE_CURRENT="test.shimowner"
SHIM_REGISTER_STATUS=0
cze_register_command shim-cmd cze_test_shimowner____command ||
    SHIM_REGISTER_STATUS=$?

assert "command registration installs a shim" \
    test "$SHIM_REGISTER_STATUS" -eq 0 -a "${+functions[shim-cmd]}" -eq 1

assert "shim calls the extension function with all arguments" \
    test "$(shim-cmd one 'two words')" = "SHIM_OK 2:one two words"

# An existing function keeps its name and body.
shim-taken-fn() { print USER_FUNCTION; }
SHIM_FN_STATUS=0
cze_register_command shim-taken-fn cze_test_shimowner____command ||
    SHIM_FN_STATUS=$?

assert "registration over an existing function is rejected" \
    test "$SHIM_FN_STATUS" -ne 0
assert "rejected registration leaves the existing function intact" \
    test "$(shim-taken-fn)" = USER_FUNCTION
assert "rejected function collision is not recorded" \
    test -z "${CZE_CMD[shim-taken-fn]-}"

alias shim-taken-alias='print USER_ALIAS'
SHIM_ALIAS_STATUS=0
cze_register_command shim-taken-alias cze_test_shimowner____command ||
    SHIM_ALIAS_STATUS=$?

assert "registration over an existing alias is rejected" \
    test "$SHIM_ALIAS_STATUS" -ne 0
assert "rejected registration leaves the alias intact" \
    test "${aliases[shim-taken-alias]-}" = 'print USER_ALIAS'
assert "rejected registration defines no function behind the alias" \
    test "${+functions[shim-taken-alias]}" -eq 0
unalias shim-taken-alias

SHIM_BUILTIN_STATUS=0
cze_register_command cd cze_test_shimowner____command ||
    SHIM_BUILTIN_STATUS=$?
assert "registration over a builtin is rejected" \
    test "$SHIM_BUILTIN_STATUS" -ne 0 -a "${+functions[cd]}" -eq 0

SHIM_RESWORD_STATUS=0
cze_register_command while cze_test_shimowner____command ||
    SHIM_RESWORD_STATUS=$?
assert "registration over a reserved word is rejected" \
    test "$SHIM_RESWORD_STATUS" -ne 0 -a "${+functions[while]}" -eq 0

SHIM_BADNAME_STATUS=0
cze_register_command 'bad name' cze_test_shimowner____command ||
    SHIM_BADNAME_STATUS=$?
assert "command names with invalid characters are rejected" \
    test "$SHIM_BADNAME_STATUS" -ne 0 -a -z "${CZE_CMD[bad name]-}"

# A second shim, later redefined by the user, must survive cleanup.
cze_register_command shim-redefined cze_test_shimowner____command
shim-redefined() { print USER_REDEFINED; }

CZE_CURRENT=""
cze_unregister_owned_commands test.shimowner

assert "unregistering removes the shim" \
    test "${+functions[shim-cmd]}" -eq 0
assert "unregistering clears the command registry" \
    test -z "${CZE_CMD[shim-cmd]-}"
assert "unregistering leaves a user-redefined function alone" \
    test "$(shim-redefined)" = USER_REDEFINED
unfunction shim-redefined shim-taken-fn

# Lifecycle: rolled-back and deactivated extensions leave no shims.
assert "activation rollback removes the command shim" \
    test "${+functions[activatefail]}" -eq 0
assert "dependent failure removes its command shim" \
    test "${+functions[cross-dep-fail]}" -eq 0
assert "deactivated extensions leave no command shims" \
    test "${+functions[cross-alpha]}" -eq 0

SHIM_LOAD_STATUS=0
cze_load test.crossalpha >/dev/null 2>&1 || SHIM_LOAD_STATUS=$?

assert "loaded extension command is callable by name" \
    test "$SHIM_LOAD_STATUS" -eq 0 -a "$(cross-alpha)" = CROSS_ALPHA_OK
assert "loaded dependency command is callable by name" \
    test "$(cross-base)" = CROSS_BASE_OK

cze_deactivate test.crossalpha >/dev/null 2>&1
cze_deactivate test.crossbase >/dev/null 2>&1

assert "deactivation removes the command shim" \
    test "${+functions[cross-alpha]}" -eq 0
assert "dependency deactivation removes its command shim" \
    test "${+functions[cross-base]}" -eq 0

# 13. Command ownership across extensions and partial rollback.
command_fixture() {
    local dir="$1" id="$2" body="$3"

    mkdir -p "$TMP/fixtures/$dir"
    cat > "$TMP/fixtures/$dir/extension.conf" <<EOF
id=$id
name=Command Fixture
version=1.0.0
api_version=1
entrypoint=extension.zsh
EOF
    print -r -- "$body" > "$TMP/fixtures/$dir/extension.zsh"
}

command_fixture cmdowner test.cmdowner '
cze_test_cmdowner____command() { print CMD_OWNER_OK; }
cze_test_cmdowner____activate() {
    cze_register_command cmd-shared cze_test_cmdowner____command
}'

# Registers its own command first, then collides on the shared name.
command_fixture cmdthief test.cmdthief '
cze_test_cmdthief____own() { print CMD_THIEF_OWN; }
cze_test_cmdthief____command() { print CMD_THIEF_STOLE; }
cze_test_cmdthief____activate() {
    cze_register_command cmd-thief-own cze_test_cmdthief____own || return 1
    cze_register_command cmd-shared cze_test_cmdthief____command
}'

cze_find_extensions

CMD_OWNER_STATUS=0
cze_load test.cmdowner >/dev/null 2>&1 || CMD_OWNER_STATUS=$?
assert "first extension registers the shared command name" \
    test "$CMD_OWNER_STATUS" -eq 0 -a "$(cmd-shared)" = CMD_OWNER_OK

CMD_THIEF_STATUS=0
cze_load test.cmdthief >/dev/null 2>&1 || CMD_THIEF_STATUS=$?

assert "second extension cannot take a registered command name" \
    test "$CMD_THIEF_STATUS" -ne 0 -a "${CZE_STATE[test.cmdthief]-}" = failed
assert "the failed load reports an activation failure" \
    test "$CZE_LOAD_ERROR" = "Activation failed: test.cmdthief"
assert "partial rollback removes the earlier command shim" \
    test "${+functions[cmd-thief-own]}" -eq 0
assert "partial rollback clears the earlier command registration" \
    test -z "${CZE_CMD[cmd-thief-own]-}"
assert "rollback keeps the first owner's registration" \
    test "${CZE_CMD_OWNER[cmd-shared]-}" = test.cmdowner
assert "rollback keeps the first owner's command callable" \
    test "$(cmd-shared)" = CMD_OWNER_OK

cze_deactivate test.cmdowner >/dev/null 2>&1
assert "owner deactivation removes the shared command shim" \
    test "${+functions[cmd-shared]}" -eq 0

# 14. Programs on $PATH may be wrapped: only shell names are protected.
mkdir -p "$TMP/bin"
print -r -- '#!/bin/sh
echo PATH_PROGRAM' > "$TMP/bin/cze-path-tool"
chmod +x "$TMP/bin/cze-path-tool"
path=("$TMP/bin" $path)
rehash

cze_test_pathwrap____command() { print PATH_WRAPPED; }

CZE_CURRENT="test.pathwrap"
PATH_WRAP_STATUS=0
cze_register_command cze-path-tool cze_test_pathwrap____command ||
    PATH_WRAP_STATUS=$?
CZE_CURRENT=""

assert "a command may wrap a program on PATH" \
    test "$PATH_WRAP_STATUS" -eq 0 -a "$(cze-path-tool)" = PATH_WRAPPED

cze_unregister_owned_commands test.pathwrap
assert "removing the wrapper restores the PATH program" \
    test "$(cze-path-tool)" = PATH_PROGRAM
path=("${(@)path:#$TMP/bin}")

# 15. An extension that is no longer active leaves no lifecycle functions.
# lifecycle_left NS: print the lifecycle functions still defined for NS.
lifecycle_left() {
    local ns="$1" fn
    local -a left
    for fn in initialize activate deactivate cleanup; do
        (( ${+functions[${ns}__$fn]} )) && left+=("$fn")
    done
    print -r -- "${(j: :)left}"
}

typeset -gi LC_ACTIVATIONS=0
command_fixture lcfull test.lcfull '
cze_test_lcfull____command() { print LC_OK; }
cze_test_lcfull____initialize() { :; }
cze_test_lcfull____activate() {
    (( LC_ACTIVATIONS++ ))
    cze_register_command lc-full cze_test_lcfull____command
}
cze_test_lcfull____deactivate() { :; }
cze_test_lcfull____cleanup() { :; }'

command_fixture lcinitfail test.lcinitfail '
cze_test_lcinitfail____initialize() { return 1; }
cze_test_lcinitfail____activate() { :; }
cze_test_lcinitfail____cleanup() { :; }'

command_fixture lcactfail test.lcactfail '
cze_test_lcactfail____activate() { return 1; }
cze_test_lcactfail____deactivate() { :; }
cze_test_lcactfail____cleanup() { :; }'

command_fixture lcdeactfail test.lcdeactfail '
cze_test_lcdeactfail____activate() { :; }
cze_test_lcdeactfail____deactivate() { return 1; }
cze_test_lcdeactfail____cleanup() { :; }'

command_fixture lccleanfail test.lccleanfail '
cze_test_lccleanfail____activate() { :; }
cze_test_lccleanfail____cleanup() { return 1; }'

command_fixture lcentryfail test.lcentryfail '
cze_test_lcentryfail____activate() { :; }
cze_test_lcentryfail____cleanup() { :; }
return 1'

command_fixture lcother test.lcother '
cze_test_lcother____activate() { :; }
cze_test_lcother____cleanup() { :; }'

cze_find_extensions
cze_load test.lcother >/dev/null 2>&1
cze_load test.lcfull >/dev/null 2>&1

assert "an active extension keeps its lifecycle functions" \
    test "$(lifecycle_left cze_test_lcfull__)" = "initialize activate deactivate cleanup"

cze_deactivate test.lcfull >/dev/null 2>&1
assert "deactivation removes all four lifecycle functions" \
    test -z "$(lifecycle_left cze_test_lcfull__)"
assert "deactivation leaves the extension's other functions to its cleanup" \
    test "${+functions[cze_test_lcfull____command]}" -eq 1
assert "other active extensions keep their lifecycle functions" \
    test "$(lifecycle_left cze_test_lcother__)" = "activate cleanup"

LC_RELOAD_STATUS=0
cze_load test.lcfull >/dev/null 2>&1 || LC_RELOAD_STATUS=$?
assert "an extension reloads after its lifecycle functions were removed" \
    test "$LC_RELOAD_STATUS" -eq 0 -a "$LC_ACTIVATIONS" -eq 2
assert "reloading defines the lifecycle functions again" \
    test "$(lifecycle_left cze_test_lcfull__)" = "initialize activate deactivate cleanup"
assert "the reloaded extension's command works" test "$(lc-full)" = LC_OK
cze_deactivate test.lcfull >/dev/null 2>&1

cze_load test.lcinitfail >/dev/null 2>&1
assert "initialization rollback removes the lifecycle functions" \
    test "${CZE_STATE[test.lcinitfail]-}" = failed -a \
        -z "$(lifecycle_left cze_test_lcinitfail__)"

cze_load test.lcactfail >/dev/null 2>&1
assert "activation rollback removes the lifecycle functions" \
    test "${CZE_STATE[test.lcactfail]-}" = failed -a \
        -z "$(lifecycle_left cze_test_lcactfail__)"

cze_load test.lcentryfail >/dev/null 2>&1
assert "a failed entrypoint leaves no lifecycle functions" \
    test "${CZE_STATE[test.lcentryfail]-}" = failed -a \
        -z "$(lifecycle_left cze_test_lcentryfail__)"

cze_load test.lcdeactfail >/dev/null 2>&1
LC_DEACT_STATUS=0
cze_deactivate test.lcdeactfail >/dev/null 2>&1 || LC_DEACT_STATUS=$?
assert "a failed deactivate hook keeps the extension active" \
    test "$LC_DEACT_STATUS" -ne 0 -a "${CZE_STATE[test.lcdeactfail]-}" = active
assert "a failed deactivate hook keeps the lifecycle functions for a retry" \
    test "$(lifecycle_left cze_test_lcdeactfail__)" = "activate deactivate cleanup"

cze_load test.lccleanfail >/dev/null 2>&1
cze_deactivate test.lccleanfail >/dev/null 2>&1
assert "a cleanup failure during deactivation still removes them" \
    test "${CZE_STATE[test.lccleanfail]-}" = failed -a \
        -z "$(lifecycle_left cze_test_lccleanfail__)"

cze_deactivate test.lcother >/dev/null 2>&1

# 16. zle widgets: new widgets, wrapping existing ones, and putting them
# back on unload (or leaving a pass-through when wrapped again on top).
zmodload zsh/zle

typeset -g WRAP_PREV="" WRAP_ARGS=""
command_fixture wnew test.wnew '
cze_test_wnew____widget() { print WNEW_OK; }
cze_test_wnew____activate() {
    cze_register_widget cze-test-widget cze_test_wnew____widget
}
cze_test_wnew____cleanup() { unfunction cze_test_wnew____widget; }'

command_fixture wwrap test.wwrap '
cze_test_wwrap____accept() { WRAP_PREV="$CZE_PREVIOUS_WIDGET"; WRAP_ARGS="$*"; }
cze_test_wwrap____activate() {
    cze_register_widget accept-line cze_test_wwrap____accept
}
cze_test_wwrap____cleanup() { unfunction cze_test_wwrap____accept; }'

command_fixture wthief test.wthief '
cze_test_wthief____accept() { :; }
cze_test_wthief____activate() {
    cze_register_widget accept-line cze_test_wthief____accept
}'

# Wraps a widget, then fails: the wrap must be undone.
command_fixture wactfail test.wactfail '
cze_test_wactfail____accept() { :; }
cze_test_wactfail____activate() {
    cze_register_widget accept-line cze_test_wactfail____accept || return 1
    return 1
}'

command_fixture winitfail test.winitfail '
cze_test_winitfail____w() { :; }
cze_test_winitfail____initialize() {
    cze_register_widget cze-test-init-widget cze_test_winitfail____w || return 1
    return 1
}'

command_fixture wbad test.wbad '
cze_test_wbad____w() { :; }
cze_test_wbad____activate() { cze_register_widget "$WBAD_NAME" "$WBAD_FN"; }'

contains() { [[ "$1" == *"$2"* ]]; }
lacks() { [[ "$1" != *"$2"* ]]; }

# widget_fn WIDGET: the function a user-defined widget runs.
widget_fn() { print -r -- "${${widgets[$1]-}#user:}"; }

cze_find_extensions
ACCEPT_BEFORE="${widgets[accept-line]-}"

cze_load test.wnew >/dev/null 2>&1
assert "a new widget can be registered" \
    test "${CZE_STATE[test.wnew]-}" = active -a -n "${widgets[cze-test-widget]-}"
assert "the new widget runs the extension's function" \
    test "$("$(widget_fn cze-test-widget)")" = WNEW_OK
assert "the new widget is owned by its extension" \
    test "${CZE_WIDGET_OWNER[cze-test-widget]-}" = test.wnew
W_TRAMP="$(widget_fn cze-test-widget)"
cze_deactivate test.wnew >/dev/null 2>&1
assert "unloading deletes a widget it created" \
    test -z "${widgets[cze-test-widget]-}"
assert "unloading removes the widget's trampoline function" \
    test "${+functions[$W_TRAMP]}" -eq 0
assert "unloading forgets the widget's owner" \
    test -z "${CZE_WIDGET_OWNER[cze-test-widget]-}"

cze_load test.wwrap >/dev/null 2>&1
assert "an existing widget can be wrapped" \
    test "${CZE_STATE[test.wwrap]-}" = active -a "${widgets[accept-line]-}" != "$ACCEPT_BEFORE"
W_TRAMP="$(widget_fn accept-line)"
"$W_TRAMP" one two
assert "the wrapper gets the arguments" test "$WRAP_ARGS" = "one two"
assert "the wrapper is told the previous widget in CZE_PREVIOUS_WIDGET" \
    test -n "$WRAP_PREV" -a "${widgets[$WRAP_PREV]-}" = "$ACCEPT_BEFORE"
assert "CZE_PREVIOUS_WIDGET is local to the call" \
    test "${+CZE_PREVIOUS_WIDGET}" -eq 0
W_PREV="$WRAP_PREV"

cze_load test.wthief >/dev/null 2>&1
assert "a second extension cannot take a widget another owns" \
    test "${CZE_STATE[test.wthief]-}" = failed
assert "the collision leaves the first wrapper in place" \
    test "$(widget_fn accept-line)" = "$W_TRAMP"

cze_deactivate test.wwrap >/dev/null 2>&1
assert "unloading restores the wrapped widget exactly" \
    test "${widgets[accept-line]-}" = "$ACCEPT_BEFORE"
assert "unloading deletes the saved copy" test -z "${widgets[$W_PREV]-}"
assert "unloading removes the wrapper's trampoline" \
    test "${+functions[$W_TRAMP]}" -eq 0

# Another plugin wraps accept-line on top of ours, as zsh-autosuggestions
# does: unloading must keep its chain working.
cze_load test.wwrap >/dev/null 2>&1
W_TRAMP="$(widget_fn accept-line)"
other_accept() { :; }
zle -A accept-line other-saved-accept-line
zle -N accept-line other_accept
cze_deactivate test.wwrap >/dev/null 2>&1
assert "unloading under another wrapper succeeds" \
    test "${CZE_STATE[test.wwrap]-}" != active -a "${CZE_STATE[test.wwrap]-}" != failed
assert "the other plugin's wrapper stays on top" \
    test "${widgets[accept-line]-}" = "user:other_accept"
assert "its saved copy still runs our trampoline" \
    test "${widgets[other-saved-accept-line]-}" = "user:$W_TRAMP"
assert "the trampoline is left as a pass-through to the previous widget" \
    contains "${functions[$W_TRAMP]-}" "zle "
assert "the pass-through no longer calls the extension" \
    lacks "${functions[$W_TRAMP]-}" "cze_test_wwrap____accept"
assert "the pass-through is recorded for cze status" \
    test "${CZE_WIDGET_STUB[test.wwrap:accept-line]-}" = "$W_TRAMP"

cze_load test.wwrap >/dev/null 2>&1
assert "the extension loads again over a pass-through" \
    test "${CZE_STATE[test.wwrap]-}" = active -a "$(widget_fn accept-line)" != other_accept
assert "the new wrapper has its own trampoline" \
    test "$(widget_fn accept-line)" != "$W_TRAMP" -a "${+functions[$W_TRAMP]}" -eq 1
cze_deactivate test.wwrap >/dev/null 2>&1
assert "unloading it again restores the other plugin's wrapper" \
    test "${widgets[accept-line]-}" = "user:other_accept"
zle -A other-saved-accept-line accept-line
zle -D other-saved-accept-line
unfunction "$W_TRAMP"
zle -A .accept-line accept-line

cze_load test.wactfail >/dev/null 2>&1
assert "an activation failure undoes a widget wrap" \
    test "${CZE_STATE[test.wactfail]-}" = failed -a "${widgets[accept-line]-}" = "$ACCEPT_BEFORE"
assert "the failed wrap leaves no owner" test -z "${CZE_WIDGET_OWNER[accept-line]-}"

cze_load test.winitfail >/dev/null 2>&1
assert "an initialization failure deletes a widget it created" \
    test "${CZE_STATE[test.winitfail]-}" = failed -a -z "${widgets[cze-test-init-widget]-}"

# wbad_try NAME FN: load test.wbad registering widget NAME with FN and
# print the load error.
wbad_try() {
    WBAD_NAME="$1" WBAD_FN="$2"
    CZE_STATE[test.wbad]=""
    cze_load test.wbad >/dev/null 2>&1
    print -r -- "$CZE_LOAD_ERROR"
}
typeset -g WBAD_NAME="" WBAD_FN=""
assert "a widget name starting with a dot is refused" \
    contains "$(wbad_try .accept-line cze_test_wbad____w)" "Activation failed"
assert "a widget name with a space is refused" \
    test "$(wbad_try 'bad name' cze_test_wbad____w; print -r -- ${+widgets[bad name]})" = $'Activation failed: test.wbad\n0'
assert "a widget function outside the namespace is refused" \
    test "$(wbad_try cze-test-w2 other_accept; print -r -- ${+widgets[cze-test-w2]})" = $'Activation failed: test.wbad\n0'
assert "an undefined widget function is refused" \
    test "$(wbad_try cze-test-w3 cze_test_wbad____nope; print -r -- ${+widgets[cze-test-w3]})" = $'Activation failed: test.wbad\n0'

WOUT_STATUS=0
CZE_CURRENT="" cze_register_widget cze-test-w4 other_accept 2>/dev/null || WOUT_STATUS=$?
assert "widget registration outside an extension is refused" \
    test "$WOUT_STATUS" -ne 0 -a "$CZE_LOAD_ERROR" = "Widget registration outside extension context"

assert "accept-line is back to what it was" \
    test "${widgets[accept-line]-}" = "$ACCEPT_BEFORE"

print "\n================================="
print "Passed: $PASS"
print "Failed: $FAIL"
print "================================="

(( FAIL == 0 )) || exit 1
