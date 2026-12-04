# zsh-git-sentinel: CyberCore Zsh Extension API v1 entrypoint.
#
# git-sentinel.zsh stays the standalone plugin and is not changed. This
# file sources it, takes back the hooks it adds, and registers `gits`
# and its precmd hook through the API, so `cze unload zsh-git-sentinel`
# removes them again.

# Sourced directly already: do not take over the user's own `gits`.
if (( ${+functions[gits]} )); then
    print -ru2 -- "zsh-git-sentinel: gits is already defined (was git-sentinel.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/git-sentinel.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[gits]} )); then
    print -ru2 -- "zsh-git-sentinel: git-sentinel.zsh did not define gits"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d precmd _cgs_precmd

functions[cze_zsh_git_sentinel____gits]="${functions[gits]}"
unfunction gits

cze_zsh_git_sentinel____precmd() { _cgs_precmd "$@"; }

cze_zsh_git_sentinel____activate() {
    cze_register_command gits cze_zsh_git_sentinel____gits || return 1
    cze_register_hook precmd cze_zsh_git_sentinel____precmd
}

cze_zsh_git_sentinel____cleanup() {
    unfunction _cgs_precmd _cgs_status cze_zsh_git_sentinel____gits \
        cze_zsh_git_sentinel____precmd 2>/dev/null
    return 0
}
