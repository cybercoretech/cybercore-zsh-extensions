#!/usr/bin/env zsh
#
# zsh-pr-helper — draft a pull request title and body from the current
# branch's diff. Read-only: prints markdown to stdout for you to paste.
# Never calls `gh pr create` or pushes anything.
#
# Commands:
#   cpr [base]     Draft PR summary vs base (default: origin/HEAD or main)
#   cpr commits    List commits that would be in the PR
#
# Configuration:
#   CPR_BASE   Default base ref (default: auto-detect)

_cpr_require_git() {
  git rev-parse --show-toplevel >/dev/null 2>&1 || { print -u2 "cpr: not in a git repository."; return 1; }
}

_cpr_base() {
  if [[ -n "$1" ]]; then print -r -- "$1"; return; fi
  # Prefer the remote default branch, then common locals.
  local b
  b="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||')"
  [[ -n "$b" ]] && { print -r -- "$b"; return; }
  for b in main master develop; do
    git rev-parse --verify --quiet "$b" >/dev/null && { print -r -- "$b"; return; }
    git rev-parse --verify --quiet "origin/$b" >/dev/null && { print -r -- "origin/$b"; return; }
  done
  print -u2 "cpr: cannot determine base; pass one explicitly: cpr <base>"
  return 1
}

cpr() {
  _cpr_require_git || return 1
  case "$1" in
    commits)
      local base="$(_cpr_base "${2:-}")" || return 1
      git log --oneline "$base..HEAD" 2>/dev/null || { print -u2 "cpr: no commits vs $base (or bad ref)"; return 1; }
      ;;
    *)
      local basearg="${1:-}"
      [[ "$basearg" == draft ]] && basearg=""
      local base="$(_cpr_base "$basearg")" || return 1
      local branch
      branch="$(git branch --show-current)"
      [[ -n "$branch" ]] || { print -u2 "cpr: detached HEAD — check out a branch first."; return 1; }

      local -a files
      files=( "${(@f)$(git diff --name-only "$base...HEAD" 2>/dev/null)}" )
      (( ${#files} )) || { print -u2 "cpr: no diff vs $base"; return 1; }

      local -a commits
      commits=( "${(@f)$(git log --format='%s' "$base..HEAD" 2>/dev/null)}" )
      local stat
      stat="$(git diff --stat "$base...HEAD" 2>/dev/null | tail -1)"

      print -r -- "## Title"
      # Suggest title from most recent conventional-commit-style subject.
      local title="${commits[1]:-changes}"
      title="${title[1]:u}${title[2,-1]}"
      print -r -- "$title"
      print ""
      print -r -- "## Summary"
      print -r -- "$(git log --format='- %s' "$base..HEAD" 2>/dev/null | head -10)"
      print ""
      print -r -- "## Changes"
      print -r -- '```'
      print -r -- "$stat"
      print -r -- '```'
      print -r -- "Files touched: ${#files}"
      print -r -- '```'
      print -l "${files[@]:0:20}"
      (( ${#files} > 20 )) && print -r -- "... and $(( ${#files} - 20 )) more"
      print -r -- '```'
      print ""
      print -P "%F{cyan}[cpr]%f Review, edit, and paste into your forge. Nothing was pushed or created."
      ;;
    *)
      print "Usage: cpr [base] | cpr commits [base]"
      return 2
      ;;
  esac
}
