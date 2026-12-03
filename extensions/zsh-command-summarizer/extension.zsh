# zsh-command-summarizer: CyberCore Zsh Extension API v1 entrypoint.
#
# command-summarizer.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `csum` to the API, so the loader owns it and
# `cze unload zsh-command-summarizer` removes it again.

# Sourced directly already: do not take over the user's own `csum`.
if (( ${+functions[csum]} )); then
    print -ru2 -- "zsh-command-summarizer: csum is already defined (was command-summarizer.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/command-summarizer.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[csum]} )); then
    print -ru2 -- "zsh-command-summarizer: command-summarizer.zsh did not define csum"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `csum` shim on activation.
functions[cze_zsh_command_summarizer____csum]="${functions[csum]}"
unfunction csum

cze_zsh_command_summarizer____activate() {
    cze_register_command csum cze_zsh_command_summarizer____csum
}

cze_zsh_command_summarizer____cleanup() {
    unfunction _csum_history _csum_is_noise cze_zsh_command_summarizer____csum 2>/dev/null
    return 0
}
