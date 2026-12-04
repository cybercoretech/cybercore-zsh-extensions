#!/usr/bin/env zsh
# Extensions migrated to API v1, tested through the real loader.
# Every scenario runs in a fresh, hermetic zsh with a scratch HOME.

setopt NO_UNSET

ROOT="${0:A:h}"
REPO="${ROOT:h:h}"
PLUGIN="$REPO/cybercore-zsh.plugin.zsh"
EXT="$REPO/extensions"
TMP="$(mktemp -d)" || exit 1
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/home"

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

# zrun SCRIPT: hermetic `zsh -f`; output in OUT, status in RC.
# zsh/datetime is loaded as most interactive setups do: notify-on-long
# relies on EPOCHSECONDS without loading it itself.
typeset -g OUT=""
typeset -gi RC=0
zrun() {
    OUT="$(cd "$TMP/home" && env -i HOME="$TMP/home" PATH="$PATH" TERM=dumb \
        PLUGIN="$PLUGIN" EXT="$EXT" CNOTE_DIR="$TMP/notes" \
        zsh -f -c "setopt NO_UNSET; zmodload zsh/datetime
CZE_PATH=\"\$EXT\"; $1" 2>&1)"
    RC=$?
}

# 1. Discovery.
zrun "source \"\$PLUGIN\"; cze list"
assert "zsh-note-pad is discovered" \
    contains "$OUT" "zsh-note-pad"
assert "zsh-notify-on-long is discovered" \
    contains "$OUT" "zsh-notify-on-long"

zrun "source \"\$PLUGIN\"; cze doctor"
assert "cze doctor finds no problems in the real extensions" \
    test "$RC" -eq 0

# 2. zsh-note-pad through the loader.
zrun "CZE_ENABLED=(zsh-note-pad); source \"\$PLUGIN\"
cnote add remember the milk; cnote list
print owner=\${CZE_CMD_OWNER[cnote]-}"
assert "note-pad loads without errors" lacks "$OUT" "cze:"
assert "cnote add works through the loader" contains "$OUT" "noted."
assert "cnote list shows the note" contains "$OUT" "remember the milk"
assert "cnote is owned by zsh-note-pad" \
    contains "$OUT" "owner=zsh-note-pad"

zrun "CZE_ENABLED=(zsh-note-pad); source \"\$PLUGIN\"
cze unload zsh-note-pad
whence -w cnote || print no-cnote
whence -w _cnote_file || print no-helper
cze load zsh-note-pad; cnote add again; cnote list"
assert "unloading note-pad removes cnote" contains "$OUT" "no-cnote"
assert "unloading note-pad removes its helper" contains "$OUT" "no-helper"
assert "note-pad loads again after unloading" \
    contains "$OUT" "loaded zsh-note-pad"
assert "cnote works after reloading" contains "$OUT" "again"

# Standalone use is unchanged.
zrun "source \"\$EXT/zsh-note-pad/note-pad.zsh\"; cnote add solo; cnote list"
assert "note-pad.zsh still works when sourced on its own" \
    contains "$OUT" "solo"

zrun "source \"\$EXT/zsh-note-pad/note-pad.zsh\"; source \"\$PLUGIN\"
cze load zsh-note-pad; print rc=\$?; cnote add kept; cnote list"
assert "loading after a standalone source is refused" contains "$OUT" "rc=1"
assert "the refusal explains the standalone conflict" \
    contains "$OUT" "cnote is already defined"
assert "the standalone cnote keeps working" contains "$OUT" "kept"

# 3. zsh-notify-on-long through the loader.
NS=cze_zsh_notify_on_long__

zrun "CZE_ENABLED=(zsh-notify-on-long); source \"\$PLUGIN\"
print pre=\${(j:,:)preexec_functions-} post=\${(j:,:)precmd_functions-}
cnl status"
assert "notify-on-long loads without errors" lacks "$OUT" "cze:"
assert "its preexec hook is registered through the API" \
    contains "$OUT" "pre=${NS}__preexec"
assert "its precmd hook is registered through the API" \
    contains "$OUT" "post=${NS}__precmd"
assert "the standalone hooks are not added" lacks "$OUT" "_cnl_p"
assert "cnl works through the loader" \
    contains "$OUT" "cnl: enabled, threshold 10s"

zrun "CZE_ENABLED=(zsh-notify-on-long); CNL_METHOD=bell
source \"\$PLUGIN\"
${NS}__preexec 'sleep 30'
CNL_START=\$(( EPOCHSECONDS - 20 ))
${NS}__precmd"
assert "a long command triggers a notification" \
    contains "$OUT" "'sleep 30' took 20s"

zrun "CZE_ENABLED=(zsh-notify-on-long); CNL_METHOD=bell
source \"\$PLUGIN\"
${NS}__preexec 'true'
${NS}__precmd; print quiet"
assert "a short command does not notify" test "$OUT" = quiet

zrun "CZE_ENABLED=(zsh-notify-on-long); CNL_DISABLE=1; source \"\$PLUGIN\"
print hooks=\${(j:,:)precmd_functions-}\${(j:,:)preexec_functions-}
cnl status"
assert "CNL_DISABLE=1 registers no hooks" contains "$OUT" $'hooks=\n'
assert "CNL_DISABLE=1 still provides cnl" \
    contains "$OUT" "cnl: disabled"

zrun "CZE_ENABLED=(zsh-notify-on-long); source \"\$PLUGIN\"
cze unload zsh-notify-on-long
print pre=\${(j:,:)preexec_functions-} post=\${(j:,:)precmd_functions-}
whence -w cnl || print no-cnl
whence -w _cnl_notify || print no-helper"
assert "unloading removes both hooks" contains "$OUT" $'pre= post=\n'
assert "unloading removes cnl" contains "$OUT" "no-cnl"
assert "unloading removes its helpers" contains "$OUT" "no-helper"

# Standalone use is unchanged.
zrun "source \"\$EXT/zsh-notify-on-long/notify-on-long.zsh\"
print pre=\${(j:,:)preexec_functions} post=\${(j:,:)precmd_functions}"
assert "notify-on-long.zsh still adds its own hooks when sourced alone" \
    test "$OUT" = "pre=_cnl_preexec post=_cnl_precmd"

zrun "source \"\$EXT/zsh-notify-on-long/notify-on-long.zsh\"
source \"\$PLUGIN\"; cze load zsh-notify-on-long; print rc=\$?
print post=\${(j:,:)precmd_functions}"
assert "loading after a standalone source is refused" contains "$OUT" "rc=1"
assert "the refusal explains the standalone conflict" \
    contains "$OUT" "cnl is already defined"
assert "the standalone hooks are left in place" \
    contains "$OUT" "post=_cnl_precmd"

# notify-on-long must load zsh/datetime itself: these shells do not.
# znodt SCRIPT: like zrun, without zmodload zsh/datetime or NO_UNSET.
znodt() {
    OUT="$(cd "$TMP/home" && env -i HOME="$TMP/home" PATH="$PATH" TERM=dumb \
        PLUGIN="$PLUGIN" EXT="$EXT" \
        zsh -f -c "CZE_PATH=\"\$EXT\"; CNL_METHOD=bell; $1" 2>&1)"
    RC=$?
}

znodt "source \"\$EXT/zsh-notify-on-long/notify-on-long.zsh\"
_cnl_preexec 'sleep 30'; (( CNL_START -= 20 )); _cnl_precmd"
assert "standalone: a long command notifies without zsh/datetime preloaded" \
    contains "$OUT" "'sleep 30' took 20s"

znodt "CZE_ENABLED=(zsh-notify-on-long); source \"\$PLUGIN\"
${NS}__preexec 'sleep 30'; (( CNL_START -= 20 )); ${NS}__precmd"
assert "loader: a long command notifies without zsh/datetime preloaded" \
    contains "$OUT" "'sleep 30' took 20s"

# 4. Both together.
zrun "CZE_ENABLED=(zsh-note-pad zsh-notify-on-long); source \"\$PLUGIN\"
cze status | grep ': active\$'"
assert "both pilots load together" \
    test "$OUT" = $'zsh-note-pad: active\nzsh-notify-on-long: active'

# 5. Command-only migrations, table driven.
# Row: id|command|standalone file|harmless offline invocation.
typeset -a COMMAND_ONLY
COMMAND_ONLY=(
    'zsh-alias-doctor|cad|alias-doctor.zsh|cad aliases'
    'zsh-command-summarizer|csum|command-summarizer.zsh|csum list'
    'zsh-commit-helper|cch|commit-helper.zsh|cch files'
    'zsh-commit-message-ai|ccmsg|commit-message-ai.zsh|ccmsg --heuristic'
    'zsh-conflict-resolver|ccr|conflict-resolver.zsh|ccr'
    'zsh-context-aware|cca|context-aware.zsh|cca'
    'zsh-doc-lookup|cdoc|doc-lookup.zsh|cdoc -l zsh'
    'zsh-edit-last|cel|edit-last.zsh|cel'
    'zsh-env-audit-schedule|ceas|env-audit-schedule.zsh|ceas path'
    'zsh-env-switch|cenv|env-switch.zsh|cenv path'
    'zsh-file-preview|zfp|file-preview.zsh|: > notes.txt; ZFP_EDITOR=echo zfp edit notes.txt'
    'zsh-history-scrub|chs|history-scrub.zsh|chs path'
    'zsh-intent-bridge|cib|intent-bridge.zsh|cib list Rust files'
    'zsh-log-summarizer|cls|log-summarizer.zsh|print -l ok "error: boom" ok > app.log; cls app.log'
    'zsh-man-pages|cman|man-pages.zsh|cman cze-no-such-command'
    'zsh-memory-lane|cml|memory-lane.zsh|cml save demo echo hi; cml show demo; cml recipes'
    "zsh-pipeline-explainer|cpe|pipeline-explainer.zsh|cpe 'ls -la | grep foo | wc -l'"
    'zsh-pr-helper|cpr|pr-helper.zsh|cpr; cpr commits'
    'zsh-process-peek|cpp|process-peek.zsh|cpp who x; cpp name; cpp bogus'
    'zsh-release-checklist|crc|release-checklist.zsh|crc'
    'zsh-safe-delete|zsd|safe-delete.zsh|zsd list; zsd restore x; zsd bogus'
    'zsh-session-continuity|csc|session-continuity.zsh|csc start demo; csc done step; csc show'
    'zsh-smart-alias|cali|smart-alias.zsh|cali check ls; cali bogus'
    'zsh-snippet-expander|csnip|snippet-expander.zsh|csnip add hi echo hi; csnipx -n hi there; csnip list'
    "zsh-time-trip|ctrip|time-trip.zsh|print -s 'echo alpha'; print -s 'echo beta'; { ctrip alpha; ctrip -n 2; } | sed -E 's/[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9:]+//'"
    'zsh-tldr|ctldr|tldr.zsh|ctldr tar; ctldr cze-no-such-page'
    'zsh-tmp-watcher|ctw|tmp-watcher.zsh|ctw -s -d .'
    'zsh-watch-output|cwatch|watch-output.zsh|cwatch no-such-file -- echo hi'
    'zsh-weather|cwx|weather.zsh|(path=(); cwx)'
    'zsh-worktree-helper|gwt|worktree-helper.zsh|gwt list; gwt bogus'
    'zsh-ssh-context|cssh|ssh-context.zsh|cssh path; cssh list; cssh bogus'
    'zsh-stash-manager|cstash|stash-manager.zsh|cstash list; cstash save; cstash bogus'
)

# zplain SCRIPT: hermetic zsh with default options (no NO_UNSET), run in
# a scratch directory outside any git repository, fresh HOME each time.
zplain() {
    rm -rf "$TMP/plainhome" "$TMP/work"
    mkdir -p "$TMP/plainhome" "$TMP/work"
    OUT="$(cd "$TMP/work" && env -i HOME="$TMP/plainhome" PATH="$PATH" \
        TERM=dumb PLUGIN="$PLUGIN" EXT="$EXT" \
        zsh -f -c "CZE_PATH=\"\$EXT\"; $1" 2>&1)"
    RC=$?
}

typeset -a ALL_IDS
for row in "${COMMAND_ONLY[@]}"; do
    IFS='|' read -r id cmd file invoke <<< "$row"
    ALL_IDS+=("$id")

    zplain "CZE_ENABLED=($id); source \"\$PLUGIN\"
print owner=\${CZE_CMD_OWNER[$cmd]-}"
    assert "$id loads without errors" lacks "$OUT" "cze:"
    assert "$id: $cmd is owned by $id" contains "$OUT" "owner=$id"

    zplain "source \"\$EXT/$id/$file\"; $invoke"
    STANDALONE="$OUT"
    zplain "CZE_ENABLED=($id); source \"\$PLUGIN\"; $invoke"
    assert "$id: '$invoke' prints the same as standalone" \
        test "$OUT" = "$STANDALONE"

    # Compare plain name arrays: ${(k)functions:|x} would compare bodies.
    # Allowed: add-zsh-hook only (zsh's own, autoloaded by the core).
    zplain "source \"\$PLUGIN\"; before=(\${(k)functions})
cze load $id >/dev/null; cze unload $id >/dev/null
after=(\${(k)functions}); left=(\${after:|before})
allowed=(add-zsh-hook); left=(\${left:|allowed})
print -r -- \"left=[\${(j: :)left}]\""
    assert "$id: unloading leaves no functions behind" \
        test "$OUT" = "left=[]"

    zplain "source \"\$EXT/$id/$file\"; source \"\$PLUGIN\"
cze load $id; print rc=\$?"
    assert "$id: loading after a standalone source is refused" \
        contains "$OUT" "$cmd is already defined"
done

zplain "CZE_ENABLED=(${ALL_IDS[*]}); source \"\$PLUGIN\"
cze status | grep -c ': active\$'"
assert "all command-only migrations load together" \
    test "$OUT" = "${#ALL_IDS[@]}"

# zsh-snippet-expander has a second command, csnipx.
zplain "CZE_ENABLED=(zsh-snippet-expander); source \"\$PLUGIN\"
print owner=\${CZE_CMD_OWNER[csnipx]-}"
assert "zsh-snippet-expander: csnipx is owned by zsh-snippet-expander" \
    contains "$OUT" "owner=zsh-snippet-expander"

zplain "csnipx() { :; }; source \"\$PLUGIN\"; cze load zsh-snippet-expander
print -r -- \"state=\${CZE_STATE[zsh-snippet-expander]-none} csnip=\${+functions[csnip]}\""
assert "zsh-snippet-expander: a user's own csnipx is refused" \
    contains "$OUT" "csnipx is already defined"
assert "zsh-snippet-expander: a refused load defines no csnip" \
    contains "$OUT" "csnip=0"

# zsh-worktree-helper: gwt defines _gwt_resolve each time it runs inside a
# git repository; unloading must remove it too.
zplain "git init -q; source \"\$PLUGIN\"; cze load zsh-worktree-helper >/dev/null
gwt list >/dev/null; had=\${+functions[_gwt_resolve]}
cze unload zsh-worktree-helper >/dev/null
print -r -- \"had=\$had left=\${+functions[_gwt_resolve]}\""
assert "zsh-worktree-helper: unloading after gwt ran removes _gwt_resolve" \
    test "$OUT" = "had=1 left=0"

zplain "o() { setopt | sort | tr '\n' ' '; }; before=\"\$(o)\"
CZE_ENABLED=(zsh-note-pad zsh-notify-on-long ${ALL_IDS[*]})
source \"\$PLUGIN\"; cze unload zsh-note-pad >/dev/null; after=\"\$(o)\"
[[ \"\$before\" == \"\$after\" ]] && print same ||
    print -r -- \"before: \$before\" \"after: \$after\""
assert "loading and unloading every migration leaves options unchanged" \
    test "$OUT" = "same"

# 6. The cssh clash: zsh-shellcheck-on-save's command is `cslint`, so
# `cssh` belongs to zsh-ssh-context alone (standalone files).
SCOS="source \"\$EXT/zsh-shellcheck-on-save/shellcheck-on-save.zsh\""
SSHC="source \"\$EXT/zsh-ssh-context/ssh-context.zsh\""

zplain "$SCOS; whence -w cslint; whence -w cssh || print no-cssh
print -r -- \"helpers=[\${(j: :)\${(k)functions[(I)_cssh_*]}}]\""
assert "shellcheck-on-save defines cslint" contains "$OUT" "cslint: function"
assert "shellcheck-on-save no longer defines cssh" contains "$OUT" "no-cssh"
assert "shellcheck-on-save defines no _cssh_ helpers" \
    contains "$OUT" "helpers=[]"

zplain "$SCOS; print -r -- \"pre=\${(j:,:)preexec_functions} post=\${(j:,:)precmd_functions}\""
assert "shellcheck-on-save hooks use the cslint prefix" \
    test "$OUT" = "pre=_cslint_preexec post=_cslint_precmd"

zplain "$SCOS; cslint status"
assert "cslint status reports under its new name" contains "$OUT" "[cslint]"

zplain "$SCOS; $SSHC; cssh path; whence -w cslint"
assert "with both sourced, cssh is zsh-ssh-context's" \
    contains "$OUT" "ssh-context/hosts"
assert "with both sourced, cslint still works" \
    contains "$OUT" "cslint: function"

zplain "CSLINT_DISABLE=1; $SCOS; print -r -- \"hooks=[\${(j:,:)precmd_functions-}]\""
assert "CSLINT_DISABLE=1 adds no hooks" test "$OUT" = "hooks=[]"

zplain "CSSH_DISABLE=1; $SCOS; print -r -- \"hooks=[\${(j:,:)precmd_functions-}]\""
assert "the old CSSH_DISABLE=1 still adds no hooks" test "$OUT" = "hooks=[]"

zplain "CSSH_EXTS='.foo'; $SCOS; print -r -- \"exts=\$CSLINT_EXTS\""
assert "the old CSSH_EXTS is still honoured" test "$OUT" = "exts=.foo"

zplain "CSLINT_EXTS='.bar'; CSSH_EXTS='.foo'; $SCOS; print -r -- \"exts=\$CSLINT_EXTS\""
assert "CSLINT_EXTS wins over the old CSSH_EXTS" test "$OUT" = "exts=.bar"

# 7. zsh-memory-lane works in a default shell (no extendedglob), standalone.
CML="source \"\$EXT/zsh-memory-lane/memory-lane.zsh\""

zplain "$CML; cml save demo echo hi; cml show demo"
assert "cml save and show work without extendedglob" \
    test "$OUT" = $'Recipe saved.\necho hi'

zplain "$CML; cml save 'bad name' echo hi; print rc=\$?"
assert "cml save still rejects a name with a space" \
    test "$OUT" = $'Usage: cml save <name> <recipe text>\nrc=2'

zplain "$CML; cml save 'x^y' echo hi; print rc=\$?"
assert "cml save still rejects a name with other characters" \
    test "$OUT" = $'Usage: cml save <name> <recipe text>\nrc=2'

zplain "$CML; cml save demo echo hi >/dev/null
[[ -o extendedglob ]] && print leaked || print clean"
assert "cml leaves extendedglob off in the user's shell" \
    test "$OUT" = "clean"

# 8. Hook migrations, table driven.
# Row: id|standalone file|guard function|command (or empty)|off switch
# (or empty)|scenario. The scenario runs the same way standalone and
# through the loader; `hooks CMD` fires every preexec hook with CMD,
# then every precmd hook, as zsh would around a command line.
typeset -a HOOKED
HOOKED=(
    "zsh-command-auditor|command-auditor.zsh|ccaudit|ccaudit||hooks 'echo hi'; ccaudit show | sed -E 's/^[^ ]+ //'"
    "zsh-confirm-danger|confirm-danger.zsh|_ccd_hook|||EDITOR=vi; CCD_MODE=warn _ccd_hook 'mkfs.ext4 /dev/zz9'; print rc=\$?; print -r -- n | _ccd_hook 'mkfs.ext4 /dev/zz9'; print rc=\$?; _ccd_hook 'ls'; print rc=\$?"
    "zsh-git-sentinel|git-sentinel.zsh|gits|gits||git init -q; : > new.txt; hooks 'ls'; gits"
    "zsh-workflow-guardian|workflow-guardian.zsh|cwg|cwg||hooks 'mkfs.ext4 /dev/zz9'; cwg last"
    "zsh-job-remind|job-remind.zsh|cjr|cjr|CJR_DISABLE|hooks 'true'; hooks 'true'; cjr status"
    "zsh-shellcheck-on-save|shellcheck-on-save.zsh|cslint|cslint|CSLINT_DISABLE|print -r -- 'echo \$1' > t.sh; hooks 'print x > t.sh'; cslint status"
    "zsh-dir-jump|dir-jump.zsh|cdj|cdj||mkdir a; cdj mark w \$PWD/a; cd a; hooks 'true'; cdj list"
    "zsh-env-audit|env-audit.zsh|cea|cea||mkdir g; cd g; rmdir \$PWD; hooks 'true'; cd /"
    "zsh-glob-guard|glob-guard.zsh|zgg|zgg|ZGG_DISABLE|touch f{1..30}; hooks 'rm f*'; hooks 'ls f*'; zgg status"
    "zsh-multi-cd|multi-cd.zsh|mcd|mcd||mkdir a; hooks 'true'; cd a; hooks 'true'; mcd list"
    "zsh-path-hygiene|path-hygiene.zsh|cph|cph||mkdir g; cd g; rmdir \$PWD; hooks 'true'; cd /"
)

HOOKFN='hooks() {
    local f
    for f in ${preexec_functions[@]-}; do $f "$1"; print -r -- "preexec rc=$?"; done
    for f in ${precmd_functions[@]-}; do $f; print -r -- "precmd rc=$?"; done
}'
COUNTS='print -r -- "pre=${#preexec_functions} post=${#precmd_functions}"'

typeset -a HOOK_IDS
for row in "${HOOKED[@]}"; do
    IFS='|' read -r id file guard cmd off scenario <<< "$row"
    HOOK_IDS+=("$id")
    ns="cze_${id//[^a-zA-Z0-9]/_}__"

    zplain "CZE_ENABLED=($id); source \"\$PLUGIN\"
print owner=\${CZE_CMD_OWNER[${cmd:-none}]-}"
    assert "$id loads without errors" lacks "$OUT" "cze:"
    [[ -n "$cmd" ]] &&
        assert "$id: $cmd is owned by $id" contains "$OUT" "owner=$id"

    # Same number of hooks as standalone, every one of them namespaced.
    zplain "source \"\$EXT/$id/$file\"; $COUNTS"
    EXPECTED="$OUT raw=0"
    zplain "CZE_ENABLED=($id); source \"\$PLUGIN\"; $COUNTS
raw=(\${preexec_functions:#${ns}*} \${precmd_functions:#${ns}*})
print -r -- \"raw=\${#raw}\""
    assert "$id: the loader registers the same hooks, namespaced" \
        test "${OUT//$'\n'/ }" = "$EXPECTED"

    zplain "$HOOKFN; source \"\$EXT/$id/$file\"; $scenario"
    STANDALONE="$OUT"
    zplain "$HOOKFN; CZE_ENABLED=($id); source \"\$PLUGIN\"; $scenario"
    assert "$id: its hooks and command behave as standalone" \
        test "$OUT" = "$STANDALONE"

    zplain "source \"\$PLUGIN\"; before=(\${(k)functions})
cze load $id >/dev/null; cze unload $id >/dev/null
after=(\${(k)functions}); left=(\${after:|before})
allowed=(add-zsh-hook); left=(\${left:|allowed})
print -r -- \"left=[\${(j: :)left}]\"; $COUNTS"
    assert "$id: unloading leaves no functions or hooks behind" \
        test "$OUT" = $'left=[]\npre=0 post=0'

    zplain "source \"\$EXT/$id/$file\"; source \"\$PLUGIN\"
cze load $id; print rc=\$?"
    assert "$id: loading after a standalone source is refused" \
        contains "$OUT" "$guard is already defined"

    if [[ -n "$off" ]]; then
        zplain "$off=1; CZE_ENABLED=($id); source \"\$PLUGIN\"; $COUNTS
print state=\${CZE_STATE[$id]-} owner=\${CZE_CMD_OWNER[${cmd:-none}]-}"
        assert "$id: $off=1 loads it without hooks" \
            test "$OUT" = $'pre=0 post=0\nstate=active owner='"${cmd:+$id}"
    fi
done

# zsh-confirm-danger's off switch, which it has without a command.
zplain "CCD_DISABLE=1; CZE_ENABLED=(zsh-confirm-danger); source \"\$PLUGIN\"
$COUNTS; print state=\${CZE_STATE[zsh-confirm-danger]-}
zmodload zsh/zle; print w=\${widgets[accept-line]}"
assert "zsh-confirm-danger: CCD_DISABLE=1 loads it without hooks or widget" \
    test "$OUT" = $'pre=0 post=0\nstate=active\nw=builtin'

# The old CSSH_DISABLE name still turns shellcheck-on-save's hooks off.
zplain "CSSH_DISABLE=1; CZE_ENABLED=(zsh-shellcheck-on-save); source \"\$PLUGIN\"
$COUNTS"
assert "zsh-shellcheck-on-save: the old CSSH_DISABLE=1 adds no hooks" \
    test "$OUT" = "pre=0 post=0"

zplain "CZE_ENABLED=(${HOOK_IDS[*]}); source \"\$PLUGIN\"
cze status | grep -c ': active\$'"
assert "all hook migrations load together" test "$OUT" = "${#HOOK_IDS[@]}"

zplain "o() { setopt | sort | tr '\n' ' '; }; before=\"\$(o)\"
CZE_ENABLED=(${HOOK_IDS[*]}); source \"\$PLUGIN\"; $HOOKFN
hooks 'ls' >/dev/null 2>&1; after=\"\$(o)\"
[[ \"\$before\" == \"\$after\" ]] && print same ||
    print -r -- \"before: \$before\" \"after: \$after\""
assert "loading every hook migration and firing its hooks leaves options unchanged" \
    test "$OUT" = "same"

# 9. Standalone fixes in hook extensions; each runs standalone and
# through the loader.
CCD="source \"\$EXT/zsh-confirm-danger/confirm-danger.zsh\""
CCDL="CZE_ENABLED=(zsh-confirm-danger); source \"\$PLUGIN\""
for how in standalone loader; do
    [[ "$how" == standalone ]] && src="$CCD" || src="$CCDL"

    zplain "$HOOKFN; unset EDITOR; $src; CCD_MODE=warn _ccd_hook 'mkfs.ext4 /dev/zz9'"
    assert "confirm-danger ($how): with EDITOR unset it still checks commands" \
        contains "$OUT" "matches dangerous pattern: mkfs/format"

    zplain "$HOOKFN; EDITOR=nvim; $src; CCD_MODE=warn _ccd_hook 'nvim notes.txt'
CCD_MODE=warn _ccd_hook 'mkfs.ext4 /dev/zz9'"
    assert "confirm-danger ($how): a command running \$EDITOR is still skipped" \
        test "$(print -r -- "$OUT" | grep -c 'dangerous pattern')" = 1

    zplain "$HOOKFN; unset EDITOR; $src; CCD_MODE=warn _ccd_hook 'ls -la'"
    assert "confirm-danger ($how): a harmless command is not flagged" \
        lacks "$OUT" "dangerous pattern"
done

CJR="source \"\$EXT/zsh-job-remind/job-remind.zsh\""
CJRL="CZE_ENABLED=(zsh-job-remind); source \"\$PLUGIN\""
for how in standalone loader; do
    [[ "$how" == standalone ]] && src="$CJR" || src="$CJRL"

    zplain "$HOOKFN; $src; cjr status; hooks 'true'"
    assert "job-remind ($how): no background jobs counts 0 and does not warn" \
        test "$OUT" = $'0 running job(s).\nprecmd rc=0'

    zplain "$HOOKFN; $src; sleep 5 & cjr status; hooks 'true'; kill %1"
    assert "job-remind ($how): one background job counts 1" \
        contains "$OUT" "1 running job(s)."
    assert "job-remind ($how): one background job warns once" \
        contains "$OUT" "[job-remind]"
done

# 10. confirm-danger gates Enter with an accept-line widget, not preexec
# (a preexec hook cannot stop a command).
zplain "zmodload zsh/zle; $CCD; print w=\${widgets[accept-line]}; $COUNTS"
assert "confirm-danger (standalone): Enter runs its accept-line widget" \
    test "$OUT" = $'w=user:_ccd_accept_line\npre=0 post=0'

zplain "zmodload zsh/zle; CCD_DISABLE=1; $CCD; print w=\${widgets[accept-line]}"
assert "confirm-danger (standalone): CCD_DISABLE=1 leaves accept-line alone" \
    test "$OUT" = "w=builtin"

zplain "zmodload zsh/zle; mine() { zle .accept-line; }; zle -N accept-line mine
$CCD; print w=\${widgets[accept-line]}
_ccd_uninstall_widget; print w=\${widgets[accept-line]}"
assert "confirm-danger (standalone): wraps an existing accept-line and gives it back" \
    test "$OUT" = $'w=user:_ccd_accept_line\nw=user:mine'

zplain "$CCDL; print w=\${widgets[accept-line]} owner=\${CZE_WIDGET_OWNER[accept-line]-}"
assert "confirm-danger (loader): the widget is registered through the API" \
    contains "$OUT" "w=user:_cze_widget_"
assert "confirm-danger (loader): zsh-confirm-danger owns accept-line" \
    contains "$OUT" "owner=zsh-confirm-danger"

zplain "$CCDL; cze unload zsh-confirm-danger >/dev/null
print w=\${widgets[accept-line]}"
assert "confirm-danger (loader): unload gives accept-line back" \
    test "$OUT" = "w=builtin"

# 11. confirm-danger in a real line editor, standalone and through the
# loader. `mkfs` in the line matches a pattern; the command itself only
# prints, so a gate that fails cannot do harm.
if zmodload zsh/zpty 2>/dev/null; then
    typeset -g ZOUT=""
    # zexpect TEXT: read the session until TEXT appears, 10 s at most.
    zexpect() {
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
    # zwarm: input sent before the line editor reads can be lost, so
    # resend a command until its output comes back (10 s at most).
    zwarm() {
        local chunk
        local -i deadline=$(( SECONDS + 10 )) try
        while (( SECONDS < deadline )) && [[ "$ZOUT" != *ready-1* ]]; do
            zpty -w ZT 'print ready-$((0+1))'
            try=$(( SECONDS + 1 ))
            while (( SECONDS < try )) && [[ "$ZOUT" != *ready-1* ]]; do
                if zpty -r -t ZT chunk 2>/dev/null; then
                    ZOUT+="$chunk"
                else
                    sleep 0.05
                fi
            done
        done
    }

    for how in standalone loader; do
        mkdir -p "$TMP/zpty-$how"
        if [[ "$how" == standalone ]]; then
            print -r -- "PS1='> '; source \"$EXT/zsh-confirm-danger/confirm-danger.zsh\"" \
                > "$TMP/zpty-$how/.zshrc"
        else
            print -r -- "PS1='> '; CZE_PATH=\"$EXT\"; CZE_ENABLED=(zsh-confirm-danger)
source \"$PLUGIN\"" > "$TMP/zpty-$how/.zshrc"
        fi
        ZOUT=""
        # exec: zpty forks this script, and the fork must not run its
        # EXIT trap (which removes $TMP) when the session ends.
        zpty ZT "cd \"$TMP/home\" && exec env -i HOME=\"$TMP/zpty-$how\" ZDOTDIR=\"$TMP/zpty-$how\" PATH=\"$PATH\" TERM=xterm zsh -i"
        zwarm

        ZOUT=""
        zpty -w ZT 'print safe-$((1+1))'
        zexpect 'safe-2'
        assert "confirm-danger ($how, zle): a harmless line runs" \
            contains "$ZOUT" "safe-2"
        assert "confirm-danger ($how, zle): a harmless line is not questioned" \
            lacks "$ZOUT" "Run anyway"

        ZOUT=""
        zpty -w ZT 'print mkfs-$((40+2))'
        zexpect 'mkfs/format'
        zpty -w -n ZT n
        zexpect 'aborted.'
        assert "confirm-danger ($how, zle): a dangerous line asks first" \
            contains "$ZOUT" "Run anyway? [y/N]"
        assert "confirm-danger ($how, zle): answering n aborts at once" \
            contains "$ZOUT" "aborted."
        assert "confirm-danger ($how, zle): answering n does not run it" \
            lacks "$ZOUT" "mkfs-42"

        # The line is still there: Enter alone asks again, and y runs it.
        ZOUT=""
        zpty -w -n ZT $'\n'
        zexpect 'mkfs/format'
        assert "confirm-danger ($how, zle): after n, Enter asks again" \
            test "${ZOUT/*mkfs\/format*/asked}" = asked -a "${ZOUT/*mkfs-42*/ran}" != ran
        zpty -w -n ZT y
        zexpect 'mkfs-42'
        assert "confirm-danger ($how, zle): after n the line stays, and y runs it" \
            contains "$ZOUT" "mkfs-42"

        ZOUT=""
        zpty -w ZT 'CCD_MODE=warn; print warn-$((1+0))'
        zexpect 'warn-1'
        ZOUT=""
        zpty -w ZT 'print mkfs-$((50+5))'
        zexpect 'mkfs-55'
        assert "confirm-danger ($how, zle): warn mode warns" \
            contains "$ZOUT" "WARNING"
        assert "confirm-danger ($how, zle): warn mode runs the line without asking" \
            test "${ZOUT/*Run anyway*/asked}" != asked -a "${ZOUT/*mkfs-55*/ran}" = ran

        ZOUT=""
        zpty -w ZT 'CCD_MODE=block; CCD_DISABLE=1; print off-$((1+1))'
        zexpect 'off-2'
        ZOUT=""
        zpty -w ZT 'print mkfs-$((60+6))'
        zexpect 'mkfs-66'
        assert "confirm-danger ($how, zle): CCD_DISABLE=1 turns the gate off" \
            test "${ZOUT/*Run anyway*/asked}" != asked -a "${ZOUT/*mkfs-66*/ran}" = ran

        zpty -w ZT 'exit'
        zpty -d ZT 2>/dev/null
    done
else
    print "SKIP: zsh/zpty not available; no line-editor tests"
fi

# 12. dir-jump records each visit once, not one more line per prompt.
CDJ="source \"\$EXT/zsh-dir-jump/dir-jump.zsh\""
CDJL="CZE_ENABLED=(zsh-dir-jump); source \"\$PLUGIN\""
for how in standalone loader; do
    [[ "$how" == standalone ]] && src="$CDJ" || src="$CDJL"

    # cdj list creates the marks file; until then visits are not recorded.
    zplain "$HOOKFN; $src; cdj list; mkdir a; cd a
hooks true >/dev/null; hooks true >/dev/null; hooks true >/dev/null
cdj list | awk '{ print \$1, \$2 }'"
    assert "dir-jump ($how): three prompts in a new dir make one auto mark visited 3 times" \
        test "$OUT" = "auto 3"

    zplain "$HOOKFN; $src; mkdir a; cdj mark w \$PWD/a >/dev/null; cd a
hooks true >/dev/null; hooks true >/dev/null
cdj list | awk '{ print \$1, \$2 }'"
    assert "dir-jump ($how): prompts in a marked dir bump that mark only" \
        test "$OUT" = "w 2"
done

# 13. env-audit checks its built-in directory variables.
CEA="source \"\$EXT/zsh-env-audit/env-audit.zsh\""
CEAL="CZE_ENABLED=(zsh-env-audit); source \"\$PLUGIN\""
for how in standalone loader; do
    [[ "$how" == standalone ]] && src="$CEA" || src="$CEAL"

    zplain "$src; CARGO_HOME=/nonexistent/cargo cea vars"
    assert "env-audit ($how): cea vars flags a built-in variable pointing at a missing dir" \
        contains "$OUT" "CARGO_HOME -> missing: /nonexistent/cargo"

    zplain "$src; mkdir c; CARGO_HOME=\$PWD/c cea vars"
    assert "env-audit ($how): cea vars accepts a built-in variable pointing at a real dir" \
        contains "$OUT" "environment looks clean"
done

print "\n================================="
print "Passed: $PASS"
print "Failed: $FAIL"
print "================================="

(( FAIL == 0 )) || exit 1
