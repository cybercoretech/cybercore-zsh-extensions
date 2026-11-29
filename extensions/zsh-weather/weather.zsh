#!/usr/bin/env zsh
#
# zsh-weather — quick weather for a city via wttr.in (or a fallback).
#
# No API key needed for wttr.in. Falls back to a plain message if
# offline or curl missing. Read-only network call, GET only.
#
# Commands:
#   cwx                  Weather for auto-detected location
#   cwx <city>           Weather for a named city
#   cwx -f               Forecast format (3-day)

typeset -g CWX_FORMAT="${CWX_FORMAT:-0}"

cwx() {
  local forecast=0 city=""
  while (( $# )); do
    case "$1" in
      -f|--forecast) forecast=1 ;;
      -h|--help) sed -n '2,10p' "$0"; return 0 ;;
      *) city="$1" ;;
    esac
    shift
  done

  (( $+commands[curl] )) || { print -P "%F{yellow}[cwx]%f curl not found."; return 1; }

  local url="https://wttr.in/${city:+${(q)city}}?format=3&lang=en"
  (( forecast )) && url="https://wttr.in/${city:+${(q)city}}?format=v2"

  local out
  out="$(curl -fsS --max-time 10 "$url" 2>/dev/null)" || {
    print -P "%F{yellow}[cwx]%f could not reach wttr.in (offline?)."
    return 1
  }
  print -r -- "$out"
}
