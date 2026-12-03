# zsh-env-switch: CyberCore Zsh Extension API v1 entrypoint.
#
# env-switch.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cenv` to the API, so the loader owns it and
# `cze unload zsh-env-switch` removes it again.

# Sourced directly already: do not take over the user's own `cenv`.
if (( ${+functions[cenv]} )); then
    print -ru2 -- "zsh-env-switch: cenv is already defined (was env-switch.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/env-switch.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cenv]} )); then
    print -ru2 -- "zsh-env-switch: env-switch.zsh did not define cenv"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cenv` shim on activation.
functions[cze_zsh_env_switch____cenv]="${functions[cenv]}"
unfunction cenv

cze_zsh_env_switch____activate() {
    cze_register_command cenv cze_zsh_env_switch____cenv
}

cze_zsh_env_switch____cleanup() {
    unfunction _cenv_file _cenv_quote _cenv_denylist cze_zsh_env_switch____cenv 2>/dev/null
    return 0
}
