# zsh-pipeline-explainer: CyberCore Zsh Extension API v1 entrypoint.
#
# pipeline-explainer.zsh stays the standalone plugin and is not changed. This file
# sources it and hands `cpe` to the API, so the loader owns it and
# `cze unload zsh-pipeline-explainer` removes it again.

# Sourced directly already: do not take over the user's own `cpe`.
if (( ${+functions[cpe]} )); then
    print -ru2 -- "zsh-pipeline-explainer: cpe is already defined (was pipeline-explainer.zsh sourced directly?)"
    return 1
fi

source "${${(%):-%x}:A:h}/pipeline-explainer.zsh"

# Check what the file defined rather than trusting its exit status.
if (( ! ${+functions[cpe]} )); then
    print -ru2 -- "zsh-pipeline-explainer: pipeline-explainer.zsh did not define cpe"
    return 1
fi

# Move the command under the extension namespace; the API installs the
# `cpe` shim on activation.
functions[cze_zsh_pipeline_explainer____cpe]="${functions[cpe]}"
unfunction cpe

cze_zsh_pipeline_explainer____activate() {
    cze_register_command cpe cze_zsh_pipeline_explainer____cpe
}

cze_zsh_pipeline_explainer____cleanup() {
    unfunction _cpe_rule _cpe_explain_stage cze_zsh_pipeline_explainer____cpe 2>/dev/null
    return 0
}
