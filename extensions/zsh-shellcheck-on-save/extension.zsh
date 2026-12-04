# zsh-shellcheck-on-save: CyberCore Zsh Extension API v1 entrypoint.
#
# shellcheck-on-save.zsh stays the standalone plugin and is not changed.
# This file sources it, takes back the hooks it adds, and registers
# `cslint` and its preexec and precmd hooks through the API, so `cze
# unload zsh-shellcheck-on-save` removes them again.

# Sourced directly already: do not take over the user's own `cslint`.
if (( ${+functions[cslint]} )); then
    print -ru2 -- "zsh-shellcheck-on-save: cslint is already defined (was shellcheck-on-save.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/shellcheck-on-save.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cslint]} )); then
    print -ru2 -- "zsh-shellcheck-on-save: shellcheck-on-save.zsh did not define cslint"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d preexec _cslint_preexec
add-zsh-hook -d precmd _cslint_precmd

functions[cze_zsh_shellcheck_on_save____cslint]="${functions[cslint]}"
unfunction cslint

cze_zsh_shellcheck_on_save____preexec() { _cslint_preexec "$@"; }
cze_zsh_shellcheck_on_save____precmd() { _cslint_precmd "$@"; }

cze_zsh_shellcheck_on_save____activate() {
    cze_register_command cslint cze_zsh_shellcheck_on_save____cslint || return 1

    # Same switch as the standalone plugin: no hooks while disabled.
    [[ -n "${CSLINT_DISABLE:-}" ]] && return 0

    cze_register_hook preexec cze_zsh_shellcheck_on_save____preexec || return 1
    cze_register_hook precmd cze_zsh_shellcheck_on_save____precmd
}

cze_zsh_shellcheck_on_save____cleanup() {
    unfunction _cslint_is_shell_file _cslint_lint _cslint_preexec \
        _cslint_precmd cze_zsh_shellcheck_on_save____cslint \
        cze_zsh_shellcheck_on_save____preexec \
        cze_zsh_shellcheck_on_save____precmd 2>/dev/null
    return 0
}
