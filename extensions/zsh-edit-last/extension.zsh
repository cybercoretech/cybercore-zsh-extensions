# zsh-edit-last: CyberCore Zsh Extension API v1 entrypoint.
#
# edit-last.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cel` to the API, so the loader owns it and
# `cze unload zsh-edit-last` removes it again.

# Sourced directly already: do not take over the user's own `cel`.
if (( ${+functions[cel]} )); then
    print -ru2 -- "zsh-edit-last: cel is already defined (was edit-last.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/edit-last.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cel]} )); then
    print -ru2 -- "zsh-edit-last: edit-last.zsh did not define cel"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cel` shim on activation.
functions[cze_zsh_edit_last____cel]="${functions[cel]}"
unfunction cel

cze_zsh_edit_last____activate() {
    cze_register_command cel cze_zsh_edit_last____cel
}

cze_zsh_edit_last____cleanup() {
    unfunction cze_zsh_edit_last____cel 2>/dev/null
    return 0
}
