# zsh-path-hygiene: CyberCore Zsh Extension API v1 entrypoint.
#
# path-hygiene.zsh stays the standalone plugin and is not changed. This
# file sources it, takes back the hooks it adds, and registers `cph` and
# its precmd hook through the API, so `cze unload zsh-path-hygiene`
# removes them again.

# Sourced directly already: do not take over the user's own `cph`.
if (( ${+functions[cph]} )); then
    print -ru2 -- "zsh-path-hygiene: cph is already defined (was path-hygiene.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/path-hygiene.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cph]} )); then
    print -ru2 -- "zsh-path-hygiene: path-hygiene.zsh did not define cph"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d precmd _cph_precmd

functions[cze_zsh_path_hygiene____cph]="${functions[cph]}"
unfunction cph

cze_zsh_path_hygiene____precmd() { _cph_precmd "$@"; }

cze_zsh_path_hygiene____activate() {
    cze_register_command cph cze_zsh_path_hygiene____cph || return 1
    cze_register_hook precmd cze_zsh_path_hygiene____precmd
}

cze_zsh_path_hygiene____cleanup() {
    unfunction _cph_precmd cze_zsh_path_hygiene____cph \
        cze_zsh_path_hygiene____precmd 2>/dev/null
    return 0
}
