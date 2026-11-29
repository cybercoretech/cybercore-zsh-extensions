#!/usr/bin/env zsh
#
# zsh-tmp-watcher — find stale files in temp/cache/build dirs.
#
# Reports files older than N days with size totals. Read-only: it lists
# candidates for cleanup and can hand the list to zsh-safe-delete, but
# never deletes anything itself.
#
# Commands:
#   ctw                 Scan default dirs, age > 7 days
#   ctw -d N            Age threshold in days (default 7)
#   ctw -d DIR...       Scan specific directories instead
#   ctw -s              Summary only (totals, no file list)
#   ctw -o              Include other-users' files too (may need perms)
#
# Defaults scanned: /tmp, $XDG_CACHE_HOME or ~/.cache, ./target,
# ./node_modules/.cache, ./build, ./dist (only if they exist).

typeset -g CTW_DAYS="${CTW_DAYS:-7}"
typeset -g CTW_DIRS="${CTW_DIRS:-/tmp ${XDG_CACHE_HOME:-$HOME/.cache} ./target ./node_modules/.cache ./build ./dist}"

_ctw_size() {
  # Human-readable size of files listed on stdin.
  local total=0 f
  while IFS= read -r f; do
    [[ -f "$f" ]] && total=$(( total + $(stat -c%s -- "$f" 2>/dev/null || stat -f%z -- "$f" 2>/dev/null || echo 0) ))
  done
  _ctw_human "$total"
}

_ctw_human() {
  local b=$1
  if (( b >= 1073741824 )); then print -r -- "$(print -r -- "$b / 1073741824" | cut -d. -f1-2)G"
  elif (( b >= 1048576 )); then print -r -- "$(print -r -- "$b / 1048576" | cut -d. -f1-2)M"
  elif (( b >= 1024 )); then print -r -- "$(( b / 1024 ))K"
  else print -r -- "${b}B"; fi
}

ctw() {
  local days="$CTW_DAYS" summary=0 custom=()
  while (( $# )); do
    case "$1" in
      -d) shift; custom=( "$@" ); break ;;
      -s) summary=1 ;;
      -o) CTW_INCLUDE_OTHERS=1 ;;
      -h|--help) sed -n '2,20p' "$0"; return 0 ;;
      *) days="$1" ;;
    esac
    shift
  done

  local -a dirs
  if (( ${#custom} )); then
    dirs=( "${custom[@]}" )
  else
    dirs=( "${(@z)CTW_DIRS}" )
  fi

  local d total_files=0 grand=0
  for d in "${dirs[@]}"; do
    [[ -d "$d" ]] || continue
    # find with -mtime +N, prune nothing (dirs are the roots).
    local -a files
    files=( "${(@f)$(find "$d" -xdev -type f -mtime "+$days" 2>/dev/null | head -500)}" )
    (( ${#files} == 0 )) && continue
    local sz
    sz="$(_ctw_size <<< "${(F)files}")"
    # Sum via awk for accuracy.
    local bytes
    bytes="$(printf '%s\n' "${files[@]}" | xargs -r stat -c%s 2>/dev/null | awk '{s+=$1} END{print s+0}')"
    grand=$(( grand + bytes ))
    total_files=$(( total_files + ${#files} ))
    if (( summary )); then
      print -P "  %F{cyan}$d%f: ${#files} files, $(_ctw_human "$bytes")"
    else
      print -P "%F{cyan}== $d ==%f (${#files} files, $(_ctw_human "$bytes"))"
      print -r -- "${files[@]:0:20}" | sed 's/^/  /'
      (( ${#files} > 20 )) && print -P "  %F{yellow}... and $(( ${#files} - 20 )) more%f"
    fi
  done

  (( total_files )) && \
    print -P "%F{yellow}[ctw]%f $total_files stale file(s) older than ${days}d, $(_ctw_human "$grand") total" || \
    print -P "%F{green}[ctw]%f nothing older than ${days}d in scanned dirs."
  print -P "%F{cyan}hint:%f review with 'ctw -s', then delete via 'zsd rm <file>' for recoverability."
}
