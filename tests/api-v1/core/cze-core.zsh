# CyberCore Zsh Extension API — isolated prototype
setopt extendedglob

typeset -g CZE_ROOT=""
typeset -g CZE_CURRENT=""
typeset -g CZE_LOAD_ERROR=""
typeset -g CZE_ROLLBACK_ERROR=""

typeset -gA CZE_META
typeset -gA CZE_DIR
typeset -gA CZE_STATE
typeset -gA CZE_CMD
typeset -gA CZE_CMD_OWNER

typeset -ga CZE_DEPS
typeset -ga CZE_LOAD_STACK

cze_namespace() {
    local id="$1"
    print -r -- "cze_${id//[^a-zA-Z0-9]/_}__"
}

cze_parse_manifest() {
    local file="$1"
    local line key value id required meta_key
    local -i line_no=0

    local -A parsed_meta seen
    local -a parsed_deps

    parsed_meta=()
    parsed_deps=()
    seen=()

    # Each parse attempt owns its error state.
    CZE_LOAD_ERROR=""

    [[ -f "$file" ]] || {
        CZE_LOAD_ERROR="Manifest not found: $file"
        return 1
    }

    while IFS= read -r line || [[ -n "$line" ]]; do
        (( line_no++ ))

        # Accept CRLF files without retaining the carriage return.
        line="${line%%$'\r'}"

        [[ -z "$line" ]] && continue
        [[ "$line" == \#* ]] && continue

        if [[ "$line" != *=* ]]; then
            CZE_LOAD_ERROR="Invalid manifest line $line_no"
            return 1
        fi

        key="${line%%=*}"
        value="${line#*=}"

        if [[ "$key" != [a-zA-Z0-9._-]## ]]; then
            CZE_LOAD_ERROR="Invalid manifest key at line $line_no"
            return 1
        fi

        # Reject leading/trailing whitespace instead of silently
        # changing the value supplied by the extension author.
        if [[ -z "$value" ||
              "$value" == [[:space:]]* ||
              "$value" == *[[:space:]] ]]; then
            CZE_LOAD_ERROR="Invalid manifest value at line $line_no"
            return 1
        fi

        # Every manifest key, including dependency.required, is unique.
        if [[ -n "${seen[$key]-}" ]]; then
            if [[ "$key" == "dependency.required" ]]; then
                CZE_LOAD_ERROR="Duplicate dependency declaration: $value"
            else
                CZE_LOAD_ERROR="Duplicate manifest key: $key"
            fi
            return 1
        fi

        seen[$key]=1

        if [[ "$key" == "dependency.required" ]]; then
            if [[ "$value" != [a-zA-Z0-9._-]## ]]; then
                CZE_LOAD_ERROR="Invalid dependency ID: $value"
                return 1
            fi

            parsed_deps+=("$value")
            continue
        fi

        meta_key="manifest:$key"
        parsed_meta[$meta_key]="$value"
    done < "$file"

    id="${parsed_meta[manifest:id]-}"

    if [[ -z "$id" ]]; then
        CZE_LOAD_ERROR="Manifest missing id"
        return 1
    fi

    if [[ "$id" != [a-zA-Z0-9._-]## ]]; then
        CZE_LOAD_ERROR="Invalid extension ID: $id"
        return 1
    fi

    for required in name version api_version entrypoint; do
        if [[ -z "${parsed_meta[manifest:$required]-}" ]]; then
            CZE_LOAD_ERROR="Manifest missing required field: $required"
            return 1
        fi
    done

    if [[ "${parsed_meta[manifest:api_version]}" != "1" ]]; then
        CZE_LOAD_ERROR="Unsupported API version"
        return 1
    fi

    # Commit only after the complete manifest has passed validation.
    CZE_META=("${(@kv)parsed_meta}")
    CZE_DEPS=("${parsed_deps[@]}")

    return 0
}

cze_register_command() {
    local name="$1"
    local function_name="$2"
    local description="${3-}"
    local current="$CZE_CURRENT"

    if [[ -z "$current" ]]; then
        CZE_LOAD_ERROR="Command registration outside extension context"
        return 1
    fi

    if [[ -n "${CZE_CMD[$name]-}" ]]; then
        CZE_LOAD_ERROR="Command collision: $name"
        return 1
    fi

    local prefix
    prefix="$(cze_namespace "$current")"

    if [[ "$function_name" != ${prefix}* ]]; then
        CZE_LOAD_ERROR="Function ownership violation: $function_name"
        return 1
    fi

    if (( ! $+functions[$function_name] )); then
        CZE_LOAD_ERROR="Command function not defined: $function_name"
        return 1
    fi

    CZE_CMD[$name]="$function_name"
    CZE_CMD_OWNER[$name]="$current"

    return 0
}

cze_unregister_owned_commands() {
    local id="$1"
    local name

    for name in "${(@k)CZE_CMD_OWNER}"; do
        if [[ "${CZE_CMD_OWNER[$name]}" == "$id" ]]; then
            unset "CZE_CMD[$name]"
            unset "CZE_CMD_OWNER[$name]"
        fi
    done
}

cze_find_extensions() {
    local dir manifest id

    # Rebuild discovery state from the current filesystem.
    CZE_DIR=()

    for dir in "$CZE_ROOT"/fixtures/*(N); do
        [[ -d "$dir" ]] || continue
        manifest="$dir/extension.conf"
        [[ -f "$manifest" ]] || continue

        CZE_META=()
        CZE_DEPS=()

        if cze_parse_manifest "$manifest"; then
            id="${CZE_META[manifest:id]}"
            CZE_DIR[$id]="$dir"
        fi
    done
}

cze_load_internal() {
    local id="$1"
    local dir manifest entrypoint prefix fn dep
    local prior="$CZE_CURRENT"

    if [[ "${CZE_STATE[$id]-}" == "active" ]]; then
        return 0
    fi

    if [[ "${CZE_STATE[$id]-}" == "loading" ]]; then
        CZE_LOAD_ERROR="Dependency cycle detected at $id"
        return 1
    fi

    dir="${CZE_DIR[$id]-}"

    if [[ -z "$dir" ]]; then
        CZE_LOAD_ERROR="Extension not found: $id"
        return 1
    fi

    manifest="$dir/extension.conf"

    CZE_META=()
    CZE_DEPS=()

    if ! cze_parse_manifest "$manifest"; then
        return 1
    fi

    if [[ "${CZE_META[manifest:id]}" != "$id" ]]; then
        CZE_LOAD_ERROR="Extension identity mismatch"
        return 1
    fi

    CZE_STATE[$id]="loading"

    # Dependencies are parsed from a separate pass so the global
    # dependency array cannot be overwritten during recursive loading.
    local -a deps
    deps=("${CZE_DEPS[@]}")

    for dep in "${deps[@]}"; do
        if [[ -z "${CZE_DIR[$dep]-}" ]]; then
            CZE_LOAD_ERROR="Missing dependency: $dep required by $id"
            CZE_STATE[$id]="failed"
            return 1
        fi

        if ! cze_load_internal "$dep"; then
            CZE_STATE[$id]="failed"
            return 1
        fi
    done

    CZE_META=()
    CZE_DEPS=()

    if ! cze_parse_manifest "$manifest"; then
        CZE_STATE[$id]="failed"
        return 1
    fi

    entrypoint="${CZE_META[manifest:entrypoint]}"
    prefix="$(cze_namespace "$id")"

    # Reject traversal and absolute entrypoint paths.
    if [[ "$entrypoint" == /* ||
          "$entrypoint" == ".." ||
          "$entrypoint" == ../* ||
          "$entrypoint" == */../* ||
          "$entrypoint" == */.. ]]; then
        CZE_LOAD_ERROR="Unsafe entrypoint path"
        CZE_STATE[$id]="failed"
        return 1
    fi

    if [[ ! -f "$dir/$entrypoint" ]]; then
        CZE_LOAD_ERROR="Entrypoint not found"
        CZE_STATE[$id]="failed"
        return 1
    fi

    source "$dir/$entrypoint" || {
        CZE_LOAD_ERROR="Entrypoint failed: $id"
        CZE_STATE[$id]="failed"
        return 1
    }

    CZE_CURRENT="$id"

    fn="${prefix}__initialize"
    if (( $+functions[$fn] )); then
        "$fn" || {
            cze_unregister_owned_commands "$id"

            local cleanup_fn="${prefix}__cleanup"
            if (( $+functions[$cleanup_fn] )); then
                "$cleanup_fn" || {
                    if [[ -n "$CZE_ROLLBACK_ERROR" ]]; then
                        CZE_ROLLBACK_ERROR+="; "
                    fi
                    CZE_ROLLBACK_ERROR+="Cleanup failed: $id"
                }
            fi

            CZE_CURRENT="$prior"
            CZE_LOAD_ERROR="Initialization failed: $id"
            CZE_STATE[$id]="failed"
            return 1
        }
    fi

    fn="${prefix}__activate"
    if (( $+functions[$fn] )); then
        "$fn" || {
            cze_unregister_owned_commands "$id"

            local cleanup_fn="${prefix}__cleanup"
            if (( $+functions[$cleanup_fn] )); then
                "$cleanup_fn" || {
                    if [[ -n "$CZE_ROLLBACK_ERROR" ]]; then
                        CZE_ROLLBACK_ERROR+="; "
                    fi
                    CZE_ROLLBACK_ERROR+="Cleanup failed: $id"
                }
            fi

            CZE_CURRENT="$prior"
            CZE_LOAD_ERROR="Activation failed: $id"
            CZE_STATE[$id]="failed"
            return 1
        }
    fi

    CZE_CURRENT="$prior"
    CZE_STATE[$id]="active"

    return 0
}

cze_load() {
    CZE_ROLLBACK_ERROR=""
    cze_load_internal "$@"
}

cze_deactivate() {
    local id="$1"
    local prefix fn prior="$CZE_CURRENT"

    if [[ "${CZE_STATE[$id]-}" != "active" ]]; then
        CZE_LOAD_ERROR="Extension is not active: $id"
        return 1
    fi

    # Prevent deactivation while active extensions require this extension.
    local candidate candidate_dir candidate_manifest dep
    local saved_load_error="$CZE_LOAD_ERROR"
    local -A saved_meta
    local -a saved_deps candidate_deps dependents

    saved_meta=("${(@kv)CZE_META}")
    saved_deps=("${CZE_DEPS[@]}")
    dependents=()

    for candidate in "${(@k)CZE_STATE}"; do
        [[ "$candidate" == "$id" ]] && continue
        [[ "${CZE_STATE[$candidate]-}" == "active" ]] || continue

        candidate_dir="${CZE_DIR[$candidate]-}"
        candidate_manifest="$candidate_dir/extension.conf"

        if [[ -z "$candidate_dir" || ! -f "$candidate_manifest" ]]; then
            CZE_META=("${(@kv)saved_meta}")
            CZE_DEPS=("${saved_deps[@]}")
            CZE_LOAD_ERROR="Unable to verify dependencies of active extension: $candidate"
            return 1
        fi

        CZE_META=()
        CZE_DEPS=()

        if ! cze_parse_manifest "$candidate_manifest" ||
           [[ "${CZE_META[manifest:id]-}" != "$candidate" ]]; then
            CZE_META=("${(@kv)saved_meta}")
            CZE_DEPS=("${saved_deps[@]}")
            CZE_LOAD_ERROR="Unable to verify dependencies of active extension: $candidate"
            return 1
        fi

        candidate_deps=("${CZE_DEPS[@]}")
        for dep in "${candidate_deps[@]}"; do
            if [[ "$dep" == "$id" ]]; then
                dependents+=("$candidate")
                break
            fi
        done
    done

    CZE_META=("${(@kv)saved_meta}")
    CZE_DEPS=("${saved_deps[@]}")
    CZE_LOAD_ERROR="$saved_load_error"

    if (( ${#dependents[@]} )); then
        CZE_LOAD_ERROR="Cannot deactivate $id; active dependents: ${(j:, :)dependents}"
        return 1
    fi

    prefix="$(cze_namespace "$id")"
    CZE_CURRENT="$id"

    fn="${prefix}__deactivate"
    if (( $+functions[$fn] )); then
        "$fn" || {
            CZE_CURRENT="$prior"
            CZE_LOAD_ERROR="Deactivation failed: $id"
            return 1
        }
    fi

    cze_unregister_owned_commands "$id"

    fn="${prefix}__cleanup"
    if (( $+functions[$fn] )); then
        "$fn" || {
            CZE_CURRENT="$prior"
            CZE_LOAD_ERROR="Cleanup failed: $id"
            CZE_STATE[$id]="failed"
            return 1
        }
    fi

    CZE_CURRENT="$prior"
    CZE_STATE[$id]="inactive"

    return 0
}
