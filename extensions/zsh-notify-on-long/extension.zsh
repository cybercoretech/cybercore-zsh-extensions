# zsh-notify-on-long: CyberCore Zsh Extension API v1 entrypoint.
#
# notify-on-long.zsh stays the standalone plugin and is not changed. This
# file sources it without letting it add its own hooks, then registers
# `cnl` and the preexec/precmd hooks through the API so that
# `cze unload zsh-notify-on-long` removes them again.

# Sourced directly already: do not take over the user's own `cnl`.
if (( ${+functions[cnl]} )); then
    print -ru2 -- "zsh-notify-on-long: cnl is already defined (was notify-on-long.zsh sourced directly?)"
    return 1
fi

# CNL_DISABLE is shadowed only while sourcing, so the standalone file
# skips its add-zsh-hook block; the user's own value is untouched.
() {
    local CNL_DISABLE=1
    source "$1/notify-on-long.zsh"
} "${${(%):-%x}:A:h}"

# With CNL_DISABLE set the standalone file ends on a false test and
# returns 1, so check what it defined rather than its exit status.
if (( ! ${+functions[cnl]} )); then
    print -ru2 -- "zsh-notify-on-long: notify-on-long.zsh did not define cnl"
    return 1
fi

functions[cze_zsh_notify_on_long____cnl]="${functions[cnl]}"
unfunction cnl

cze_zsh_notify_on_long____preexec() { _cnl_preexec "$@"; }
cze_zsh_notify_on_long____precmd() { _cnl_precmd "$@"; }

cze_zsh_notify_on_long____activate() {
    cze_register_command cnl cze_zsh_notify_on_long____cnl || return 1

    # Same switch as the standalone plugin: no hooks while disabled.
    [[ -n "${CNL_DISABLE:-}" ]] && return 0

    cze_register_hook preexec cze_zsh_notify_on_long____preexec || return 1
    cze_register_hook precmd cze_zsh_notify_on_long____precmd
}

cze_zsh_notify_on_long____cleanup() {
    unfunction _cnl_notify _cnl_preexec _cnl_precmd \
        cze_zsh_notify_on_long____cnl \
        cze_zsh_notify_on_long____preexec \
        cze_zsh_notify_on_long____precmd 2>/dev/null
    return 0
}
