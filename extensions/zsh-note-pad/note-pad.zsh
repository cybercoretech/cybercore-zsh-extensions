#!/usr/bin/env zsh
#
# zsh-note-pad — freeform per-project scratchpad.
#
# Lighter than zsh-session-continuity: just timestamped notes keyed by
# git root (or cwd outside repos). Good for "remember to..." items.
#
# Commands:
#   cnote add <text...>    Append a timestamped note
#   cnote list [n]         Show last n notes (default 20)
#   cnote tail <n>         Alias for list
#   cnote clear            Delete this project's notes
#   cnote path             Print the notes file

typeset -g CNOTE_DIR="${CNOTE_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/note-pad}"
mkdir -p "$CNOTE_DIR"

_cnote_file() {
  local root
  root="$(git rev-parse --show-toplevel 2>/dev/null)"
  [[ -n "$root" ]] || root="$PWD"
  local key
  key="$(print -r -- "$root" | tr '/ ' '__')"
  print -r -- "$CNOTE_DIR/$key.md"
}

cnote() {
  local action="${1:-list}"
  case "$action" in
    add)
      shift
      (( $# )) || { print "Usage: cnote add <text...>"; return 2; }
      local f
      f="$(_cnote_file)"
      print -r -- "- $(date '+%Y-%m-%d %H:%M') $*" >> "$f"
      print -P "%F{cyan}[cnote]%f noted."
      ;;
    list|tail)
      local n="${2:-20}"
      [[ "$action" == tail && -z "$2" ]] && n=20
      local f
      f="$(_cnote_file)"
      [[ -f "$f" ]] && tail -"$n" "$f" || print "No notes for this project."
      ;;
    clear)
      local f
      f="$(_cnote_file)"
      [[ -f "$f" ]] && rm -- "$f" && print "Cleared." || print "No notes."
      ;;
    path) _cnote_file ;;
    *)
      print "Usage: cnote add <text> | list [n] | clear | path"
      return 2
      ;;
  esac
}
