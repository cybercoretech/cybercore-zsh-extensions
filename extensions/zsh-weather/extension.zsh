# zsh-weather: CyberCore Zsh Extension API v1 entrypoint.
#
# weather.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cwx` to the API, so the loader owns it and
# `cze unload zsh-weather` removes it again.

# Sourced directly already: do not take over the user's own `cwx`.
if (( ${+functions[cwx]} )); then
    print -ru2 -- "zsh-weather: cwx is already defined (was weather.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/weather.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cwx]} )); then
    print -ru2 -- "zsh-weather: weather.zsh did not define cwx"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cwx` shim on activation.
functions[cze_zsh_weather____cwx]="${functions[cwx]}"
unfunction cwx

cze_zsh_weather____activate() {
    cze_register_command cwx cze_zsh_weather____cwx
}

cze_zsh_weather____cleanup() {
    unfunction cze_zsh_weather____cwx 2>/dev/null
    return 0
}
