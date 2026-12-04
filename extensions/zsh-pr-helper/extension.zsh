# zsh-pr-helper: CyberCore Zsh Extension API v1 entrypoint.
#
# pr-helper.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cpr` to the API, so the loader owns it and
# `cze unload zsh-pr-helper` removes it again.

# Sourced directly already: do not take over the user's own `cpr`.
if (( ${+functions[cpr]} )); then
    print -ru2 -- "zsh-pr-helper: cpr is already defined (was pr-helper.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/pr-helper.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cpr]} )); then
    print -ru2 -- "zsh-pr-helper: pr-helper.zsh did not define cpr"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cpr` shim on activation.
functions[cze_zsh_pr_helper____cpr]="${functions[cpr]}"
unfunction cpr

cze_zsh_pr_helper____activate() {
    cze_register_command cpr cze_zsh_pr_helper____cpr
}

cze_zsh_pr_helper____cleanup() {
    unfunction _cpr_require_git _cpr_base cze_zsh_pr_helper____cpr 2>/dev/null
    return 0
}
