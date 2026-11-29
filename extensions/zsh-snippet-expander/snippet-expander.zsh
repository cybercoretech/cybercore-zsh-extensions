#!/usr/bin/env zsh
#
# zsh-snippet-expander — named command snippets you trigger on demand.
#
# Store a trigger -> command mapping, then run it with `csnipx`.
# Unlike aliases, snippets can take arguments appended at run time and
# are meant for multi-step or context-heavy commands.
#
# Commands:
#   csnip add <trigger> <command...>   Save a snippet
#   csnip rm <trigger>                 Delete a snippet
#   csnip list                         List snippets
#   csnipx <trigger> [args...]         Show then run the snippet
#   csnipx -n <trigger> [args...]      Print the expanded command only
#
# Configuration:
#   CSNIP_FILE   Snippets file (default: ${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/snippet-expander/snippets)
#                Format: trigger<TAB>command (one per line)

typeset -g CSNIP_FILE="${CSNIP_FILE:-${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/snippet-expander/snippets}"
mkdir -p "${CSNIP_FILE:h}"
[[ -f "$CSNIP_FILE" ]] || : > "$CSNIP_FILE"

_csnip_valid() {
  [[ "$1" =~ '^[a-zA-Z0-9_-]+$' ]]
}

_csnip_get() {
  awk -F '\t' -v t="$1" '$1 == t { print $2; exit }' "$CSNIP_FILE"
}

csnip() {
  local action="${1:-list}"
  case "$action" in
    add)
      shift
      local t="$1"; shift
      _csnip_valid "$t" || { print "Usage: csnip add <trigger> <command...>  (trigger: a-z 0-9 _ -)"; return 2; }
      (( $# )) || { print "csnip: command required"; return 2; }
      local cmd="${(j: :)@}"
      awk -F '\t' -v t="$t" '$1 != t' "$CSNIP_FILE" > "$CSNIP_FILE.tmp.$$"
      print -r -- "$t	$cmd" >> "$CSNIP_FILE.tmp.$$"
      mv -- "$CSNIP_FILE.tmp.$$" "$CSNIP_FILE"
      print -r -- "Snippet '$t' saved."
      ;;
    rm|del|delete)
      [[ -n "$2" ]] || { print "Usage: csnip rm <trigger>"; return 2; }
      awk -F '\t' -v t="$2" '$1 != t' "$CSNIP_FILE" > "$CSNIP_FILE.tmp.$$"
      mv -- "$CSNIP_FILE.tmp.$$" "$CSNIP_FILE"
      print "Removed '$2'."
      ;;
    list|"")
      awk -F '\t' 'NF { printf "%-15s %s\n", $1, $2 }' "$CSNIP_FILE"
      ;;
    *)
      print "Usage: csnip add <trigger> <cmd...> | rm <trigger> | list"
      return 2
      ;;
  esac
}

csnipx() {
  local dry=0
  [[ "$1" == "-n" ]] && { dry=1; shift; }
  local t="$1"; shift
  [[ -n "$t" ]] || { print "Usage: csnipx [-n] <trigger> [args...]"; return 2; }
  local cmd="$(_csnip_get "$t")"
  [[ -n "$cmd" ]] || { print -u2 "csnipx: no such snippet: $t"; return 1; }
  local full="$cmd"
  (( $# )) && full+=" $*"
  if (( dry )); then
    print -r -- "$full"
    return 0
  fi
  print -P "%F{cyan}[csnipx]%f $full"
  # Execute via eval so pipes/redirections in the snippet work.
  eval "$full"
}
