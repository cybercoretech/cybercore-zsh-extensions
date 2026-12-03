# zsh-note-pad: CyberCore Zsh Extension API v1 entrypoint.
#
# note-pad.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cnote` to the API, so the loader owns it and
# `cze unload zsh-note-pad` removes it again.

# Sourced directly already: do not take over the user's own `cnote`.
if (( ${+functions[cnote]} )); then
    print -ru2 -- "zsh-note-pad: cnote is already defined (was note-pad.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/note-pad.zsh" || return 1

# Move the command under the extension namespace; the API installs the
# `cnote` shim on activation.
functions[cze_zsh_note_pad____cnote]="${functions[cnote]}"
unfunction cnote

cze_zsh_note_pad____activate() {
    cze_register_command cnote cze_zsh_note_pad____cnote
}

cze_zsh_note_pad____cleanup() {
    unfunction _cnote_file cze_zsh_note_pad____cnote 2>/dev/null
    return 0
}
