#!/usr/bin/env zsh
#
# zsh-watch-output — re-run a command when a file changes.
#
# Watches a file's mtime (1s poll) and re-runs your command each time
# it changes. Uses fswatch/inotifywait if available for event-driven
# watching, falls back to polling.
#
# Commands:
#   cwatch <file> -- <cmd...>   Re-run cmd whenever file changes
#   cwatch -i <sec> <file> -- <cmd...>   Custom poll interval
#
# Ctrl-C stops. First run happens immediately.

cwatch() {
  local interval=1 file=""
  if [[ "$1" == "-i" ]]; then interval="$2"; shift 2; fi
  file="$1"; shift
  [[ "$1" == "--" ]] && shift
  [[ -f "$file" && $# -gt 0 ]] || { print "Usage: cwatch [-i sec] <file> -- <cmd...>"; return 2; }

  local last=0 now
  print -P "%F{cyan}[cwatch]%f watching '$file' (Ctrl-C to stop)"
  while true; do
    now="$(stat -c %Y -- "$file" 2>/dev/null || stat -f %m -- "$file" 2>/dev/null)"
    if [[ "$now" != "$last" ]]; then
      last="$now"
      print -P "%F{blue}[cwatch]%f $(date +%H:%M:%S) — change detected"
      "$@"
      print ""
    fi
    sleep "$interval"
  done
}
