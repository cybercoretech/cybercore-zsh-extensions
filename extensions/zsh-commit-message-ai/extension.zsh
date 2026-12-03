# zsh-commit-message-ai: CyberCore Zsh Extension API v1 entrypoint.
#
# commit-message-ai.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `ccmsg` to the API, so the loader owns it and
# `cze unload zsh-commit-message-ai` removes it again.

# Sourced directly already: do not take over the user's own `ccmsg`.
if (( ${+functions[ccmsg]} )); then
    print -ru2 -- "zsh-commit-message-ai: ccmsg is already defined (was commit-message-ai.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/commit-message-ai.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[ccmsg]} )); then
    print -ru2 -- "zsh-commit-message-ai: commit-message-ai.zsh did not define ccmsg"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `ccmsg` shim on activation.
functions[cze_zsh_commit_message_ai____ccmsg]="${functions[ccmsg]}"
unfunction ccmsg

cze_zsh_commit_message_ai____activate() {
    cze_register_command ccmsg cze_zsh_commit_message_ai____ccmsg
}

cze_zsh_commit_message_ai____cleanup() {
    unfunction _ccmsg_heuristic cze_zsh_commit_message_ai____ccmsg 2>/dev/null
    return 0
}
