# zsh-job-remind: CyberCore Zsh Extension API v1 entrypoint.
#
# job-remind.zsh stays the standalone plugin and is not changed. This
# file sources it, takes back the hooks it adds, and registers `cjr` and
# its precmd hook through the API, so `cze unload zsh-job-remind`
# removes them again.

# Sourced directly already: do not take over the user's own `cjr`.
if (( ${+functions[cjr]} )); then
    print -ru2 -- "zsh-job-remind: cjr is already defined (was job-remind.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/job-remind.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cjr]} )); then
    print -ru2 -- "zsh-job-remind: job-remind.zsh did not define cjr"
    return 1
fi

# The standalone file adds its own hooks while it is sourced. Take them
# back so the only copies are the ones the API registers and removes.
autoload -Uz add-zsh-hook
add-zsh-hook -d precmd _cjr_check

functions[cze_zsh_job_remind____cjr]="${functions[cjr]}"
unfunction cjr

cze_zsh_job_remind____precmd() { _cjr_check "$@"; }

cze_zsh_job_remind____activate() {
    cze_register_command cjr cze_zsh_job_remind____cjr || return 1

    # Same switch as the standalone plugin: no hooks while disabled.
    [[ -n "${CJR_DISABLE:-}" ]] && return 0

    cze_register_hook precmd cze_zsh_job_remind____precmd
}

cze_zsh_job_remind____cleanup() {
    unfunction _cjr_check cze_zsh_job_remind____cjr \
        cze_zsh_job_remind____precmd 2>/dev/null
    return 0
}
