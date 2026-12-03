# zsh-memory-lane: CyberCore Zsh Extension API v1 entrypoint.
#
# memory-lane.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cml` to the API, so the loader owns it and
# `cze unload zsh-memory-lane` removes it again.

# Sourced directly already: do not take over the user's own `cml`.
if (( ${+functions[cml]} )); then
    print -ru2 -- "zsh-memory-lane: cml is already defined (was memory-lane.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/memory-lane.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cml]} )); then
    print -ru2 -- "zsh-memory-lane: memory-lane.zsh did not define cml"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cml` shim on activation.
functions[cze_zsh_memory_lane____cml]="${functions[cml]}"
unfunction cml

cze_zsh_memory_lane____activate() {
    cze_register_command cml cze_zsh_memory_lane____cml
}

cze_zsh_memory_lane____cleanup() {
    unfunction cze_zsh_memory_lane____cml 2>/dev/null
    return 0
}
