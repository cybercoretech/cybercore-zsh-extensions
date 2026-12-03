# zsh-history-scrub: CyberCore Zsh Extension API v1 entrypoint.
#
# history-scrub.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `chs` to the API, so the loader owns it and
# `cze unload zsh-history-scrub` removes it again.

# Sourced directly already: do not take over the user's own `chs`.
if (( ${+functions[chs]} )); then
    print -ru2 -- "zsh-history-scrub: chs is already defined (was history-scrub.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/history-scrub.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[chs]} )); then
    print -ru2 -- "zsh-history-scrub: history-scrub.zsh did not define chs"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `chs` shim on activation.
functions[cze_zsh_history_scrub____chs]="${functions[chs]}"
unfunction chs

cze_zsh_history_scrub____activate() {
    cze_register_command chs cze_zsh_history_scrub____chs
}

cze_zsh_history_scrub____cleanup() {
    unfunction _chs_files _chs_grep_expr cze_zsh_history_scrub____chs 2>/dev/null
    return 0
}
