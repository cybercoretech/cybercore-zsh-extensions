# zsh-env-audit: CyberCore Zsh Extension API v1 entrypoint.
#
# env-audit.zsh stays the standalone plugin and is not changed. This
# file sources it, takes back the hooks it adds, and registers `cea` and
# its precmd hook through the API, so `cze unload zsh-env-audit` removes
# them again.

# Sourced directly already: do not take over the user's own `cea`.
if (( ${+functions[cea]} )); then
    print -ru2 -- "zsh-env-audit: cea is already defined (was env-audit.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/env-audit.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cea]} )); then
    print -ru2 -- "zsh-env-audit: env-audit.zsh did not define cea"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d precmd _cea_precmd

functions[cze_zsh_env_audit____cea]="${functions[cea]}"
unfunction cea

cze_zsh_env_audit____precmd() { _cea_precmd "$@"; }

cze_zsh_env_audit____activate() {
    cze_register_command cea cze_zsh_env_audit____cea || return 1
    cze_register_hook precmd cze_zsh_env_audit____precmd
}

cze_zsh_env_audit____cleanup() {
    unfunction _cea_check_path_entry _cea_precmd cze_zsh_env_audit____cea \
        cze_zsh_env_audit____precmd 2>/dev/null
    return 0
}
