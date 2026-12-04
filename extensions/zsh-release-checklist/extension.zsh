# zsh-release-checklist: CyberCore Zsh Extension API v1 entrypoint.
#
# release-checklist.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `crc` to the API, so the loader owns it and
# `cze unload zsh-release-checklist` removes it again.

# Sourced directly already: do not take over the user's own `crc`.
if (( ${+functions[crc]} )); then
    print -ru2 -- "zsh-release-checklist: crc is already defined (was release-checklist.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/release-checklist.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[crc]} )); then
    print -ru2 -- "zsh-release-checklist: release-checklist.zsh did not define crc"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `crc` shim on activation.
functions[cze_zsh_release_checklist____crc]="${functions[crc]}"
unfunction crc

cze_zsh_release_checklist____activate() {
    cze_register_command crc cze_zsh_release_checklist____crc
}

cze_zsh_release_checklist____cleanup() {
    unfunction _crc_base _crc_mark cze_zsh_release_checklist____crc 2>/dev/null
    return 0
}
