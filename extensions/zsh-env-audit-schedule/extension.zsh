# zsh-env-audit-schedule: CyberCore Zsh Extension API v1 entrypoint.
#
# env-audit-schedule.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `ceas` to the API, so the loader owns it and
# `cze unload zsh-env-audit-schedule` removes it again.

# Sourced directly already: do not take over the user's own `ceas`.
if (( ${+functions[ceas]} )); then
    print -ru2 -- "zsh-env-audit-schedule: ceas is already defined (was env-audit-schedule.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/env-audit-schedule.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[ceas]} )); then
    print -ru2 -- "zsh-env-audit-schedule: env-audit-schedule.zsh did not define ceas"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `ceas` shim on activation.
functions[cze_zsh_env_audit_schedule____ceas]="${functions[ceas]}"
unfunction ceas

cze_zsh_env_audit_schedule____activate() {
    cze_register_command ceas cze_zsh_env_audit_schedule____ceas
}

cze_zsh_env_audit_schedule____cleanup() {
    unfunction _ceas_dir_vars cze_zsh_env_audit_schedule____ceas 2>/dev/null
    return 0
}
