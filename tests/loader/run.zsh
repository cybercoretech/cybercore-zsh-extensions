#!/usr/bin/env zsh
# Loader (cybercore-zsh.plugin.zsh) and `cze` CLI tests.
# Every scenario runs in a fresh, hermetic zsh with a scratch HOME/ZDOTDIR.

setopt NO_UNSET

ROOT="${0:A:h}"
REPO="${ROOT:h:h}"
PLUGIN="$REPO/cybercore-zsh.plugin.zsh"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT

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

contains() { [[ "$1" == *"$2"* ]]; }
lacks() { [[ "$1" != *"$2"* ]]; }

# fixture ROOT ID BODY [DEPENDENCY...]
fixture() {
    local root="$1" id="$2" body="$3" dep
    shift 3

    mkdir -p "$TMP/$root/$id"
    {
        print "id=$id"
        print "name=Fixture $id"
        print "version=1.0.0"
        print "api_version=1"
        print "entrypoint=extension.zsh"
        for dep in "$@"; do
            print "dependency.required=$dep"
        done
    } > "$TMP/$root/$id/extension.conf"
    print -r -- "$body" > "$TMP/$root/$id/extension.zsh"
}

fixture ext alpha '
typeset -gi ALPHA_ACTIVATIONS=${ALPHA_ACTIVATIONS:-0}
cze_alpha____command() { print ALPHA_OK; }
cze_alpha____activate() {
    (( ALPHA_ACTIVATIONS++ ))
    cze_register_command alpha-cmd cze_alpha____command
}'

fixture ext beta '
cze_beta____command() { print BETA_OK; }
cze_beta____activate() {
    cze_register_command beta-cmd cze_beta____command
}' alpha

fixture ext broken '
cze_broken____activate() { return 1; }'

# Invalid: no version field.
mkdir -p "$TMP/ext/badmanifest"
print -l 'id=badmanifest' 'name=Bad' 'api_version=1' \
    'entrypoint=extension.zsh' > "$TMP/ext/badmanifest/extension.conf"

# Same ID in a later root: hidden by ext/alpha.
fixture ext2 alpha '
cze_alpha____activate() { :; }'

# A root with nothing wrong in it.
fixture clean alpha '
cze_alpha____command() { print CLEAN_ALPHA_OK; }
cze_alpha____activate() {
    cze_register_command alpha-cmd cze_alpha____command
}'

mkdir -p "$TMP/home"

# zrun SCRIPT: run SCRIPT in a hermetic `zsh -f`; stdout+stderr in OUT,
# exit status in RC. SCRIPT usually sets CZE_* and sources $PLUGIN.
typeset -g OUT=""
typeset -gi RC=0
zrun() {
    OUT="$(env -i HOME="$TMP/home" ZDOTDIR="$TMP/home" PATH="$PATH" \
        TERM=dumb TMP="$TMP" PLUGIN="$PLUGIN" \
        zsh -f -c "setopt NO_UNSET; $1" 2>&1)"
    RC=$?
}

STD='CZE_PATH="$TMP/ext:$TMP/ext2"'

# 1. Loader: nothing loads without configuration.
zrun "$STD; source \"\$PLUGIN\"; print states=\${#CZE_STATE}"
assert "sourcing with CZE_ENABLED unset succeeds" test "$RC" -eq 0
assert "nothing loads when CZE_ENABLED is unset" \
    test "$OUT" = "states=0"

zrun "$STD; CZE_ENABLED=(); source \"\$PLUGIN\"; print states=\${#CZE_STATE}"
assert "nothing loads when CZE_ENABLED is empty" \
    test "$OUT" = "states=0"

zrun "unset CZE_PATH; source \"\$PLUGIN\"; print -r -- \"\$CZE_PATH\""
assert "CZE_PATH defaults to the repository extensions directory" \
    test "$OUT" = "$REPO/extensions"

zrun "CZE_PATH=\"\$TMP/clean\"; source \"\$PLUGIN\"; print -r -- \"\$CZE_PATH\""
assert "an explicit CZE_PATH is kept" test "$OUT" = "$TMP/clean"

# 2. Loader: enabled extensions load and their commands work.
zrun "$STD; CZE_ENABLED=(alpha); source \"\$PLUGIN\"; alpha-cmd
print state=\${CZE_STATE[alpha]}"
assert "an enabled extension is active after sourcing" \
    contains "$OUT" "state=active"
assert "an enabled extension's command is callable" \
    contains "$OUT" "ALPHA_OK"

zrun "$STD; CZE_ENABLED='alpha beta'; source \"\$PLUGIN\"
print \${CZE_STATE[alpha]}-\${CZE_STATE[beta]}"
assert "CZE_ENABLED may be a space-separated string" \
    test "$OUT" = "active-active"

zrun "$STD; CZE_ENABLED=(beta); source \"\$PLUGIN\"; print \${CZE_STATE[alpha]}"
assert "dependencies of an enabled extension are loaded" \
    test "$OUT" = "active"

# 3. Loader: failures are reported and never stop the others.
zrun "$STD; CZE_ENABLED=(missing broken alpha); source \"\$PLUGIN\"
print rc=\$? alpha=\${CZE_STATE[alpha]}"
assert "sourcing succeeds even when enabled extensions fail" \
    contains "$OUT" "rc=0"
assert "a missing extension is reported on one line" \
    contains "$OUT" "cze: missing: Extension not found: missing"
assert "a failing extension is reported on one line" \
    contains "$OUT" "cze: broken: Activation failed: broken"
assert "extensions after a failure still load" \
    contains "$OUT" "alpha=active"

zrun "$STD; CZE_ENABLED=(alpha); source \"\$PLUGIN\"; source \"\$PLUGIN\"
print n=\$ALPHA_ACTIVATIONS"
assert "sourcing the plugin twice does not activate twice" \
    test "$OUT" = "n=1"

# 4. cze list / status / help / unknown commands.
zrun "$STD; CZE_ENABLED=(alpha); source \"\$PLUGIN\"; cze list"
assert "cze list succeeds" test "$RC" -eq 0
assert "cze list shows active extensions" \
    contains "$OUT" "alpha"
assert "cze list shows each state" \
    [ -n "$(print -r -- "$OUT" | grep -E '^beta +inactive ')" ]
assert "cze list shows the extension directory" \
    contains "$OUT" "$TMP/ext/alpha"
assert "cze list omits invalid manifests" \
    lacks "$OUT" "badmanifest"

zrun "CZE_PATH=\"\$TMP/none\"; source \"\$PLUGIN\"; cze list"
assert "cze list explains when nothing is found" \
    contains "$OUT" "No extensions found"

zrun "$STD; CZE_ENABLED=(broken); source \"\$PLUGIN\" 2>/dev/null
cze status broken"
assert "cze status shows a failed state" contains "$OUT" "broken: failed"
assert "cze status shows the last error" \
    contains "$OUT" "error: Activation failed: broken"

zrun "$STD; source \"\$PLUGIN\"; cze status nosuch"
assert "cze status rejects unknown extensions" test "$RC" -eq 1

zrun "$STD; CZE_ENABLED=(alpha); source \"\$PLUGIN\"; cze status"
assert "cze status without arguments shows known extensions" \
    contains "$OUT" "alpha: active"

zrun "$STD; source \"\$PLUGIN\"; cze help"
assert "cze help succeeds" test "$RC" -eq 0
assert "cze help lists the subcommands" \
    contains "$OUT" "doctor"

zrun "$STD; source \"\$PLUGIN\"; cze bogus"
assert "an unknown subcommand exits 2" test "$RC" -eq 2
assert "an unknown subcommand is named" \
    contains "$OUT" "cze: unknown command: bogus"

# 5. cze load / unload.
zrun "$STD; source \"\$PLUGIN\"; cze load beta; print rc=\$?; beta-cmd"
assert "cze load succeeds" contains "$OUT" "rc=0"
assert "cze load reports what it loaded" contains "$OUT" "loaded beta"
assert "cze load makes the command callable" contains "$OUT" "BETA_OK"

zrun "$STD; source \"\$PLUGIN\"; cze load"
assert "cze load without an ID exits 2" test "$RC" -eq 2

zrun "$STD; source \"\$PLUGIN\"; cze load broken alpha; print rc=\$?
print alpha=\${CZE_STATE[alpha]}; cze status broken"
assert "cze load exits 1 when any extension fails" contains "$OUT" "rc=1"
assert "cze load names the failure" \
    contains "$OUT" "cze: broken: Activation failed: broken"
assert "cze load continues after a failure" contains "$OUT" "alpha=active"
assert "cze load records the error for cze status" \
    contains "$OUT" "error: Activation failed: broken"

zrun "$STD; source \"\$PLUGIN\"; cze load alpha
mkdir -p \"\$TMP/ext/late\"
print -l id=late name=Late version=1 api_version=1 entrypoint=extension.zsh \
    > \"\$TMP/ext/late/extension.conf\"
: > \"\$TMP/ext/late/extension.zsh\"
cze load late; print rc=\$? state=\${CZE_STATE[late]} alpha=\${CZE_STATE[alpha]}"
rm -rf "$TMP/ext/late"
assert "cze load finds an extension added after startup" \
    contains "$OUT" "rc=0 state=active"
assert "rescanning keeps already active extensions" \
    contains "$OUT" "alpha=active"

zrun "$STD; CZE_ENABLED=(beta); source \"\$PLUGIN\"
cze unload alpha; print rc=\$?"
assert "cze unload refuses a dependency in use" contains "$OUT" "rc=1"
assert "cze unload names the active dependent" \
    contains "$OUT" "active dependents: beta"

zrun "$STD; CZE_ENABLED=(beta); source \"\$PLUGIN\"
cze unload beta alpha; print rc=\$? \${CZE_STATE[alpha]}-\${CZE_STATE[beta]}
whence -w alpha-cmd || print no-alpha-cmd"
assert "cze unload deactivates in the given order" \
    contains "$OUT" "rc=0 inactive-inactive"
assert "cze unload reports what it unloaded" \
    contains "$OUT" "unloaded alpha"
assert "cze unload removes the extension's command" \
    contains "$OUT" "no-alpha-cmd"

zrun "$STD; source \"\$PLUGIN\"; cze unload"
assert "cze unload without an ID exits 2" test "$RC" -eq 2

# 6. cze doctor.
zrun "CZE_PATH=\"\$TMP/clean\"; CZE_ENABLED=(alpha); source \"\$PLUGIN\"
cze doctor"
assert "cze doctor exits 0 when nothing is wrong" test "$RC" -eq 0
assert "cze doctor says so" contains "$OUT" "no problems found"

zrun "CZE_PATH=\"\$TMP/gone:\$TMP/ext:\$TMP/ext2\"
CZE_ENABLED=(alpha nosuch broken); source \"\$PLUGIN\" 2>/dev/null
cze doctor"
assert "cze doctor exits 1 when it finds problems" test "$RC" -eq 1
assert "cze doctor reports a missing CZE_PATH root" \
    contains "$OUT" "CZE_PATH root not found: $TMP/gone"
assert "cze doctor reports an invalid manifest" \
    contains "$OUT" "invalid manifest: $TMP/ext/badmanifest/extension.conf: Manifest missing required field: version"
assert "cze doctor reports a hidden duplicate ID" \
    contains "$OUT" "alpha: $TMP/ext2/alpha is hidden by $TMP/ext/alpha"
assert "cze doctor reports an enabled ID that was not found" \
    contains "$OUT" "enabled extension not found: nosuch"
assert "cze doctor reports an enabled extension that failed" \
    contains "$OUT" "broken: failed to load: Activation failed: broken"

zrun "CZE_PATH=\"\"; source \"\$PLUGIN\"; cze doctor"
assert "cze doctor warns about an empty CZE_PATH" \
    contains "$OUT" "CZE_PATH is empty"

zrun "$STD; CZE_ENABLED=(alpha); source \"\$PLUGIN\"
before=\"\${(kv)CZE_DIR} \${(kv)CZE_STATE}\"
cze doctor >/dev/null
after=\"\${(kv)CZE_DIR} \${(kv)CZE_STATE}\"
[[ \$before == \$after ]] && print unchanged"
assert "cze doctor does not change discovery or state" \
    test "$OUT" = "unchanged"

# 7. A real interactive start-up from a scratch ZDOTDIR.
cat > "$TMP/home/.zshenv" <<'EOF'
unsetopt GLOBAL_RCS
EOF
cat > "$TMP/home/.zshrc" <<EOF
CZE_PATH="$TMP/clean"
CZE_ENABLED=(alpha)
source "$PLUGIN"
EOF

OUT="$(env -i HOME="$TMP/home" ZDOTDIR="$TMP/home" PATH="$PATH" TERM=dumb \
    zsh -i -c 'alpha-cmd; whence -w cze' 2>&1)"
RC=$?
assert "interactive start-up succeeds" test "$RC" -eq 0
assert "interactive start-up loads enabled extensions" \
    contains "$OUT" "CLEAN_ALPHA_OK"
assert "interactive start-up defines cze" \
    contains "$OUT" "cze: function"
assert "interactive start-up prints nothing else" \
    test "$OUT" = $'CLEAN_ALPHA_OK\ncze: function'

# 8. The user's shell options are never changed.
# OPTS: snapshot the options that are on, so each check can compare.
OPTS='o() { setopt | sort | tr "\n" " "; }; before="$(o)"'
SAME='after="$(o)"; [[ "$before" == "$after" ]] && print same ||
    print -r -- "before: $before" "after: $after"'

zrun "$OPTS; $STD; source \"\$PLUGIN\"; $SAME"
assert "sourcing the plugin leaves the shell's options unchanged" \
    test "$OUT" = "same"

zrun "$OPTS; $STD; CZE_ENABLED=(missing broken badmanifest beta)
source \"\$PLUGIN\" 2>/dev/null; $SAME"
assert "loading enabled extensions, failures too, leaves options unchanged" \
    test "$OUT" = "same"

zrun "$OPTS; $STD; source \"\$PLUGIN\"
{ cze load beta; cze unload beta; cze unload alpha; cze list; cze status alpha
cze doctor; cze help; cze nope; } >/dev/null 2>&1; $SAME"
assert "cze load, unload, list, status, doctor and help leave options unchanged" \
    test "$OUT" = "same"

zrun "$OPTS; $STD; source \"\$PLUGIN\"; print -r -- HEAD^ x~y; $SAME"
assert "HEAD^ and x~y stay plain words after sourcing the plugin" \
    test "$OUT" = $'HEAD^ x~y\nsame'

# 9. Widgets: cze status reports a pass-through, and a real line editor
# runs a wrapped accept-line.
fixture wid gate '
cze_gate____accept() {
    print -r -- "$BUFFER" >> "$GATE_LOG"
    if [[ "$BUFFER" == *BLOCKME* ]]; then
        BUFFER=""
        return 0
    fi
    zle "$CZE_PREVIOUS_WIDGET" -- "$@"
}
cze_gate____activate() { cze_register_widget accept-line cze_gate____accept; }
cze_gate____cleanup() { unfunction cze_gate____accept; }'

zrun "CZE_PATH=\"\$TMP/wid\"; CZE_ENABLED=(gate); source \"\$PLUGIN\"
other() { :; }; zle -A accept-line other-saved; zle -N accept-line other
cze unload gate; cze status gate"
assert "unloading under another plugin's wrapper succeeds" \
    contains "$OUT" "gate: inactive"
assert "cze status reports the pass-through left in accept-line" \
    contains "$OUT" "widget accept-line: pass-through left (wrapped again by another plugin)"

zrun "CZE_PATH=\"\$TMP/wid\"; CZE_ENABLED=(gate); source \"\$PLUGIN\"
cze unload gate; cze status gate"
assert "a clean unload reports no pass-through" \
    test "$OUT" = $'unloaded gate\ngate: inactive'

if zmodload zsh/zpty 2>/dev/null; then
    mkdir -p "$TMP/zpty"
    cat > "$TMP/zpty/.zshrc" <<EOF
PS1='> '
GATE_LOG="$TMP/gate.log"
CZE_PATH="$TMP/wid"
CZE_ENABLED=(gate)
source "$PLUGIN"
EOF
    : > "$TMP/gate.log"

    typeset -g ZOUT=""
    # zpty_expect TEXT: read the session until TEXT appears, 10 s at most.
    zpty_expect() {
        local chunk
        local -i deadline=$(( SECONDS + 10 ))
        while (( SECONDS < deadline )); do
            if zpty -r -t ZT chunk 2>/dev/null; then
                ZOUT+="$chunk"
                [[ "$ZOUT" == *"$1"* ]] && return 0
            else
                sleep 0.05
            fi
        done
        return 1
    }

    zpty ZT "env -i HOME=\"$TMP/zpty\" ZDOTDIR=\"$TMP/zpty\" PATH=\"$PATH\" TERM=xterm zsh -i"
    # Warm up: input sent before the line editor is reading can be lost,
    # and the prompt has no newline to wait for, so resend a command until
    # its output comes back (10 s at most).
    local -i warm_deadline=$(( SECONDS + 10 ))
    local warm_chunk
    while (( SECONDS < warm_deadline )) && [[ "$ZOUT" != *ready-1* ]]; do
        zpty -w ZT 'print ready-$((0+1))'
        local -i warm_try=$(( SECONDS + 1 ))
        while (( SECONDS < warm_try )) && [[ "$ZOUT" != *ready-1* ]]; do
            if zpty -r -t ZT warm_chunk 2>/dev/null; then
                ZOUT+="$warm_chunk"
            else
                sleep 0.05
            fi
        done
    done

    ZOUT=""
    zpty -w ZT 'print ran-$((40+2))'
    zpty_expect 'ran-42'
    assert "Enter in a real line editor runs the command through the wrapper" \
        contains "$ZOUT" "ran-42"
    assert "the wrapper saw the command line" \
        contains "$(<$TMP/gate.log)" 'print ran-$((40+2))'

    ZOUT=""
    zpty -w ZT 'print BLOCKME-$((1+1))'
    zpty -w ZT 'print after-$((2+2))'
    zpty_expect 'after-4'
    assert "a wrapper that does not pass the line on stops the command" \
        lacks "$ZOUT" "BLOCKME-2"

    ZOUT=""
    zpty -w ZT 'cze unload gate; print unloaded-$((3+3))'
    zpty_expect 'unloaded-6'
    : > "$TMP/gate.log"
    ZOUT=""
    zpty -w ZT 'print BLOCKME-$((5+5))'
    zpty_expect 'BLOCKME-10'
    assert "after unload Enter runs commands without the wrapper" \
        contains "$ZOUT" "BLOCKME-10"
    assert "after unload the wrapper is no longer called" \
        test ! -s "$TMP/gate.log"

    zpty -w ZT 'exit'
    zpty -d ZT 2>/dev/null
else
    print "SKIP: zsh/zpty not available; no line-editor tests"
fi

print "\n================================="
print "Passed: $PASS"
print "Failed: $FAIL"
print "================================="

(( FAIL == 0 )) || exit 1
