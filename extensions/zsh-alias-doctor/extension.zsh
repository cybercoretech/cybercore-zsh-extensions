# zsh-alias-doctor: CyberCore Zsh Extension API v1 entrypoint.
#
# alias-doctor.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cad` to the API, so the loader owns it and
# `cze unload zsh-alias-doctor` removes it again.

# Sourced directly already: do not take over the user's own `cad`.
if (( ${+functions[cad]} )); then
    print -ru2 -- "zsh-alias-doctor: cad is already defined (was alias-doctor.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/alias-doctor.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cad]} )); then
    print -ru2 -- "zsh-alias-doctor: alias-doctor.zsh did not define cad"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cad` shim on activation.
functions[cze_zsh_alias_doctor____cad]="${functions[cad]}"
unfunction cad

cze_zsh_alias_doctor____activate() {
    cze_register_command cad cze_zsh_alias_doctor____cad
}

cze_zsh_alias_doctor____cleanup() {
    unfunction _cad_check_target cze_zsh_alias_doctor____cad 2>/dev/null
    return 0
}
