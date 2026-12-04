# CyberCore Zsh Extension API v1 runtime
# Options are set per function (localoptions), never for the user's shell.

# Colon-separated extension roots. Each root holds one directory per
# extension; the first root that provides an ID wins, as with $PATH.
typeset -g CZE_PATH="${CZE_PATH-}"
typeset -g CZE_CURRENT=""
typeset -g CZE_LOAD_ERROR=""
typeset -g CZE_ROLLBACK_ERROR=""

typeset -gA CZE_META
typeset -gA CZE_DIR
typeset -gA CZE_STATE
typeset -gA CZE_CMD
typeset -gA CZE_CMD_OWNER
typeset -gA CZE_CMD_SHIM
typeset -gA CZE_HOOK_OWNER
typeset -gA CZE_COMPLETION_OWNER
typeset -gA CZE_COMPLETION_FUNCTION
typeset -gA CZE_COMPLETION_PREVIOUS
typeset -gA CZE_COMPLETION_HAD_PREVIOUS
typeset -gA CZE_WIDGET_OWNER       # widget -> extension ID
typeset -gA CZE_WIDGET_TRAMPOLINE  # widget -> core function the widget runs
typeset -gA CZE_WIDGET_PREVIOUS    # widget -> saved copy of what it wrapped
typeset -gA CZE_WIDGET_STUB        # "ID:widget" -> trampoline left as a pass-through
typeset -gi CZE_WIDGET_SEQ=0

typeset -ga CZE_DEPS
typeset -ga CZE_LOAD_STACK

cze_namespace() {
    local id="$1"
    print -r -- "cze_${id//[^a-zA-Z0-9]/_}__"
}

cze_parse_manifest() {
    setopt localoptions extendedglob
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
    setopt localoptions extendedglob
    local name="$1"
    local function_name="$2"
    local description="${3-}"
    local current="$CZE_CURRENT"

    if [[ -z "$current" ]]; then
        CZE_LOAD_ERROR="Command registration outside extension context"
        return 1
    fi

    if [[ "$name" != [a-zA-Z0-9._-]## ]]; then
        CZE_LOAD_ERROR="Invalid command name: $name"
        return 1
    fi

    if [[ -n "${CZE_CMD[$name]-}" ]]; then
        CZE_LOAD_ERROR="Command collision: $name"
        return 1
    fi

    # Never shadow anything the shell already resolves by this name.
    # Expand outside (( )): there a key like a-b would be read as maths.
    # reswords is an array, so it is searched rather than subscripted.
    if [[ "${+functions[$name]}${+aliases[$name]}${+builtins[$name]}" != 000 ]] ||
        (( ${reswords[(Ie)$name]} )); then
        CZE_LOAD_ERROR="Command collision with existing shell name: $name"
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

    # The shim makes the command callable by name. Its normalised body
    # is recorded so cleanup only removes it while it is still ours.
    functions[$name]="$function_name \"\$@\""

    CZE_CMD[$name]="$function_name"
    CZE_CMD_OWNER[$name]="$current"
    CZE_CMD_SHIM[$name]="${functions[$name]}"

    return 0
}

cze_unregister_owned_commands() {
    local id="$1"
    local name

    for name in "${(@k)CZE_CMD_OWNER}"; do
        if [[ "${CZE_CMD_OWNER[$name]}" == "$id" ]]; then
            if (( $+functions[$name] )) &&
                [[ "${functions[$name]}" == "${CZE_CMD_SHIM[$name]-}" ]]; then
                unfunction "$name"
            fi

            unset "CZE_CMD[$name]"
            unset "CZE_CMD_OWNER[$name]"
            unset "CZE_CMD_SHIM[$name]"
        fi
    done
}


cze_register_hook() {
    local hook="${1-}"
    local function_name="${2-}"
    local current="$CZE_CURRENT"
    local prefix hook_key hook_array
    local -a existing_hooks

    if [[ -z "$current" ]]; then
        CZE_LOAD_ERROR="Hook registration outside extension context"
        return 1
    fi

    case "$hook" in
        precmd|preexec|chpwd|periodic|zshaddhistory|zshexit)
            ;;
        *)
            CZE_LOAD_ERROR="Unsupported shell hook: $hook"
            return 1
            ;;
    esac

    prefix="$(cze_namespace "$current")"

    if [[ "$function_name" != ${prefix}* ]]; then
        CZE_LOAD_ERROR="Hook function ownership violation: $function_name"
        return 1
    fi

    if (( ! $+functions[$function_name] )); then
        CZE_LOAD_ERROR="Hook function not defined: $function_name"
        return 1
    fi

    hook_key="${hook}:${function_name}"

    if [[ -n "${CZE_HOOK_OWNER[$hook_key]-}" ]]; then
        CZE_LOAD_ERROR="Duplicate hook registration: $hook $function_name"
        return 1
    fi

    # Do not claim a callback that was already installed independently.
    hook_array="${hook}_functions"
    existing_hooks=()

    if (( $+parameters[$hook_array] )); then
        existing_hooks=("${(@P)hook_array}")
    fi

    if (( ${existing_hooks[(Ie)$function_name]} > 0 )); then
        CZE_LOAD_ERROR="Hook callback already registered: $hook $function_name"
        return 1
    fi

    autoload -Uz add-zsh-hook

    if ! add-zsh-hook "$hook" "$function_name"; then
        CZE_LOAD_ERROR="Unable to register hook: $hook $function_name"
        return 1
    fi

    CZE_HOOK_OWNER[$hook_key]="$current"
    return 0
}

cze_unregister_owned_hooks() {
    local id="$1"
    local key hook function_name

    autoload -Uz add-zsh-hook

    for key in "${(@k)CZE_HOOK_OWNER}"; do
        if [[ "${CZE_HOOK_OWNER[$key]}" == "$id" ]]; then
            hook="${key%%:*}"
            function_name="${key#*:}"

            # The registry is authoritative. Removal is intentionally
            # idempotent if the callback was already removed externally.
            add-zsh-hook -d "$hook" "$function_name" >/dev/null 2>&1 || true

            unset "CZE_HOOK_OWNER[$key]"
        fi
    done
}

cze_register_completion() {
    local command="${1-}"
    local function_name="${2-}"
    local current="$CZE_CURRENT"
    local prefix previous=""
    local had_previous=0

    if [[ -z "$current" ]]; then
        CZE_LOAD_ERROR="Completion registration outside extension context"
        return 1
    fi

    if [[ -z "$command" || -z "$function_name" ]]; then
        CZE_LOAD_ERROR="Completion registration requires a command and function"
        return 1
    fi

    if [[ -z "${CZE_CMD[$command]-}" || "${CZE_CMD_OWNER[$command]-}" != "$current" ]]; then
        CZE_LOAD_ERROR="Completion command is not owned by extension $current: $command"
        return 1
    fi

    if [[ -n "${CZE_COMPLETION_OWNER[$command]-}" ]]; then
        CZE_LOAD_ERROR="Duplicate completion registration: $command"
        return 1
    fi

    prefix="$(cze_namespace "$current")"
    if [[ "$function_name" != ${prefix}* ]]; then
        CZE_LOAD_ERROR="Completion function ownership violation: $function_name"
        return 1
    fi

    if (( ! $+functions[$function_name] )); then
        CZE_LOAD_ERROR="Completion function not defined: $function_name"
        return 1
    fi

    if (( ! $+functions[compdef] || ! $+parameters[_comps] )); then
        CZE_LOAD_ERROR="Completion system is not initialized"
        return 1
    fi

    if [[ -n "${_comps[$command]-}" ]]; then
        previous="${_comps[$command]}"
        had_previous=1
    fi

    if ! compdef "$function_name" "$command"; then
        CZE_LOAD_ERROR="Unable to register completion: $command"
        if (( had_previous )); then
            _comps[$command]="$previous"
        else
            unset "_comps[$command]"
        fi
        return 1
    fi

    if [[ "${_comps[$command]-}" != "$function_name" ]]; then
        CZE_LOAD_ERROR="Completion mapping was not installed: $command"
        if (( had_previous )); then
            _comps[$command]="$previous"
        else
            unset "_comps[$command]"
        fi
        return 1
    fi

    CZE_COMPLETION_OWNER[$command]="$current"
    CZE_COMPLETION_FUNCTION[$command]="$function_name"
    CZE_COMPLETION_PREVIOUS[$command]="$previous"
    CZE_COMPLETION_HAD_PREVIOUS[$command]="$had_previous"

    return 0
}

cze_unregister_owned_completions() {
    local id="$1"
    local command

    for command in "${(@k)CZE_COMPLETION_OWNER}"; do
        if [[ "${CZE_COMPLETION_OWNER[$command]}" == "$id" ]]; then
            # Do not overwrite a mapping changed by another component.
            if (( $+parameters[_comps] )) &&
                [[ "${_comps[$command]-}" == "${CZE_COMPLETION_FUNCTION[$command]}" ]]; then
                if [[ "${CZE_COMPLETION_HAD_PREVIOUS[$command]-0}" == "1" ]]; then
                    _comps[$command]="${CZE_COMPLETION_PREVIOUS[$command]}"
                else
                    unset "_comps[$command]"
                fi
            fi

            unset "CZE_COMPLETION_OWNER[$command]"
            unset "CZE_COMPLETION_FUNCTION[$command]"
            unset "CZE_COMPLETION_PREVIOUS[$command]"
            unset "CZE_COMPLETION_HAD_PREVIOUS[$command]"
        fi
    done
}

# Remove an extension's lifecycle functions once it is no longer active.
# Loading sources the entrypoint again, which defines them anew. Only
# these four names are touched; anything else is the extension's cleanup.
cze_register_widget() {
    setopt localoptions extendedglob
    local widget="${1-}"
    local function_name="${2-}"
    local current="$CZE_CURRENT"
    local prefix tag trampoline previous=""

    if [[ -z "$current" ]]; then
        CZE_LOAD_ERROR="Widget registration outside extension context"
        return 1
    fi

    # Names starting with a dot are zle's fixed builtin widgets.
    if [[ "$widget" != [a-zA-Z0-9_-][a-zA-Z0-9._-]# ]]; then
        CZE_LOAD_ERROR="Invalid widget name: $widget"
        return 1
    fi

    if [[ -n "${CZE_WIDGET_OWNER[$widget]-}" ]]; then
        CZE_LOAD_ERROR="Widget collision: $widget"
        return 1
    fi

    prefix="$(cze_namespace "$current")"

    if [[ "$function_name" != ${prefix}* ]]; then
        CZE_LOAD_ERROR="Widget function ownership violation: $function_name"
        return 1
    fi

    if (( ! ${+functions[$function_name]} )); then
        CZE_LOAD_ERROR="Widget function not defined: $function_name"
        return 1
    fi

    if ! zmodload zsh/zle 2>/dev/null; then
        CZE_LOAD_ERROR="Unable to load zsh/zle for widget: $widget"
        return 1
    fi

    # The widget runs a core-owned trampoline, so the extension may remove
    # its own function in cleanup and the core still controls the chain.
    # The sequence number keeps names unique while a pass-through left by
    # an earlier load is still in someone else's chain.
    (( CZE_WIDGET_SEQ++ ))
    tag="${CZE_WIDGET_SEQ}__${widget//[^a-zA-Z0-9]/_}"
    trampoline="_cze_widget_${tag}"

    if (( ${+widgets[$widget]} )); then
        previous="_cze_widget_previous_${tag}"
        if ! zle -A "$widget" "$previous"; then
            CZE_LOAD_ERROR="Unable to save widget: $widget"
            return 1
        fi
    fi

    functions[$trampoline]="local CZE_PREVIOUS_WIDGET=${(q)previous}
$function_name \"\$@\""

    if ! zle -N "$widget" "$trampoline"; then
        unfunction "$trampoline"
        [[ -n "$previous" ]] && zle -D "$previous"
        CZE_LOAD_ERROR="Unable to register widget: $widget"
        return 1
    fi

    CZE_WIDGET_OWNER[$widget]="$current"
    CZE_WIDGET_TRAMPOLINE[$widget]="$trampoline"
    CZE_WIDGET_PREVIOUS[$widget]="$previous"
    return 0
}

cze_unregister_owned_widgets() {
    local id="$1"
    local widget trampoline previous

    for widget in "${(@k)CZE_WIDGET_OWNER}"; do
        [[ "${CZE_WIDGET_OWNER[$widget]}" == "$id" ]] || continue

        trampoline="${CZE_WIDGET_TRAMPOLINE[$widget]}"
        previous="${CZE_WIDGET_PREVIOUS[$widget]}"

        if [[ "${widgets[$widget]-}" == "user:$trampoline" ]]; then
            # Still the top of the chain: put back exactly what was there.
            if [[ -n "$previous" ]]; then
                zle -A "$previous" "$widget"
                zle -D "$previous"
            else
                zle -D "$widget"
            fi
            unfunction "$trampoline"
        else
            # Another plugin wrapped the widget again and its saved copy
            # still runs our trampoline. Leave a pass-through so that
            # chain keeps working without this extension.
            if [[ -n "$previous" ]]; then
                functions[$trampoline]="zle ${(q)previous} -- \"\$@\""
            else
                functions[$trampoline]="return 0"
            fi
            CZE_WIDGET_STUB[$id:$widget]="$trampoline"
        fi

        unset "CZE_WIDGET_OWNER[$widget]"
        unset "CZE_WIDGET_TRAMPOLINE[$widget]"
        unset "CZE_WIDGET_PREVIOUS[$widget]"
    done
}

cze_remove_lifecycle_functions() {
    local prefix fn
    prefix="$(cze_namespace "$1")"

    for fn in initialize activate deactivate cleanup; do
        (( ${+functions[${prefix}__$fn]} )) && unfunction "${prefix}__$fn"
    done

    return 0
}

cze_find_extensions() {
    local root dir manifest id

    # Rebuild discovery state from the current filesystem.
    CZE_DIR=()

    for root in "${(@s.:.)CZE_PATH}"; do
        [[ -n "$root" && -d "$root" ]] || continue

        for dir in "$root"/*(N); do
            [[ -d "$dir" ]] || continue
            manifest="$dir/extension.conf"
            [[ -f "$manifest" ]] || continue

            CZE_META=()
            CZE_DEPS=()

            if cze_parse_manifest "$manifest"; then
                id="${CZE_META[manifest:id]}"
                [[ -n "${CZE_DIR[$id]-}" ]] && continue
                CZE_DIR[$id]="$dir"
            fi
        done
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
        cze_remove_lifecycle_functions "$id"
        CZE_LOAD_ERROR="Entrypoint failed: $id"
        CZE_STATE[$id]="failed"
        return 1
    }

    CZE_CURRENT="$id"

    fn="${prefix}__initialize"
    if (( $+functions[$fn] )); then
        "$fn" || {
            cze_unregister_owned_commands "$id"
            cze_unregister_owned_hooks "$id"
            cze_unregister_owned_completions "$id"
            cze_unregister_owned_widgets "$id"

            local cleanup_fn="${prefix}__cleanup"
            if (( $+functions[$cleanup_fn] )); then
                "$cleanup_fn" || {
                    if [[ -n "$CZE_ROLLBACK_ERROR" ]]; then
                        CZE_ROLLBACK_ERROR+="; "
                    fi
                    CZE_ROLLBACK_ERROR+="Cleanup failed: $id"
                }
            fi

            cze_remove_lifecycle_functions "$id"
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
            cze_unregister_owned_hooks "$id"
            cze_unregister_owned_completions "$id"
            cze_unregister_owned_widgets "$id"

            local cleanup_fn="${prefix}__cleanup"
            if (( $+functions[$cleanup_fn] )); then
                "$cleanup_fn" || {
                    if [[ -n "$CZE_ROLLBACK_ERROR" ]]; then
                        CZE_ROLLBACK_ERROR+="; "
                    fi
                    CZE_ROLLBACK_ERROR+="Cleanup failed: $id"
                }
            fi

            cze_remove_lifecycle_functions "$id"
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
            cze_unregister_owned_hooks "$id"
            cze_unregister_owned_completions "$id"
            cze_unregister_owned_widgets "$id"

    fn="${prefix}__cleanup"
    if (( $+functions[$fn] )); then
        "$fn" || {
            cze_remove_lifecycle_functions "$id"
            CZE_CURRENT="$prior"
            CZE_LOAD_ERROR="Cleanup failed: $id"
            CZE_STATE[$id]="failed"
            return 1
        }
    fi

    cze_remove_lifecycle_functions "$id"
    CZE_CURRENT="$prior"
    CZE_STATE[$id]="inactive"

    return 0
}
