# zsh-doc-lookup: CyberCore Zsh Extension API v1 entrypoint.
#
# doc-lookup.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cdoc` to the API, so the loader owns it and
# `cze unload zsh-doc-lookup` removes it again.

# Sourced directly already: do not take over the user's own `cdoc`.
if (( ${+functions[cdoc]} )); then
    print -ru2 -- "zsh-doc-lookup: cdoc is already defined (was doc-lookup.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/doc-lookup.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cdoc]} )); then
    print -ru2 -- "zsh-doc-lookup: doc-lookup.zsh did not define cdoc"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cdoc` shim on activation.
functions[cze_zsh_doc_lookup____cdoc]="${functions[cdoc]}"
unfunction cdoc

cze_zsh_doc_lookup____activate() {
    cze_register_command cdoc cze_zsh_doc_lookup____cdoc
}

cze_zsh_doc_lookup____cleanup() {
    unfunction cze_zsh_doc_lookup____cdoc 2>/dev/null
    return 0
}
