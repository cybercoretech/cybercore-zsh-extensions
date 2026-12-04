# zsh-dir-jump: CyberCore Zsh Extension API v1 entrypoint.
#
# dir-jump.zsh stays the standalone plugin and is not changed. This file
# sources it, takes back the hooks it adds, and registers `cdj` and its
# precmd hook through the API, so `cze unload zsh-dir-jump` removes them
# again.

# Sourced directly already: do not take over the user's own `cdj`.
if (( ${+functions[cdj]} )); then
    print -ru2 -- "zsh-dir-jump: cdj is already defined (was dir-jump.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/dir-jump.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cdj]} )); then
    print -ru2 -- "zsh-dir-jump: dir-jump.zsh did not define cdj"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d precmd _cdj_precmd

functions[cze_zsh_dir_jump____cdj]="${functions[cdj]}"
unfunction cdj

cze_zsh_dir_jump____precmd() { _cdj_precmd "$@"; }

cze_zsh_dir_jump____activate() {
    cze_register_command cdj cze_zsh_dir_jump____cdj || return 1
    cze_register_hook precmd cze_zsh_dir_jump____precmd
}

cze_zsh_dir_jump____cleanup() {
    unfunction _cdj_load _cdj_save _cdj_bump_path _cdj_find _cdj_precmd \
        cze_zsh_dir_jump____cdj cze_zsh_dir_jump____precmd 2>/dev/null
    return 0
}
