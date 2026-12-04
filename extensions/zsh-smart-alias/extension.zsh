# zsh-smart-alias: CyberCore Zsh Extension API v1 entrypoint.
#
# smart-alias.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cali` to the API, so the loader owns it and
# `cze unload zsh-smart-alias` removes it again.

# Sourced directly already: do not take over the user's own `cali`.
if (( ${+functions[cali]} )); then
    print -ru2 -- "zsh-smart-alias: cali is already defined (was smart-alias.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/smart-alias.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cali]} )); then
    print -ru2 -- "zsh-smart-alias: smart-alias.zsh did not define cali"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cali` shim on activation.
functions[cze_zsh_smart_alias____cali]="${functions[cali]}"
unfunction cali

cze_zsh_smart_alias____activate() {
    cze_register_command cali cze_zsh_smart_alias____cali
}

cze_zsh_smart_alias____cleanup() {
    unfunction _cali_history _cali_is_aliasable cze_zsh_smart_alias____cali 2>/dev/null
    return 0
}
