# zsh-worktree-helper: CyberCore Zsh Extension API v1 entrypoint.
#
# worktree-helper.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `gwt` to the API, so the loader owns it and
# `cze unload zsh-worktree-helper` removes it again.

# Sourced directly already: do not take over the user's own `gwt`.
if (( ${+functions[gwt]} )); then
    print -ru2 -- "zsh-worktree-helper: gwt is already defined (was worktree-helper.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/worktree-helper.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[gwt]} )); then
    print -ru2 -- "zsh-worktree-helper: worktree-helper.zsh did not define gwt"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `gwt` shim on activation.
functions[cze_zsh_worktree_helper____gwt]="${functions[gwt]}"
unfunction gwt

cze_zsh_worktree_helper____activate() {
    cze_register_command gwt cze_zsh_worktree_helper____gwt
}

cze_zsh_worktree_helper____cleanup() {
    unfunction _gwt_resolve cze_zsh_worktree_helper____gwt 2>/dev/null
    return 0
}
