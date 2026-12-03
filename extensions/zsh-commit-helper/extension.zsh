# zsh-commit-helper: CyberCore Zsh Extension API v1 entrypoint.
#
# commit-helper.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cch` to the API, so the loader owns it and
# `cze unload zsh-commit-helper` removes it again.

# Sourced directly already: do not take over the user's own `cch`.
if (( ${+functions[cch]} )); then
    print -ru2 -- "zsh-commit-helper: cch is already defined (was commit-helper.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/commit-helper.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cch]} )); then
    print -ru2 -- "zsh-commit-helper: commit-helper.zsh did not define cch"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cch` shim on activation.
functions[cze_zsh_commit_helper____cch]="${functions[cch]}"
unfunction cch

cze_zsh_commit_helper____activate() {
    cze_register_command cch cze_zsh_commit_helper____cch
}

cze_zsh_commit_helper____cleanup() {
    unfunction _cch_type _cch_scope cze_zsh_commit_helper____cch 2>/dev/null
    return 0
}
