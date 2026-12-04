# zsh-glob-guard: CyberCore Zsh Extension API v1 entrypoint.
#
# glob-guard.zsh stays the standalone plugin and is not changed. This
# file sources it, takes back the hooks it adds, and registers `zgg` and
# its preexec hook through the API, so `cze unload zsh-glob-guard`
# removes them again.

# Sourced directly already: do not take over the user's own `zgg`.
if (( ${+functions[zgg]} )); then
    print -ru2 -- "zsh-glob-guard: zgg is already defined (was glob-guard.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/glob-guard.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[zgg]} )); then
    print -ru2 -- "zsh-glob-guard: glob-guard.zsh did not define zgg"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d preexec _zgg_preexec

functions[cze_zsh_glob_guard____zgg]="${functions[zgg]}"
unfunction zgg

cze_zsh_glob_guard____preexec() { _zgg_preexec "$@"; }

cze_zsh_glob_guard____activate() {
    cze_register_command zgg cze_zsh_glob_guard____zgg || return 1

    # Same switch as the standalone plugin: no hooks while disabled.
    [[ -n "${ZGG_DISABLE:-}" ]] && return 0

    cze_register_hook preexec cze_zsh_glob_guard____preexec
}

cze_zsh_glob_guard____cleanup() {
    unfunction _zgg_count_glob _zgg_check _zgg_preexec \
        cze_zsh_glob_guard____zgg cze_zsh_glob_guard____preexec 2>/dev/null
    return 0
}
