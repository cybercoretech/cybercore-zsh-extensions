# zsh-man-pages: CyberCore Zsh Extension API v1 entrypoint.
#
# man-pages.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cman` to the API, so the loader owns it and
# `cze unload zsh-man-pages` removes it again.

# Sourced directly already: do not take over the user's own `cman`.
if (( ${+functions[cman]} )); then
    print -ru2 -- "zsh-man-pages: cman is already defined (was man-pages.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/man-pages.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cman]} )); then
    print -ru2 -- "zsh-man-pages: man-pages.zsh did not define cman"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cman` shim on activation.
functions[cze_zsh_man_pages____cman]="${functions[cman]}"
unfunction cman

cze_zsh_man_pages____activate() {
    cze_register_command cman cze_zsh_man_pages____cman
}

cze_zsh_man_pages____cleanup() {
    unfunction cze_zsh_man_pages____cman 2>/dev/null
    return 0
}
