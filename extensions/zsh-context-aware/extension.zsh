# zsh-context-aware: CyberCore Zsh Extension API v1 entrypoint.
#
# context-aware.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cca` to the API, so the loader owns it and
# `cze unload zsh-context-aware` removes it again.

# Sourced directly already: do not take over the user's own `cca`.
if (( ${+functions[cca]} )); then
    print -ru2 -- "zsh-context-aware: cca is already defined (was context-aware.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/context-aware.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cca]} )); then
    print -ru2 -- "zsh-context-aware: context-aware.zsh did not define cca"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cca` shim on activation.
functions[cze_zsh_context_aware____cca]="${functions[cca]}"
unfunction cca

cze_zsh_context_aware____activate() {
    cze_register_command cca cze_zsh_context_aware____cca
}

cze_zsh_context_aware____cleanup() {
    unfunction cze_zsh_context_aware____cca 2>/dev/null
    return 0
}
