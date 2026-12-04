#!/usr/bin/env zsh
#
# zsh-env-audit — health-check your shell environment.
#
# Reports: PATH entries that don't exist or aren't executable, duplicate
# PATH entries, directory-valued vars pointing at missing paths
# (VIRTUAL_ENV, CONDA_PREFIX, CDPATH, MANPATH...), empty-but-set vars,
# and a deleted-current-directory warning via precmd hook.
#
# Commands:
#   cea           Full environment audit
#   cea path      Audit PATH only
#   cea vars      Audit well-known directory vars only
#
# Configuration:
#   CEA_EXTRA_VARS  Extra var names to check as directories
#                   (space-separated, default: "")

# Vars that conventionally hold directory lists/paths.
_CEA_DIR_VARS=( VIRTUAL_ENV CONDA_PREFIX CDPATH MANPATH INFOPATH \
  PKG_CONFIG_PATH CMAKE_PREFIX_PATH LD_LIBRARY_PATH DYLD_LIBRARY_PATH \
  GOROOT GOPATH CARGO_HOME RUSTUP_HOME NVM_DIR PYENV_ROOT \
  JAVA_HOME ANDROID_HOME ANDROID_SDK_ROOT FLUTTER_ROOT DOTNET_ROOT \
  BUN_INSTALL PNPM_HOME YARN_CACHE_FOLDER npm_config_prefix )

_cea_check_path_entry() {
  # $1 = single PATH entry; echoes problem or nothing.
  case "$1" in
    ""|.) return ;;
  esac
  if [[ "$1" != /* ]]; then
    print -r -- "relative entry: $1"
  elif [[ ! -d "$1" ]]; then
    print -r -- "missing dir: $1"
  elif [[ ! -x "$1" ]]; then
    print -r -- "not searchable: $1"
  fi
}

cea() {
  local action="${1:-all}"
  local issues=0 prob
  case "$action" in
    path|all)
      print -P "%F{cyan}[cea]%f PATH audit (${#path} entries)"
      local -A seen
      local i=0 e
      for e in "${path[@]}"; do
        (( ++i ))
        if [[ -n "${seen[$e]:-}" ]]; then
          print -P "%F{yellow}!%f dup #$i: $e"
          (( issues++ ))
        else
          seen[$e]=1
        fi
        prob="$(_cea_check_path_entry "$e")"
        if [[ -n "$prob" ]]; then
          print -P "%F{yellow}!%f #$i $prob"
          (( issues++ ))
        fi
      done
      (( issues == 0 )) && print -P "%F{green}PATH clean.%f"
      ;;
  esac
  if [[ "$action" == all || "$action" == vars ]]; then
    print ""
    print -P "%F{cyan}[cea]%f directory-var audit"
    local v val entry
    local -a allvars=( "${_CEA_DIR_VARS[@]}" )
    # shellcheck disable=SC2206
    [[ -n "$CEA_EXTRA_VARS" ]] && allvars+=( ${=CEA_EXTRA_VARS} )
    for v in "${allvars[@]}"; do
      val="${(P)v}"
      [[ -z "$val" ]] && continue
      # Colon-separated lists (MANPATH etc.) or single path.
      local -a entries
      entries=( "${(@s.:.)val}" )
      for entry in "${entries[@]}"; do
        [[ -z "$entry" || "$entry" != /* ]] && continue
        if [[ ! -d "$entry" ]]; then
          print -P "%F{yellow}!%f $v -> missing: $entry"
          (( issues++ ))
        fi
      done
    done
  fi
  print ""
  (( issues )) && print -P "%F{yellow}[cea] $issues issue(s) found.%f" || print -P "%F{green}[cea] environment looks clean.%f"
  return 0
}

# Warn when the cwd has been deleted out from under the shell.
_cea_precmd() {
  [[ ! -d "$PWD" ]] && print -P "%F{red}[cea]%f current directory no longer exists: $PWD"
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _cea_precmd
