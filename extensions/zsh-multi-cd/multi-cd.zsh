#!/usr/bin/env zsh
#
# zsh-multi-cd — directory jump stack.
#
# Every cd pushes the previous directory onto a stack (deduplicated,
# capped). Jump back through history without retyping paths.
# Complements `cdj` (named marks + frecency) — this is pure recency.
#
# Commands:
#   mcd back [n]     cd to the nth-previous directory (default 1)
#   mcd list         Show the stack, most recent first
#   mcd jump <n>     Same as `mcd back n`
#   mcd clear        Empty the stack
#   mcd path         Print stack file location
#
# Configuration:
#   MCD_FILE   Stack file (default: ${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/multi-cd/stack)
#   MCD_MAX    Max stack depth (default: 50)

typeset -g MCD_FILE="${MCD_FILE:-${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/multi-cd/stack}"
typeset -g MCD_MAX="${MCD_MAX:-50}"
mkdir -p "${MCD_FILE:h}"
[[ -f "$MCD_FILE" ]] || : > "$MCD_FILE"

_mcd_load() { cat "$MCD_FILE"; }

_mcd_push() {
  # $1 = directory to record (usually $OLDPWD).
  local d="$1"
  [[ -n "$d" && -d "$d" ]] || return 0
  # Skip if already top of stack.
  local top
  top="$(_mcd_load | head -1)"
  [[ "$top" == "$d" ]] && return 0
  {
    print -r -- "$d"
    _mcd_load | grep -vxF -- "$d" | head -n $(( MCD_MAX - 1 ))
  } > "$MCD_FILE.tmp.$$"
  mv -- "$MCD_FILE.tmp.$$" "$MCD_FILE"
}

_mcd_precmd() {
  # After every command, if PWD changed since last check, push old dir.
  if [[ -n "${MCD_LAST:-}" && "$MCD_LAST" != "$PWD" ]]; then
    _mcd_push "$MCD_LAST"
  fi
  MCD_LAST="$PWD"
}

mcd() {
  local action="${1:-list}"
  case "$action" in
    back|jump)
      local n="${2:-1}"
      [[ "$n" == <-> && "$n" -ge 1 ]] || { print "Usage: mcd back <n>"; return 2; }
      local target
      target="$(_mcd_load | sed -n "${n}p")"
      [[ -n "$target" && -d "$target" ]] || { print -u2 "mcd: no entry #$n (or dir gone)"; return 1; }
      cd -- "$target" && print -P "%F{cyan}[mcd]%f $PWD"
      ;;
    list)
      local i=0 d mark
      while IFS= read -r d; do
        (( ++i ))
        [[ -d "$d" ]] && mark="" || mark=" (missing)"
        print -r -- "$i) $d$mark"
      done < <(_mcd_load)
      ;;
    clear)
      : > "$MCD_FILE"; print "Stack cleared."
      ;;
    path) print "$MCD_FILE" ;;
    *)
      print "Usage: mcd back [n] | mcd list | mcd clear | mcd path"
      return 2
      ;;
  esac
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _mcd_precmd
