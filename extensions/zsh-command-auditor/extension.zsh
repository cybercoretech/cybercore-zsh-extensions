# zsh-command-auditor: CyberCore Zsh Extension API v1 entrypoint.
#
# command-auditor.zsh stays the standalone plugin and is not changed.
# This file sources it, takes back the hooks it adds, and registers
# `ccaudit` and its preexec and precmd hooks through the API, so `cze
# unload zsh-command-auditor` removes them again.

# Sourced directly already: do not take over the user's own `ccaudit`.
if (( ${+functions[ccaudit]} )); then
    print -ru2 -- "zsh-command-auditor: ccaudit is already defined (was command-auditor.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/command-auditor.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[ccaudit]} )); then
    print -ru2 -- "zsh-command-auditor: command-auditor.zsh did not define ccaudit"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d preexec _ccaudit_preexec
add-zsh-hook -d precmd _ccaudit_precmd

functions[cze_zsh_command_auditor____ccaudit]="${functions[ccaudit]}"
unfunction ccaudit

cze_zsh_command_auditor____preexec() { _ccaudit_preexec "$@"; }
cze_zsh_command_auditor____precmd() { _ccaudit_precmd "$@"; }

cze_zsh_command_auditor____activate() {
    cze_register_command ccaudit cze_zsh_command_auditor____ccaudit || return 1
    cze_register_hook preexec cze_zsh_command_auditor____preexec || return 1
    cze_register_hook precmd cze_zsh_command_auditor____precmd
}

cze_zsh_command_auditor____cleanup() {
    unfunction _ccaudit_preexec _ccaudit_precmd \
        cze_zsh_command_auditor____ccaudit \
        cze_zsh_command_auditor____preexec \
        cze_zsh_command_auditor____precmd 2>/dev/null
    return 0
}
