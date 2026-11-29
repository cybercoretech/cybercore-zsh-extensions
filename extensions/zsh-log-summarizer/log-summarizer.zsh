#!/usr/bin/env zsh
#
# zsh-log-summarizer — deduplicated error digest for log files.
#
# Extracts error-ish lines, collapses duplicates with counts, and shows
# first/last line numbers plus a small sample. Read-only.
#
# Commands:
#   cls <file> [pattern]   Summarize a log (default pattern: error|fail|warn|exception|panic|fatal)
#   cls -f <file>          Follow mode: re-summarize every 5s (Ctrl-C stops)
#   cls tail <file>        Just the last N error lines (default 20)

_cls_pattern='error|fail|warn|exception|panic|fatal|critical|traceback'

_cls_digest() {
  local f="$1" pat="${2:-$_cls_pattern}" n="${3:-15}"
  [[ -f "$f" ]] || { print -u2 "cls: no such file: $f"; return 1; }
  local total uniq
  total="$(grep -icE -- "$pat" "$f" 2>/dev/null || echo 0)"
  (( total == 0 )) && { print "No matches for /$pat/ in $f"; return 0; }
  uniq="$(grep -iE -- "$pat" "$f" | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9:.]+//; s/[0-9]+/N/g; s/0x[0-9a-f]+/HEX/g' | sort | uniq -c | sort -rn | wc -l)"
  print -P "%F{cyan}[cls]%f $f — $total matching lines, $uniq unique patterns"
  print ""
  grep -inE -- "$pat" "$f" | sed -E 's/^[0-9]+://' | \
    sed -E 's/[0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9:.]+ ?//; s/[0-9]+/N/g' | \
    sort | uniq -c | sort -rn | head -"$n" | \
    awk '{ $1=$1; print "  " $0 }'
}

cls() {
  case "${1:-}" in
    tail)
      local f="$2" n="${3:-20}"
      [[ -f "$f" ]] || { print -u2 "cls: no such file: $f"; return 1; }
      grep -inE -- "$_cls_pattern" "$f" | tail -"$n"
      ;;
    -f|follow)
      local f="$2"
      [[ -f "$f" ]] || { print -u2 "cls: no such file: $f"; return 1; }
      print -P "%F{cyan}[cls]%f following $f (Ctrl-C to stop)"
      while true; do _cls_digest "$f"; sleep 5; print -r -- "────"; done
      ;;
    ""|-h|--help)
      sed -n '9,12p' "$0"
      return 2
      ;;
    *)
      _cls_digest "$@"
      ;;
  esac
}
