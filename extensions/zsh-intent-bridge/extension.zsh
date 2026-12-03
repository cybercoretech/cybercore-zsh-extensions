# zsh-intent-bridge: CyberCore Zsh Extension API v1 entrypoint.
#
# intent-bridge.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cib` to the API, so the loader owns it and
# `cze unload zsh-intent-bridge` removes it again.

# Sourced directly already: do not take over the user's own `cib`.
if (( ${+functions[cib]} )); then
    print -ru2 -- "zsh-intent-bridge: cib is already defined (was intent-bridge.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/intent-bridge.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cib]} )); then
    print -ru2 -- "zsh-intent-bridge: intent-bridge.zsh did not define cib"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cib` shim on activation.
functions[cze_zsh_intent_bridge____cib]="${functions[cib]}"
unfunction cib

cze_zsh_intent_bridge____activate() {
    cze_register_command cib cze_zsh_intent_bridge____cib
}

cze_zsh_intent_bridge____cleanup() {
    unfunction cze_zsh_intent_bridge____cib 2>/dev/null
    return 0
}
