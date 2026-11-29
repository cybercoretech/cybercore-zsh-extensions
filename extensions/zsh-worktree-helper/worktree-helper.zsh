#!/usr/bin/env zsh
#
# zsh-worktree-helper — safe git worktree management.
#
# Wraps `git worktree` with sensible defaults: worktrees live as siblings
# of the repo (<repo>-<name>), branches are created from a base ref, and
# removal goes through `git worktree remove` (which refuses dirty trees).
#
# Commands:
#   gwt list                  List worktrees
#   gwt new <name> [base]     Create worktree + branch (base default: HEAD)
#   gwt rm <name|path>        Remove a worktree (git refuses if dirty)
#   gwt prune                 Prune stale worktree metadata
#   gwt cd <name|path>        cd into a worktree by name
#
# Configuration:
#   GWT_ROOT   Where worktrees are created (default: sibling of repo root)

gwt() {
  git rev-parse --show-toplevel >/dev/null 2>&1 || { print -u2 "gwt: not in a git repository."; return 1; }
  local action="${1:-list}"; shift || true
  local root="$(git rev-parse --show-toplevel)"
  local groot="${GWT_ROOT:-${root:h}}"

  _gwt_resolve() {
    # Resolve a worktree name or path to its path.
    local q="$1"
    [[ "$q" == /* ]] && { [[ -d "$q" ]] && print -r -- "$q"; return; }
    local p
    p=$(git worktree list --porcelain | awk -v n="$q" '
      /^worktree / { w=$2 }
      /^branch / { b=$2; sub("refs/heads/","",b); if (b==n || w ~ ("/" n "$") || w ~ ("-" n "$") || w ~ ("/" n "/")) print w }
    ' | head -1)
    [[ -n "$p" ]] && print -r -- "$p"
  }

  case "$action" in
    list)
      git worktree list
      ;;
    new)
      local name="$1" base="${2:-HEAD}"
      [[ "$name" =~ '^[A-Za-z0-9][A-Za-z0-9._/-]*$' ]] || { print "Usage: gwt new <name> [base]  (name: letters, digits, . _ / -)"; return 2; }
      local repo wpath branch
      repo="$(basename -- "$root")"
      # Sanitize name for filesystem + branch.
      local safe="${name//\//-}"
      local branch="$safe"
      # git check-ref-format dislikes leading dots/dashes.
      [[ "$branch" == .* || "$branch" == -* ]] && branch="_$branch"
      wpath="$groot/$repo-$safe"
      [[ -e "$wpath" ]] && { print -u2 "gwt: path exists: $wpath"; return 1; }
      git rev-parse --verify --quiet "$base" >/dev/null || { print -u2 "gwt: bad base ref: $base"; return 1; }
      if git show-ref --verify --quiet "refs/heads/$branch"; then
        git worktree add "$wpath" "$branch" || return 1
      else
        git worktree add "$wpath" -b "$branch" "$base" || return 1
      fi && print -r -- "Worktree ready: $wpath (branch: $branch)"
      ;;
    rm)
      local p="$(_gwt_resolve "${1:?Usage: gwt rm <name|path>}")"
      [[ -n "$p" ]] || { print -u2 "gwt: worktree not found: $1"; return 1; }
      git worktree remove "$p" && print -r -- "Removed: $p"
      ;;
    prune)
      git worktree prune -v
      ;;
    cd)
      local p="$(_gwt_resolve "${1:?Usage: gwt cd <name|path>}")"
      [[ -n "$p" && -d "$p" ]] || { print -u2 "gwt: worktree not found: $1"; return 1; }
      cd -- "$p" && print -P "%F{cyan}[gwt]%f $PWD"
      ;;
    *)
      print "Usage: gwt list | new <name> [base] | rm <name|path> | prune | cd <name|path>"
      return 2
      ;;
  esac
}
