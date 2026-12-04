# zsh-process-peek: CyberCore Zsh Extension API v1 entrypoint.
#
# process-peek.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cpp` to the API, so the loader owns it and
# `cze unload zsh-process-peek` removes it again.

# Sourced directly already: do not take over the user's own `cpp`.
if (( ${+functions[cpp]} )); then
    print -ru2 -- "zsh-process-peek: cpp is already defined (was process-peek.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/process-peek.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cpp]} )); then
    print -ru2 -- "zsh-process-peek: process-peek.zsh did not define cpp"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cpp` shim on activation.
functions[cze_zsh_process_peek____cpp]="${functions[cpp]}"
unfunction cpp

cze_zsh_process_peek____activate() {
    cze_register_command cpp cze_zsh_process_peek____cpp
}

cze_zsh_process_peek____cleanup() {
    unfunction _cpp_have _cpp_ports _cpp_who _cpp_here _cpp_name _cpp_tree cze_zsh_process_peek____cpp 2>/dev/null
    return 0
}
