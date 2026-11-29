#!/usr/bin/env zsh
#
# zsh-time-trip — history search that shows WHEN commands ran.
#
# ctrip <pattern>  Fuzzy-ish substring search over history with
#                  timestamps (uses fc -li with extended history).
# ctrip -n N       Last N commands with timestamps.
# ctrip show <n>   Show timestamp of the nth-from-last command.
#
# Requires EXTENDED_HISTORY or INC_APPEND_HISTORY for timestamps;
# falls back to fc -l ordering without them.

ctrip() {
  case "${1:-}" in
    -n)
      local n="${2:-10}"
      fc -li -"$n" | sed 's/^ *//'
      ;;
    show)
      local n="${2:-1}"
      fc -li -"$(( n + 1 ))" | head -1 | sed 's/^ *//'
      ;;
    ""|-h|--help)
      sed -n '2,12p' "$0"
      ;;
    *)
      local pat="$1"
      fc -li 1 | grep -i -- "$pat" | tail -30
      ;;
  esac
}
