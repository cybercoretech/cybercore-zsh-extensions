# zsh-ssh-context: CyberCore Zsh Extension API v1 entrypoint.
#
# ssh-context.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cssh` to the API, so the loader owns it and
# `cze unload zsh-ssh-context` removes it again.

# Sourced directly already: do not take over the user's own `cssh`.
if (( ${+functions[cssh]} )); then
    print -ru2 -- "zsh-ssh-context: cssh is already defined (was ssh-context.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/ssh-context.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cssh]} )); then
    print -ru2 -- "zsh-ssh-context: ssh-context.zsh did not define cssh"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cssh` shim on activation.
functions[cze_zsh_ssh_context____cssh]="${functions[cssh]}"
unfunction cssh

cze_zsh_ssh_context____activate() {
    cze_register_command cssh cze_zsh_ssh_context____cssh
}

cze_zsh_ssh_context____cleanup() {
    unfunction _cssh_find _cssh_set cze_zsh_ssh_context____cssh 2>/dev/null
    return 0
}
