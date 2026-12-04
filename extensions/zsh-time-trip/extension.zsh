# zsh-time-trip: CyberCore Zsh Extension API v1 entrypoint.
#
# time-trip.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `ctrip` to the API, so the loader owns it and
# `cze unload zsh-time-trip` removes it again.

# Sourced directly already: do not take over the user's own `ctrip`.
if (( ${+functions[ctrip]} )); then
    print -ru2 -- "zsh-time-trip: ctrip is already defined (was time-trip.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/time-trip.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[ctrip]} )); then
    print -ru2 -- "zsh-time-trip: time-trip.zsh did not define ctrip"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `ctrip` shim on activation.
functions[cze_zsh_time_trip____ctrip]="${functions[ctrip]}"
unfunction ctrip

cze_zsh_time_trip____activate() {
    cze_register_command ctrip cze_zsh_time_trip____ctrip
}

cze_zsh_time_trip____cleanup() {
    unfunction cze_zsh_time_trip____ctrip 2>/dev/null
    return 0
}
