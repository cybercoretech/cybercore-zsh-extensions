# zsh-confirm-danger: CyberCore Zsh Extension API v1 entrypoint.
#
# confirm-danger.zsh stays the standalone plugin and is not changed.
# This file sources it, takes back the accept-line widget it installs,
# and registers that widget through the API, so `cze unload
# zsh-confirm-danger` gives accept-line back again.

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

# The standalone file installs its own widget while it is sourced. Take
# it back so the only copy is the one the API registers and removes.
_ccd_uninstall_widget

cze_zsh_confirm_danger____accept_line() { _ccd_accept_line "$@"; }

cze_zsh_confirm_danger____activate() {
    # Same switch as the standalone plugin: no widget while disabled.
    [[ -n "${CCD_DISABLE:-}" ]] && return 0

    cze_register_widget accept-line cze_zsh_confirm_danger____accept_line
}

cze_zsh_confirm_danger____cleanup() {
    unfunction _ccd_hook _ccd_match _ccd_disabled _ccd_accept_line \
        _ccd_install_widget _ccd_uninstall_widget \
        cze_zsh_confirm_danger____accept_line 2>/dev/null
    return 0
}
