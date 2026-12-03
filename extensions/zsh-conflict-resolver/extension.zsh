# zsh-conflict-resolver: CyberCore Zsh Extension API v1 entrypoint.
#
# conflict-resolver.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `ccr` to the API, so the loader owns it and
# `cze unload zsh-conflict-resolver` removes it again.

# Sourced directly already: do not take over the user's own `ccr`.
if (( ${+functions[ccr]} )); then
    print -ru2 -- "zsh-conflict-resolver: ccr is already defined (was conflict-resolver.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/conflict-resolver.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[ccr]} )); then
    print -ru2 -- "zsh-conflict-resolver: conflict-resolver.zsh did not define ccr"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `ccr` shim on activation.
functions[cze_zsh_conflict_resolver____ccr]="${functions[ccr]}"
unfunction ccr

cze_zsh_conflict_resolver____activate() {
    cze_register_command ccr cze_zsh_conflict_resolver____ccr
}

cze_zsh_conflict_resolver____cleanup() {
    unfunction _ccr_markers _ccr_show _ccr_files cze_zsh_conflict_resolver____ccr 2>/dev/null
    return 0
}
