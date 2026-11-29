#!/usr/bin/env zsh
#
# zsh-safe-delete — trash-based rm/mv replacement with restore.
#
# Deleted files move to a timestamped trash dir under XDG_DATA_HOME.
# Nothing here auto-executes deletes; the user calls `zsd rm ...`.
#
# Commands:
#   zsd rm <path> [more paths...]   Move paths to trash
#   zsd mv <src> <dst>              Move src to dst via trash-safe path
#   zsd list                        List recent trashed items
#   zsd restore <n>                 Restore nth item from `zsd list`
#   zsd empty --confirm             Permanently empty trash (opt-in only)
#
# Configuration:
#   ZSD_TRASH_DIR   Trash location (default: ${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/safe-delete)
#   ZSD_KEEP        Items kept in trash listing history (default: 200)

typeset -g ZSD_TRASH_DIR="${ZSD_TRASH_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/safe-delete}"
typeset -g ZSD_LOG="$ZSD_TRASH_DIR/.trash-log"

typeset -g ZSD_CURRENT
_zsd_new_slot() {
  ZSD_CURRENT="$ZSD_TRASH_DIR/$(date +%Y%m%d-%H%M%S)-$$"
  mkdir -p "$ZSD_CURRENT"
}

_zsd_log() {
  print -r -- "$1" >> "$ZSD_LOG"
}

_zsd_move_to_trash() {
  local src="$1" base
  base="$(basename -- "$src")"
  # Avoid collisions inside the same trash slot.
  local dest="$ZSD_CURRENT/$base" i=1
  while [[ -e "$dest" ]]; do
    dest="$ZSD_CURRENT/${base}.$i"
    (( i++ ))
  done
  if mv -- "$src" "$dest" 2>/dev/null; then
    _zsd_log "$(date -Iseconds) TRASH $src -> $dest"
    print -r -- "Trashed: $src -> $dest"
    return 0
  fi
  print -u2 "zsd: failed to trash: $src"
  return 1
}

zsd() {
  local action="$1"; shift
  case "$action" in
    rm)
      (( $# )) || { print "Usage: zsd rm <path>..."; return 2; }
      _zsd_new_slot
      local rc=0 p
      for p in "$@"; do
        [[ -e "$p" || -L "$p" ]] || { print -u2 "zsd: no such file: $p"; rc=1; continue; }
        _zsd_move_to_trash "$p" || rc=1
      done
      return $rc
      ;;
    mv)
      (( $# == 2 )) || { print "Usage: zsd mv <src> <dst>"; return 2; }
      [[ -e "$1" ]] || { print -u2 "zsd: no such file: $1"; return 1; }
      # Reject overwriting an existing destination.
      [[ ! -e "$2" ]] || { print -u2 "zsd: destination exists: $2"; return 1; }
      _zsd_new_slot
      _zsd_move_to_trash "$1" || return 1
      if mv -- "$ZSD_CURRENT/$(basename -- "$1")" "$2" 2>/dev/null; then
        _zsd_log "$(date -Iseconds) MVIA $1 -> $2"
        print -r -- "Moved: $1 -> $2 (original recoverable in $ZSD_CURRENT)"
        return 0
      fi
      print -u2 "zsd: mv failed for $2; item remains in trash."
      return 1
      ;;
    list)
      # Show trashed items newest-first, numbered for restore.
      local n=0 slot f
      for slot in "${(@O)$(ls -1dt "$ZSD_TRASH_DIR"/*(N) 2>/dev/null)}"; do
        for f in "$slot"/*(N); do
          (( n++ ))
          print -r -- "$n) $f"
        done
      done
      (( n )) || print "Trash is empty."
      ;;
    restore)
      local idx="${1:-}"; [[ "$idx" == <-> ]] || { print "Usage: zsd restore <n>  (see zsd list)"; return 2; }
      local target
      target="$(zsd list | awk -v i="$idx" '{ n++; if (n == i) { sub(/^[0-9]+\) /, ""); print; exit } }')"
      [[ -n "$target" && -e "$target" ]] || { print -u2 "zsd: no such trash entry"; return 1; }
      local orig="$(basename -- "$target")"
      local dest="$PWD/$orig" i=1
      while [[ -e "$dest" ]]; do dest="$PWD/${orig}.$i"; (( i++ )); done
      mv -- "$target" "$dest" && { _zsd_log "$(date -Iseconds) RESTORE $target -> $dest"; print -r -- "Restored: $dest"; }
      ;;
    empty)
      [[ "$1" == "--confirm" ]] || { print "Refusing: run 'zsd empty --confirm' to permanently delete trash."; return 2; }
      rm -rf -- "$ZSD_TRASH_DIR"/*(N) 2>/dev/null
      mkdir -p "$ZSD_TRASH_DIR"
      print "Trash emptied."
      ;;
    *)
      print "Usage: zsd rm <path>... | mv <src> <dst> | list | restore <n> | empty --confirm"
      return 2
      ;;
  esac
}
