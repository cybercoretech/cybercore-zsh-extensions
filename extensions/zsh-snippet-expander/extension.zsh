# zsh-snippet-expander: CyberCore Zsh Extension API v1 entrypoint.
#
# snippet-expander.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `csnip` and `csnipx` to the API, so the loader owns them and
# `cze unload zsh-snippet-expander` removes them again.

# Sourced directly already: do not take over the user's own `csnip` and `csnipx`.
if (( ${+functions[csnip]} )); then
    print -ru2 -- "zsh-snippet-expander: csnip is already defined (was snippet-expander.zsh sourced directly?)"
    return 1
fi
if (( ${+functions[csnipx]} )); then
    print -ru2 -- "zsh-snippet-expander: csnipx is already defined (was snippet-expander.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/snippet-expander.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[csnip]} )); then
    print -ru2 -- "zsh-snippet-expander: snippet-expander.zsh did not define csnip"
    return 1
fi
if (( ! ${+functions[csnipx]} )); then
    print -ru2 -- "zsh-snippet-expander: snippet-expander.zsh did not define csnipx"
    return 1
fi

# Move the commands under the extension namespace; the API installs the
# shims on activation.
functions[cze_zsh_snippet_expander____csnip]="${functions[csnip]}"
unfunction csnip
functions[cze_zsh_snippet_expander____csnipx]="${functions[csnipx]}"
unfunction csnipx

cze_zsh_snippet_expander____activate() {
    cze_register_command csnip cze_zsh_snippet_expander____csnip || return 1
    cze_register_command csnipx cze_zsh_snippet_expander____csnipx || return 1
}

cze_zsh_snippet_expander____cleanup() {
    unfunction _csnip_valid _csnip_get cze_zsh_snippet_expander____csnip cze_zsh_snippet_expander____csnipx 2>/dev/null
    return 0
}
