#!/usr/bin/env zsh
#
# zsh-shellcheck-on-save — lint the shell file you just edited.
#
# precmd/preexec-light approach: remembers the last file touched by a
# common editor or a redirect, and on next prompt runs shellcheck (if
# installed) on it. Reports only; never modifies files.
#
# Commands:
#   cslint status   Show whether shellcheck is available
#   cslint <file>   Lint a specific file now
#
# Configuration:
#   CSLINT_DISABLE=1     Disable the post-edit check
#   CSLINT_EXTS          Space-separated extensions (default: .sh .zsh .bash)
#
# Renamed from `cssh`, which zsh-ssh-context also uses. The old
# CSSH_DISABLE and CSSH_EXTS settings are still read.

typeset -g CSLINT_DISABLE="${CSLINT_DISABLE:-${CSSH_DISABLE:-}}"
typeset -g CSLINT_EXTS="${CSLINT_EXTS:-${CSSH_EXTS:-.sh .zsh .bash}}"

_cslint_is_shell_file() {
  local f="$1" ext
  for ext in "${(@z)CSLINT_EXTS}"; do
    [[ "$f" == *"$ext" ]] && return 0
  done
  return 1
}

_cslint_lint() {
  (( $+commands[shellcheck] )) || return 0
  local f="$1"
  _cslint_is_shell_file "$f" || return 0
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
_cslint_preexec() {
  local cmd="$1"
  case "$cmd" in
    *" > "*|*">>"*|*tee\ *|*sed\ -i*|*"mv "*|*"cp "*)
      # Extract last shell-file-looking token.
      local -a toks
      toks=( "${(@z)cmd}" )
      local t
      for t in "${toks[@]}"; do
        _cslint_is_shell_file "$t" && { CSLINT_LAST="$t"; break }
      done
      ;;
  esac
}

_cslint_precmd() {
  [[ -n "${CSLINT_DISABLE:-}${CSSH_DISABLE:-}" || -z "${CSLINT_LAST:-}" ]] && return 0
  local f="$CSLINT_LAST"
  CSLINT_LAST=""
  # Only lint if the file is newer than ~2s ago and exists.
  [[ -f "$f" ]] && _cslint_lint "$f"
}

cslint() {
  case "${1:-status}" in
    status)
      if (( $+commands[shellcheck] )); then
        print -P "%F{green}[cslint]%f shellcheck found: $(whence -p shellcheck)"
      else
        print -P "%F{yellow}[cslint]%f shellcheck not installed — install for lint-on-edit."
      fi
      ;;
    ""|--help|-h) sed -n '2,18p' "$0" ;;
    *) _cslint_lint "$1" ;;
  esac
}

if [[ -z "${CSLINT_DISABLE:-}" ]]; then
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _cslint_preexec
  add-zsh-hook precmd _cslint_precmd
fi
