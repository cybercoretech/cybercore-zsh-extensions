# zsh-workflow-guardian: CyberCore Zsh Extension API v1 entrypoint.
#
# workflow-guardian.zsh stays the standalone plugin and is not changed.
# This file sources it, takes back the hooks it adds, and registers
# `cwg` and its preexec hook through the API, so `cze unload zsh-
# workflow-guardian` removes them again.

# Sourced directly already: do not take over the user's own `cwg`.
if (( ${+functions[cwg]} )); then
    print -ru2 -- "zsh-workflow-guardian: cwg is already defined (was workflow-guardian.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/workflow-guardian.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cwg]} )); then
    print -ru2 -- "zsh-workflow-guardian: workflow-guardian.zsh did not define cwg"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d preexec _cwg_preexec

functions[cze_zsh_workflow_guardian____cwg]="${functions[cwg]}"
unfunction cwg

cze_zsh_workflow_guardian____preexec() { _cwg_preexec "$@"; }

cze_zsh_workflow_guardian____activate() {
    cze_register_command cwg cze_zsh_workflow_guardian____cwg || return 1
    cze_register_hook preexec cze_zsh_workflow_guardian____preexec
}

cze_zsh_workflow_guardian____cleanup() {
    unfunction _cwg_preexec cze_zsh_workflow_guardian____cwg \
        cze_zsh_workflow_guardian____preexec 2>/dev/null
    return 0
}
