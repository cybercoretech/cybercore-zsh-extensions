# zsh-tldr: CyberCore Zsh Extension API v1 entrypoint.
#
# tldr.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `ctldr` to the API, so the loader owns it and
# `cze unload zsh-tldr` removes it again.

# Sourced directly already: do not take over the user's own `ctldr`.
if (( ${+functions[ctldr]} )); then
    print -ru2 -- "zsh-tldr: ctldr is already defined (was tldr.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/tldr.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[ctldr]} )); then
    print -ru2 -- "zsh-tldr: tldr.zsh did not define ctldr"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `ctldr` shim on activation.
functions[cze_zsh_tldr____ctldr]="${functions[ctldr]}"
unfunction ctldr

cze_zsh_tldr____activate() {
    cze_register_command ctldr cze_zsh_tldr____ctldr
}

cze_zsh_tldr____cleanup() {
    unfunction _ctldr_index _ctldr_page cze_zsh_tldr____ctldr 2>/dev/null
    return 0
}
