# CyberCore Zsh Extensions loader.
#
# Source from .zshrc after setting, if wanted:
#   CZE_PATH     colon-separated extension roots (default: ./extensions)
#   CZE_ENABLED  extension IDs to load, as an array or a space-separated string
#
# Nothing loads unless it is listed in CZE_ENABLED. A failing extension
# prints one line to stderr and never stops the shell from starting.

# Re-sourcing .zshrc must not reload or re-activate anything.
(( ${+CZE_LOADER_HOME} )) && return 0

typeset -g CZE_LOADER_HOME="${${(%):-%x}:A:h}"

(( ${+CZE_PATH} )) || typeset -g CZE_PATH="$CZE_LOADER_HOME/extensions"

source "$CZE_LOADER_HOME/lib/cze-core.zsh"
source "$CZE_LOADER_HOME/lib/cze-cli.zsh"

() {
    local id
    local -a ids
    ids=(${=${CZE_ENABLED[*]-}})

    cze_find_extensions

    for id in "${ids[@]}"; do
        _cze_load_one "$id" || true
    done
}

return 0
