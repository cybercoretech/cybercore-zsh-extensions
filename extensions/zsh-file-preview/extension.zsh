# zsh-file-preview: CyberCore Zsh Extension API v1 entrypoint.
#
# file-preview.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `zfp` to the API, so the loader owns it and
# `cze unload zsh-file-preview` removes it again.

# Sourced directly already: do not take over the user's own `zfp`.
if (( ${+functions[zfp]} )); then
    print -ru2 -- "zsh-file-preview: zfp is already defined (was file-preview.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/file-preview.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[zfp]} )); then
    print -ru2 -- "zsh-file-preview: file-preview.zsh did not define zfp"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `zfp` shim on activation.
functions[cze_zsh_file_preview____zfp]="${functions[zfp]}"
unfunction zfp

cze_zsh_file_preview____activate() {
    cze_register_command zfp cze_zsh_file_preview____zfp
}

cze_zsh_file_preview____cleanup() {
    unfunction _zfp_open _zfp_collect _zfp_preview_text _zfp_editor cze_zsh_file_preview____zfp 2>/dev/null
    return 0
}
