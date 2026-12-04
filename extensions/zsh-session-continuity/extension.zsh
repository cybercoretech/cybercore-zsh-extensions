# zsh-session-continuity: CyberCore Zsh Extension API v1 entrypoint.
#
# session-continuity.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `csc` to the API, so the loader owns it and
# `cze unload zsh-session-continuity` removes it again.

# Sourced directly already: do not take over the user's own `csc`.
if (( ${+functions[csc]} )); then
    print -ru2 -- "zsh-session-continuity: csc is already defined (was session-continuity.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/session-continuity.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[csc]} )); then
    print -ru2 -- "zsh-session-continuity: session-continuity.zsh did not define csc"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `csc` shim on activation.
functions[cze_zsh_session_continuity____csc]="${functions[csc]}"
unfunction csc

cze_zsh_session_continuity____activate() {
    cze_register_command csc cze_zsh_session_continuity____csc
}

cze_zsh_session_continuity____cleanup() {
    unfunction _csc_file cze_zsh_session_continuity____csc 2>/dev/null
    return 0
}
