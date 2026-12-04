# zsh-stash-manager: CyberCore Zsh Extension API v1 entrypoint.
#
# stash-manager.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cstash` to the API, so the loader owns it and
# `cze unload zsh-stash-manager` removes it again.

# Sourced directly already: do not take over the user's own `cstash`.
if (( ${+functions[cstash]} )); then
    print -ru2 -- "zsh-stash-manager: cstash is already defined (was stash-manager.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/stash-manager.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cstash]} )); then
    print -ru2 -- "zsh-stash-manager: stash-manager.zsh did not define cstash"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cstash` shim on activation.
functions[cze_zsh_stash_manager____cstash]="${functions[cstash]}"
unfunction cstash

cze_zsh_stash_manager____activate() {
    cze_register_command cstash cze_zsh_stash_manager____cstash
}

cze_zsh_stash_manager____cleanup() {
    unfunction _cstash_find cze_zsh_stash_manager____cstash 2>/dev/null
    return 0
}
