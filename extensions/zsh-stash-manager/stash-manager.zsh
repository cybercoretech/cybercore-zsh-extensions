#!/usr/bin/env zsh
#
# zsh-stash-manager — named git stashes.
#
# `git stash` has no names — this wraps stash push/pop with a
# `cstash:<name>` message convention so you can find and pop them later.
#
# Commands:
#   cstash save <name> [msg...]   Stash current changes under a name
#   cstash list                   List named stashes
#   cstash pop <name>             Pop the named stash
#   cstash show <name>            Show stash diff stat
#   cstash drop <name>            Drop the named stash (asks nothing — careful)
#
# Read/write via git stash only; no force flags used.

_cstash_find() {
  # Echo "stash@{n}" for a named stash, or nothing.
  git stash list --format='%gd %gs' | awk -v n="$1" '
    index($0, "cstash:" n ":") || index($0, "cstash:" n " ") { print $1; exit }
  '
}

cstash() {
  git rev-parse --show-toplevel >/dev/null 2>&1 || { print -u2 "cstash: not in a git repository."; return 1; }
  local action="${1:-list}"; shift || true
  case "$action" in
    save)
      local name="$1"; shift
      [[ "$name" =~ '^[A-Za-z0-9_.-]+$' ]] || { print "Usage: cstash save <name> [msg...]"; return 2; }
      local msg="cstash:$name"
      (( $# )) && msg+=" $(print -r -- "$*" | head -c 60)"
      local out
      out="$(git stash push -m "$msg" 2>&1)"
      if print -r -- "$out" | grep -q 'No local changes'; then
        print -u2 "cstash: nothing to stash."
        return 1
      fi
      print -r -- "$out"
      print -r -- "Stashed as '$name'."
      ;;
    list)
      git stash list --format='%gd  %gs' | grep 'cstash:' || print "No named stashes."
      ;;
    pop|apply|show|drop)
      local name="$1"
      [[ -n "$name" ]] || { print "Usage: cstash $action <name>"; return 2; }
      local ref
      ref="$(_cstash_find "$name")"
      [[ -n "$ref" ]] || { print -u2 "cstash: no stash named '$name'"; return 1; }
      case "$action" in
        pop) git stash pop "$ref" ;;
        apply) git stash apply "$ref" ;;
        show) git stash show --stat "$ref" ;;
        drop) git stash drop "$ref" ;;
      esac
      ;;
    *)
      print "Usage: cstash save <name> [msg] | list | pop|apply|show|drop <name>"
      return 2
      ;;
  esac
}
