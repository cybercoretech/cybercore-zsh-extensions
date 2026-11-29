#!/usr/bin/env zsh
#
# zsh-ssh-context — per-host notes and quick-connect for SSH.
#
# Store a note beside each SSH alias/host ("prod runs kubernetes",
# "bastion jumps to db"). Looking a host up prints the note and the
# suggested ssh command — you run it yourself.
#
# Commands:
#   cssh mark <host> <note...>   Save/update a note for a host
#   cssh <host>                  Show note + suggested ssh command
#   cssh unmark <host>           Remove a host's note
#   cssh list                    List all saved hosts
#   cssh path                    Print the data file location
#
# Configuration:
#   CSSH_FILE   Notes file (default: ${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/ssh-context/hosts)
#               Format: host<TAB>note (one per line, # comments allowed)

typeset -g CSSH_FILE="${CSSH_FILE:-${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/ssh-context/hosts}"
mkdir -p "${CSSH_FILE:h}"
[[ -f "$CSSH_FILE" ]] || : > "$CSSH_FILE"

_cssh_find() {
  # Print "note" for host $1, or nothing.
  awk -F '\t' -v h="$1" '$1 == h { print $2; exit }' "$CSSH_FILE"
}

_cssh_set() {
  # Set host $1 note $2 (rest of args joined).
  local h="$1"; shift
  local note="${(j: :)@}"
  [[ -n "$h" && -n "$note" ]] || return 2
  # Remove existing line, append new.
  awk -F '\t' -v h="$h" '$1 != h' "$CSSH_FILE" > "$CSSH_FILE.tmp.$$"
  print -r -- "$h	$note" >> "$CSSH_FILE.tmp.$$"
  mv -- "$CSSH_FILE.tmp.$$" "$CSSH_FILE"
}

cssh() {
  local action="${1:-list}"
  case "$action" in
    mark)
      shift
      local h="$1"; shift
      [[ -n "$h" && -n "$*" ]] || { print "Usage: cssh mark <host> <note...>"; return 2; }
      _cssh_set "$h" "$@" && print -r -- "Noted '$h'."
      ;;
    unmark)
      [[ -n "$2" ]] || { print "Usage: cssh unmark <host>"; return 2; }
      awk -F '\t' -v h="$2" '$1 != h' "$CSSH_FILE" > "$CSSH_FILE.tmp.$$"
      mv -- "$CSSH_FILE.tmp.$$" "$CSSH_FILE"
      print "Removed '$2'."
      ;;
    list)
      awk -F '\t' 'NF && $1 !~ /^#/ { printf "%-20s %s\n", $1, $2 }' "$CSSH_FILE"
      ;;
    path) print "$CSSH_FILE" ;;
    ""|list) ;;
    *)
      # Treat $1 as a host lookup.
      local host="$action" note
      note="$(_cssh_find "$host")"
      if [[ -n "$note" ]]; then
        print -P "%F{cyan}[ssh-context] $host%f"
        print -r -- "  $note"
      else
        print -P "%F{yellow}[ssh-context]%f no note for '$host' (cssh mark $host <note>)"
      fi
      print -r -- "  ssh $host"
      ;;
  esac
}
