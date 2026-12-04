# zsh-multi-cd: CyberCore Zsh Extension API v1 entrypoint.
#
# multi-cd.zsh stays the standalone plugin and is not changed. This file
# sources it, takes back the hooks it adds, and registers `mcd` and its
# precmd hook through the API, so `cze unload zsh-multi-cd` removes them
# again.

# Sourced directly already: do not take over the user's own `mcd`.
if (( ${+functions[mcd]} )); then
    print -ru2 -- "zsh-multi-cd: mcd is already defined (was multi-cd.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/multi-cd.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[mcd]} )); then
    print -ru2 -- "zsh-multi-cd: multi-cd.zsh did not define mcd"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d precmd _mcd_precmd

functions[cze_zsh_multi_cd____mcd]="${functions[mcd]}"
unfunction mcd

cze_zsh_multi_cd____precmd() { _mcd_precmd "$@"; }

cze_zsh_multi_cd____activate() {
    cze_register_command mcd cze_zsh_multi_cd____mcd || return 1
    cze_register_hook precmd cze_zsh_multi_cd____precmd
}

cze_zsh_multi_cd____cleanup() {
    unfunction _mcd_load _mcd_push _mcd_precmd cze_zsh_multi_cd____mcd \
        cze_zsh_multi_cd____precmd 2>/dev/null
    return 0
}
