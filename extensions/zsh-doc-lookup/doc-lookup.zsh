#!/usr/bin/env zsh
#
# zsh-doc-lookup — find docs for a command: man page, whatis entry,
# tldr page (ctldr), or mentions in local README/docs.
#
# Commands:
#   cdoc <term>     Lookup docs for a command/topic
#   cdoc -l <term>  Same, but list-only (no pager)

typeset -g CDOC_TLDR="${CDOC_TLDR:-ctldr}"

cdoc() {
  local listonly=0 term="$1"
  [[ "$1" == "-l" ]] && { listonly=1; term="$2"; }
  [[ -n "$term" ]] || { print "Usage: cdoc [-l] <command-or-topic>"; return 2; }

  local found=0
  # 1. man page?
  if man -w "$term" >/dev/null 2>&1; then
    print -P "%F{green}man%f: $term"
    (( found++ ))
    (( listonly )) || { man "$term"; return 0; }
  fi
  # 2. whatis?
  local w
  w="$(whatis "$term" 2>/dev/null | head -1)"
  if [[ -n "$w" ]]; then
    print -P "%F{green}whatis%f: $w"
    (( found++ ))
  fi
  # 3. tldr page (if ctldr installed)?
  if (( $+commands[$CDOC_TLDR] )); then
    if "$CDOC_TLDR" "$term" >/dev/null 2>&1; then
      print -P "%F{green}tldr%f: $term"
      (( found++ ))
      (( listonly )) || { "$CDOC_TLDR" "$term"; return 0; }
    fi
  fi
  # 4. Local docs mentions.
  local hits
  hits="$(grep -rli --include='*.md' -- "$term" . 2>/dev/null | head -5)"
  if [[ -n "$hits" ]]; then
    print -P "%F{green}local docs%f:"
    print -r -- "$hits" | sed 's/^/  /'
    (( found++ ))
  fi
  (( found )) || { print -P "%F{yellow}[cdoc]%f nothing found for '$term'"; return 1; }
}
