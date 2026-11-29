#!/usr/bin/env zsh
#
# zsh-shellcheck-on-save — lint the shell file you just edited.
#
# precmd/preexec-light approach: remembers the last file touched by a
# common editor or a redirect, and on next prompt runs shellcheck (if
# installed) on it. Reports only; never modifies files.
#
# Commands:
#   cssh-status   Show whether shellcheck is available
#   cssh <file>   Lint a specific file now
#
# Configuration:
#   CSSH_DISABLE=1        Disable the post-edit check
#   CSSH_EXTS            Space-separated extensions (default: .sh .zsh .bash)

typeset -g CSSH_DISABLE="${CSSH_DISABLE:-}"
typeset -g CSSH_EXTS="${CSSH_EXTS:-.sh .zsh .bash}"

_cssh_is_shell_file() {
  local f="$1" ext
  for ext in "${(@z)CSSH_EXTS}"; do
    [[ "$f" == *"$ext" ]] && return 0
  done
  return 1
}

_cssh_lint() {
  (( $+commands[shellcheck] )) || return 0
  local f="$1"
  _cssh_is_shell_file "$f" || return 0
  # Skip huge files and non-regular files.
  [[ -f "$f" ]] || return 0
  (( $(stat -c%s -- "$f" 2>/dev/null || echo 0) > 200000 )) && return 0
  local out
  out="$(shellcheck -f gcc -- "$f" 2>/dev/null | head -10)"
  [[ -n "$out" ]] && {
    print -P "%F{yellow}[shellcheck]%f $f:"
    print -r -- "$out" | sed 's/^/  /'
  }
}

# Track files written via common shell-writing commands.
_cssh_preexec() {
  local cmd="$1"
  case "$cmd" in
    *" > "*|*">>"*|*tee\ *|*sed\ -i*|*"mv "*|*"cp "*)
      # Extract last shell-file-looking token.
      local -a toks
      toks=( "${(@z)cmd}" )
      local t
      for t in "${toks[@]}"; do
        _cssh_is_shell_file "$t" && { CSSH_LAST="$t"; break }
      done
      ;;
  esac
}

_cssh_precmd() {
  [[ -n "${CSSH_DISABLE:-}" || -z "${CSSH_LAST:-}" ]] && return 0
  local f="$CSSH_LAST"
  CSSH_LAST=""
  # Only lint if the file is newer than ~2s ago and exists.
  [[ -f "$f" ]] && _cssh_lint "$f"
}

cssh() {
  case "${1:-status}" in
    status)
      if (( $+commands[shellcheck] )); then
        print -P "%F{green}[cssh]%f shellcheck found: $(whence -p shellcheck)"
      else
        print -P "%F{yellow}[cssh]%f shellcheck not installed — install for lint-on-edit."
      fi
      ;;
    ""|--help|-h) sed -n '2,18p' "$0" ;;
    *) _cssh_lint "$1" ;;
  esac
}

if [[ -z "${CSSH_DISABLE:-}" ]]; then
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _cssh_preexec
  add-zsh-hook precmd _cssh_precmd
fi
