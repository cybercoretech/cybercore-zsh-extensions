# zsh-watch-output: CyberCore Zsh Extension API v1 entrypoint.
#
# watch-output.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cwatch` to the API, so the loader owns it and
# `cze unload zsh-watch-output` removes it again.

# Sourced directly already: do not take over the user's own `cwatch`.
if (( ${+functions[cwatch]} )); then
    print -ru2 -- "zsh-watch-output: cwatch is already defined (was watch-output.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/watch-output.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cwatch]} )); then
    print -ru2 -- "zsh-watch-output: watch-output.zsh did not define cwatch"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cwatch` shim on activation.
functions[cze_zsh_watch_output____cwatch]="${functions[cwatch]}"
unfunction cwatch

cze_zsh_watch_output____activate() {
    cze_register_command cwatch cze_zsh_watch_output____cwatch
}

cze_zsh_watch_output____cleanup() {
    unfunction cze_zsh_watch_output____cwatch 2>/dev/null
    return 0
}
