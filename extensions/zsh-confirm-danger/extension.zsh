# zsh-confirm-danger: CyberCore Zsh Extension API v1 entrypoint.
#
# confirm-danger.zsh stays the standalone plugin and is not changed.
# This file sources it, takes back the hooks it adds, and registers its
# preexec hook through the API, so `cze unload zsh-confirm-danger`
# removes them again.

# Sourced directly already: do not take over the user's own `_ccd_hook`.
if (( ${+functions[_ccd_hook]} )); then
    print -ru2 -- "zsh-confirm-danger: _ccd_hook is already defined (was confirm-danger.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/confirm-danger.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[_ccd_hook]} )); then
    print -ru2 -- "zsh-confirm-danger: confirm-danger.zsh did not define _ccd_hook"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d preexec _ccd_hook

cze_zsh_confirm_danger____preexec() { _ccd_hook "$@"; }

cze_zsh_confirm_danger____activate() {
    # Same switch as the standalone plugin: no hooks while disabled.
    [[ -n "${CCD_DISABLE:-}" ]] && return 0

    cze_register_hook preexec cze_zsh_confirm_danger____preexec
}

cze_zsh_confirm_danger____cleanup() {
    unfunction _ccd_hook _ccd_match _ccd_disabled \
        cze_zsh_confirm_danger____preexec 2>/dev/null
    return 0
}
