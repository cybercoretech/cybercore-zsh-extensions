# zsh-tmp-watcher: CyberCore Zsh Extension API v1 entrypoint.
#
# tmp-watcher.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `ctw` to the API, so the loader owns it and
# `cze unload zsh-tmp-watcher` removes it again.

# Sourced directly already: do not take over the user's own `ctw`.
if (( ${+functions[ctw]} )); then
    print -ru2 -- "zsh-tmp-watcher: ctw is already defined (was tmp-watcher.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/tmp-watcher.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[ctw]} )); then
    print -ru2 -- "zsh-tmp-watcher: tmp-watcher.zsh did not define ctw"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `ctw` shim on activation.
functions[cze_zsh_tmp_watcher____ctw]="${functions[ctw]}"
unfunction ctw

cze_zsh_tmp_watcher____activate() {
    cze_register_command ctw cze_zsh_tmp_watcher____ctw
}

cze_zsh_tmp_watcher____cleanup() {
    unfunction _ctw_size _ctw_human cze_zsh_tmp_watcher____ctw 2>/dev/null
    return 0
}
