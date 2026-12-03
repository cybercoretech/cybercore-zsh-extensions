# zsh-log-summarizer: CyberCore Zsh Extension API v1 entrypoint.
#
# log-summarizer.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cls` to the API, so the loader owns it and
# `cze unload zsh-log-summarizer` removes it again.

# Sourced directly already: do not take over the user's own `cls`.
if (( ${+functions[cls]} )); then
    print -ru2 -- "zsh-log-summarizer: cls is already defined (was log-summarizer.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/log-summarizer.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cls]} )); then
    print -ru2 -- "zsh-log-summarizer: log-summarizer.zsh did not define cls"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cls` shim on activation.
functions[cze_zsh_log_summarizer____cls]="${functions[cls]}"
unfunction cls

cze_zsh_log_summarizer____activate() {
    cze_register_command cls cze_zsh_log_summarizer____cls
}

cze_zsh_log_summarizer____cleanup() {
    unfunction _cls_digest cze_zsh_log_summarizer____cls 2>/dev/null
    return 0
}
