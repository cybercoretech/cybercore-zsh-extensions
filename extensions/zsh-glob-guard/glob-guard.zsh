#!/usr/bin/env zsh
#
# zsh-glob-guard — warn before destructive commands whose globs expand
# to a large number of files.
#
# A preexec hook scans the command line for glob metacharacters (* ? [)
# following destructive verbs (rm, mv, chmod, chown, rsync --delete,
# find -delete) and counts how many files each glob would match. If a
# glob exceeds ZGG_MAX (default 25), a warning is printed before the
# command runs. It warns only — it never blocks or modifies anything.
#
# Configuration:
#   ZGG_MAX       Expansion threshold (default: 25)
#   ZGG_DISABLE   Set to 1 to turn the hook off without removing the file
#   zgg status    Show hook state and threshold
#   zgg test <cmd> Dry-run the check on a command string

# Verbs that make glob expansion dangerous.
_ZGG_VERBS=( rm mv chmod chown chgrp rsync unlink wipe shred )

_zgg_count_glob() {
  # $1 = glob pattern as typed (relative to $PWD). Prints match count,
  # or "big" for patterns too expensive to expand safely.
  local pat="$1"
  # Recursive or filesystem-root globs can expand to hundreds of
  # thousands of entries — don't try to count them.
  [[ "$pat" == *'**'* || "$pat" == /* || "$pat" == ..* || "$pat" == .* ]] && {
    print -r -- "big"; return
  }
  setopt local_options null_glob
  local -a matches
  matches=( ${~pat} )
  print -r -- "${#matches}"
}

_zgg_check() {
  # $1 = full command line. Prints warnings; returns 0 always.
  local cmd="$1" max="${ZGG_MAX:-25}"
  # Quick reject: no glob chars or no dangerous verb.
  [[ "$cmd" != *[\*\?\[]* ]] && return 0
  # Allow env assignments / sudo wrappers before the verb.
  local -a w
  w=( "${(@z)cmd}" )
  local i=1 v
  while (( i <= ${#w} )); do
    v="${w[i]}"
    [[ "$v" == [A-Za-z_]*=* ]] && (( i++ )) && continue
    [[ "$v" == sudo || "$v" == command || "$v" == nohup ]] && (( i++ )) && continue
    break
  done
  v="${w[i]:-}"
  [[ " ${(j: :)_ZGG_VERBS} " == *" $v "* ]] || {
    # Special case: find ... -delete with globs in path args
    [[ "$v" == find ]] || return 0
    [[ "$cmd" == *-delete* ]] || return 0
  }

  # Scan remaining words for glob patterns and count matches.
  local word count
  for (( ; i <= ${#w}; i++ )); do
    word="${w[i]}"
    [[ "$word" == *[\*\?\[]* ]] || continue
    # Skip flags.
    [[ "$word" == -* ]] && continue
    count="$(_zgg_count_glob "$word")"
    if [[ "$count" == big ]]; then
      print -P "%F{yellow}[glob-guard]%f '$word' is a recursive/root/hidden glob for '$v' — expansion too large to count; review carefully."
    elif (( count >= max )); then
      print -P "%F{yellow}[glob-guard]%f '$word' expands to ~$count files for '$v'."
      print -P "%F{yellow}[glob-guard]%f Review the target before running — Ctrl-C to abort."
    elif (( count > 0 )); then
      print -P "%F{cyan}[glob-guard]%f '$word' -> $count file(s)."
    fi
  done
}

_zgg_preexec() {
  (( ${+ZGG_DISABLE} )) && return 0
  _zgg_check "$1"
}

zgg() {
  case "$1" in
    status)
      print -r -- "glob-guard: $([[ -n "${ZGG_DISABLE:-}" ]] && print disabled || print enabled) (ZGG_MAX=${ZGG_MAX:-25})"
      ;;
    test)
      shift
      _zgg_check "$*"
      ;;
    *)
      print "Usage: zgg status | zgg test <command>"
      return 2
      ;;
  esac
}

[[ -z "${ZGG_DISABLE:-}" ]] && {
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _zgg_preexec
}
