#!/usr/bin/env zsh
#
# zsh-edit-last — pull recent history entries back into the ZLE buffer
# for editing before re-running.
#
# Commands:
#   cel          Put the last command into the edit buffer (does not run)
#   cel <n>      Put the nth-from-last command into the buffer
#   cel run <n>  Re-run the nth-from-last command immediately
#
# `cel` uses `print -z`, which requires an interactive shell with ZLE.
# In scripts it prints the command instead.

cel() {
  local mode=edit n=1
  if [[ "$1" == "run" ]]; then mode=run; shift; fi
  n="${1:-1}"
  [[ "$n" == <-> && "$n" -ge 1 ]] || { print "Usage: cel [run] [n]"; return 2; }

  local cmd
  cmd="$(fc -ln -"$n" 2>/dev/null | head -1 | sed 's/^ *[0-9][0-9]* *//')"
  [[ -n "$cmd" ]] || { print -u2 "cel: no history entry #$n"; return 1; }

  case "$mode" in
    run)
      print -r -- "$cmd"
      eval "$cmd"
      ;;
    edit)
      if [[ -o zle ]] || [[ -n "$ZLE_STATE" ]]; then
        print -z -- "$cmd"
      else
        print -r -- "$cmd"
        print -P "%F{yellow}[cel]%f (non-interactive — printed instead of editing)"
      fi
      ;;
  esac
}
