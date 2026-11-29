#!/usr/bin/env zsh
#
# zsh-man-pages — man fallback chain: man → tldr → --help → whatis.
#
# Replaces `man` behavior *only when explicitly invoked* via `cman`.
# Never shadows the real `man` command.
#
# Commands:
#   cman <cmd>     Show docs using the best available source
#   cman -t <cmd>  Prefer tldr page over man page

typeset -g CMAN_TLDR="${CMAN_TLDR:-ctldr}"

cman() {
  local prefer_tldr=0
  while (( $# )); do
    case "$1" in
      -t|--tldr) prefer_tldr=1 ;;
      -h|--help) sed -n '2,10p' "$0"; return 0 ;;
      *) break ;;
    esac
    shift
  done
  local cmd="$1"
  [[ -n "$cmd" ]] || { print "Usage: cman [-t] <command>"; return 2; }

  if (( prefer_tldr )) && (( $+commands[$CMAN_TLDR] )); then
    "$CMAN_TLDR" "$cmd" && return 0
  fi
  if man -w "$cmd" >/dev/null 2>&1; then
    man "$cmd"; return 0
  fi
  if (( $+commands[$CMAN_TLDR] )) && "$CMAN_TLDR" "$cmd" >/dev/null 2>&1; then
    "$CMAN_TLDR" "$cmd"; return 0
  fi
  local cmdpath="${commands[$cmd]:-}"
  if [[ -n "$cmdpath" && -x "$cmdpath" ]]; then
    local helpout
    helpout="$("$cmd" --help 2>&1 | head -60)"
    if [[ -n "$helpout" ]]; then
      print -P "%F{cyan}[$cmd --help]%f"
      print -r -- "$helpout"
      return 0
    fi
  fi
  print -P "%F{yellow}[cman]%f no docs found for '$cmd' (no man page, tldr, or --help)"
  return 1
}
