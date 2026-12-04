# CyberCore Zsh Extension API v1: the `cze` command.
# Requires lib/cze-core.zsh. It reports state and runs only the
# load/unload requests it is given; it never runs anything on its own.

# Last load/unload error per extension ID, kept for `cze status/doctor`.
typeset -gA CZE_LAST_ERROR

# _cze_load_one ID: load ID, printing one line to stderr on failure.
_cze_load_one() {
    local id="$1" message

    if cze_load "$id"; then
        unset "CZE_LAST_ERROR[$id]"
        return 0
    fi

    message="$CZE_LOAD_ERROR"
    [[ -n "$CZE_ROLLBACK_ERROR" ]] &&
        message+=" (rollback: $CZE_ROLLBACK_ERROR)"

    CZE_LAST_ERROR[$id]="$message"
    print -ru2 -- "cze: $id: $message"
    return 1
}

_cze_enabled_ids() {
    print -rl -- ${=${CZE_ENABLED[*]-}}
}

_cze_help() {
    print -r -- "usage: cze <command> [id...]

commands:
  list            show every discovered extension and its state
  status [id...]  show state and last error (all known extensions by default)
  load <id>...    load extensions and their dependencies
  unload <id>...  deactivate extensions, in the order given
  doctor          check CZE_PATH, manifests and CZE_ENABLED (read-only)
  help            show this help"
}

_cze_list() {
    local id

    if (( ! ${#CZE_DIR} )); then
        print -r -- "No extensions found in CZE_PATH: ${CZE_PATH:-(empty)}"
        return 0
    fi

    for id in "${(@ok)CZE_DIR}"; do
        printf '%-24s %-9s %s\n' "$id" "${CZE_STATE[$id]:-inactive}" \
            "${CZE_DIR[$id]}"
    done
}

_cze_status() {
    local id key rc=0
    local -a ids

    if (( $# )); then
        ids=("$@")
    else
        ids=(${(ou)${(@k)CZE_DIR}} ${(@k)CZE_STATE} $(_cze_enabled_ids))
        ids=(${(ou)ids})
    fi

    for id in "${ids[@]}"; do
        if [[ -z "${CZE_DIR[$id]-}" && -z "${CZE_STATE[$id]-}" ]]; then
            print -ru2 -- "cze: unknown extension: $id"
            rc=1
            continue
        fi

        print -r -- "$id: ${CZE_STATE[$id]:-inactive}"
        [[ -n "${CZE_LAST_ERROR[$id]-}" ]] &&
            print -r -- "  error: ${CZE_LAST_ERROR[$id]}"
        for key in "${(@ok)CZE_WIDGET_STUB}"; do
            [[ "$key" == "$id:"* ]] &&
                print -r -- "  widget ${key#*:}: pass-through left (wrapped again by another plugin)"
        done
    done

    return $rc
}

_cze_load() {
    local id rc=0

    if (( ! $# )); then
        print -ru2 -- "usage: cze load <id>..."
        return 2
    fi

    for id in "$@"; do
        # Pick up extensions added since start-up.
        [[ -n "${CZE_DIR[$id]-}" ]] || cze_find_extensions

        if _cze_load_one "$id"; then
            print -r -- "loaded $id"
        else
            rc=1
        fi
    done

    return $rc
}

_cze_unload() {
    local id rc=0

    if (( ! $# )); then
        print -ru2 -- "usage: cze unload <id>..."
        return 2
    fi

    for id in "$@"; do
        if cze_deactivate "$id"; then
            unset "CZE_LAST_ERROR[$id]"
            print -r -- "unloaded $id"
        else
            CZE_LAST_ERROR[$id]="$CZE_LOAD_ERROR"
            print -ru2 -- "cze: $id: $CZE_LOAD_ERROR"
            rc=1
        fi
    done

    return $rc
}

_cze_doctor() {
    local root dir manifest id state
    local -i problems=0
    local -A first saved_meta
    local -a saved_deps
    local saved_error="$CZE_LOAD_ERROR"

    _cze_problem() {
        (( problems++ ))
        print -r -- "  $1  $2"
    }

    # Manifest parsing writes CZE_META/CZE_DEPS/CZE_LOAD_ERROR: restore them.
    saved_meta=("${(@kv)CZE_META}")
    saved_deps=("${CZE_DEPS[@]}")

    if [[ -z "${CZE_PATH-}" ]]; then
        _cze_problem warn "CZE_PATH is empty; no extensions can be found"
    fi

    for root in "${(@s.:.)CZE_PATH}"; do
        [[ -n "$root" ]] || continue

        if [[ ! -d "$root" ]]; then
            _cze_problem warn "CZE_PATH root not found: $root"
            continue
        fi

        for dir in "$root"/*(N/); do
            manifest="$dir/extension.conf"
            [[ -f "$manifest" ]] || continue

            if ! cze_parse_manifest "$manifest"; then
                _cze_problem error "invalid manifest: $manifest: $CZE_LOAD_ERROR"
                continue
            fi

            id="${CZE_META[manifest:id]}"
            if [[ -n "${first[$id]-}" ]]; then
                _cze_problem warn "$id: $dir is hidden by ${first[$id]}"
            else
                first[$id]="$dir"
            fi
        done
    done

    CZE_META=("${(@kv)saved_meta}")
    CZE_DEPS=("${saved_deps[@]}")
    CZE_LOAD_ERROR="$saved_error"

    for id in $(_cze_enabled_ids); do
        state="${CZE_STATE[$id]:-inactive}"

        if [[ -z "${CZE_DIR[$id]-}" ]]; then
            _cze_problem error "enabled extension not found: $id"
        elif [[ "$state" == failed ]]; then
            _cze_problem error "$id: failed to load: ${CZE_LAST_ERROR[$id]:-unknown error}"
        elif [[ "$state" != active ]]; then
            _cze_problem warn "$id: enabled but not active ($state)"
        fi
    done

    unfunction _cze_problem

    if (( problems )); then
        print -r -- "cze doctor: $problems problem(s) found"
        return 1
    fi

    print -r -- "cze doctor: no problems found"
    return 0
}

cze() {
    local command="${1-help}"
    (( $# )) && shift

    case "$command" in
        list)           _cze_list ;;
        status)         _cze_status "$@" ;;
        load)           _cze_load "$@" ;;
        unload)         _cze_unload "$@" ;;
        doctor)         _cze_doctor ;;
        help|-h|--help) _cze_help ;;
        *)
            print -ru2 -- "cze: unknown command: $command"
            print -ru2 -- "Run 'cze help' for usage."
            return 2
            ;;
    esac
}
