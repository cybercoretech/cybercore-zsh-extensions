# zsh-safe-delete: CyberCore Zsh Extension API v1 entrypoint.
#
# safe-delete.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `zsd` to the API, so the loader owns it and
# `cze unload zsh-safe-delete` removes it again.

# Sourced directly already: do not take over the user's own `zsd`.
if (( ${+functions[zsd]} )); then
    print -ru2 -- "zsh-safe-delete: zsd is already defined (was safe-delete.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/safe-delete.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[zsd]} )); then
    print -ru2 -- "zsh-safe-delete: safe-delete.zsh did not define zsd"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `zsd` shim on activation.
functions[cze_zsh_safe_delete____zsd]="${functions[zsd]}"
unfunction zsd

cze_zsh_safe_delete____activate() {
    cze_register_command zsd cze_zsh_safe_delete____zsd
}

cze_zsh_safe_delete____cleanup() {
    unfunction _zsd_new_slot _zsd_log _zsd_move_to_trash cze_zsh_safe_delete____zsd 2>/dev/null
    return 0
}
