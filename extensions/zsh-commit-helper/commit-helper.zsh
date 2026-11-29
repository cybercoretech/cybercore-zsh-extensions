#!/usr/bin/env zsh
#
# zsh-commit-helper — review staged changes and draft a conventional
# commit message. Heuristic, no LLM: classifies the diff into
# feat/fix/docs/chore/etc. and summarizes touched areas.
#
# Commands:
#   cch           Show staged summary + suggested commit message
#   cch files     Just list staged files
#   cch amend     Show message for the last commit's changes (HEAD)
#
# Read-only: never stages, commits, or amends anything.

_cch_type() {
  # Heuristic conventional-commit type from diff content + filenames.
  local files="$1" diff="$2" t
  if print -r -- "$diff" | grep -qiE '^[+-].*(test|spec|__tests__)'; then t=test
  elif print -r -- "$files" | grep -qiE '(test|spec|__tests__|\.github/workflows)'; then t=ci
  elif print -r -- "$files" | grep -qiE '\.(md|markdown|rst|txt|adoc)$|docs?/|README'; then t=docs
  elif print -r -- "$diff" | grep -qiE '^\+.*(fix|bug|patch|repair|correct)'; then t=fix
  elif print -r -- "$diff" | grep -qiE '^\+.*(feat|add|implement|support|introduce)'; then t=feat
  elif print -r -- "$files" | grep -qiE '(^|/)(deps?|package-lock|Cargo\.(toml|lock)|go\.(mod|sum)|pnpm-lock|yarn\.lock)'; then t=chore
  elif print -r -- "$files" | grep -qiE '\.github/|Dockerfile|docker-compose|\.ya?ml$'; then t=ci
  else t=chore
  fi
  print -r -- "$t"
}

_cch_scope() {
  # Suggest a scope from the most-touched top-level dir.
  local files="$1"
  print -r -- "$files" | awk -F/ 'NF>1{print $1}' | sort | uniq -c | sort -rn | head -1 | awk '{print $2}'
}

cch() {
  git rev-parse --show-toplevel >/dev/null 2>&1 || { print -u2 "cch: not in a git repository."; return 1; }
  local mode="${1:-staged}"
  local diff files stat
  case "$mode" in
    staged|"")
      files="$(git diff --cached --name-only)"
      diff="$(git diff --cached)"
      stat="$(git diff --cached --stat | tail -1)"
      ;;
    amend)
      files="$(git show --name-only --format= HEAD)"
      diff="$(git show HEAD)"
      stat="$(git show --stat HEAD | tail -1)"
      ;;
    files)
      git diff --cached --name-only
      return 0
      ;;
    *)
      print "Usage: cch [staged|amend|files]"
      return 2
      ;;
  esac
  [[ -n "$files" ]] || { print "Nothing staged (or empty commit)."; return 0; }

  local type scope
  type="$(_cch_type "$files" "$diff")"
  scope="$(_cch_scope "$files")"
  [[ -n "$scope" ]] && scope="($scope)" || scope=""

  # Summary line: type(scope): <area words from filenames>
  local areas
  areas="$(print -r -- "$files" | sed 's|.*/||; s|\.[^.]*$||' | sort -u | head -3 | tr '\n' ' ' | sed 's/ $//')"
  [[ -z "$areas" ]] && areas="updates"

  print -P "%F{cyan}[cch]%f staged: $stat"
  print ""
  print -r -- "Suggested message:"
  print -r -- ""
  print -r -- "  $type$scope: $areas"
  print -r -- ""
  print -r -- "Files:"
  print -r -- '```'
  print -r -- "$files" | head -20
  (( $(print -r -- "$files" | wc -l) > 20 )) && print -r -- "..."
  print -r -- '```'
  print ""
  print -P "%F{cyan}[cch]%f heuristic only — edit before committing."
}
