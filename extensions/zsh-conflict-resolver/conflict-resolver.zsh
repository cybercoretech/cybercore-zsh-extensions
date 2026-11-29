#!/usr/bin/env zsh
#
# zsh-conflict-resolver — walkthrough for merge/rebase conflicts.
#
# Lists files containing conflict markers, shows each conflict hunk
# with context, and suggests next steps. Read-only — it never edits
# files or runs `git checkout --theirs` etc.
#
# Commands:
#   ccr              List conflicted files (unmerged index entries)
#   ccr scan         Repo-wide scan for leftover <<<<<<< markers
#   ccr <file>       Show conflict hunks in a file
#   ccr status       git status short view during conflict

_ccr_files() {
  # Unmerged paths from the index, plus working-tree marker scan fallback.
  git diff --name-only --diff-filter=U 2>/dev/null
}

_ccr_markers() {
  # Files under cwd containing conflict markers (tracked files only).
  git grep -l -E '^(<{7}|={7}|>{7})' -- . 2>/dev/null
}

_ccr_show() {
  local f="$1"
  [[ -f "$f" ]] || { print -u2 "ccr: no such file: $f"; return 1; }
  # Print hunks with a little context, numbered.
  awk '
    /^<<<<<<</ { n++; print ""; print "── Conflict " n " ──" }
    { print }
    /^>>>>>>>/ { print "" }
  ' -- "$f" | head -120
}

ccr() {
  git rev-parse --show-toplevel >/dev/null 2>&1 || { print -u2 "ccr: not in a git repository."; return 1; }
  local action="${1:-list}"
  case "$action" in
    list|"")
      local -a files
      files=( "${(@f)$(_ccr_files)}" )
      if (( ${#files} )); then
        print -P "%F{yellow}[ccr]%f unmerged files (${#files}):"
        print -l "${files[@]}"
        print ""
        print "For each file: ccr <file> to view conflicts, edit, then:"
        print "  git add <file>   # after resolving all hunks"
      else
        print -P "%F{green}[ccr]%f no unmerged index entries."
      fi
      ;;
    scan)
      local -a files
      files=( "${(@f)$(_ccr_markers)}" )
      (( ${#files} )) && { print -P "%F{yellow}[ccr]%f marker files:"; print -l "${files[@]}" } || print -P "%F{green}[ccr]%f no conflict markers found."
      ;;
    status)
      git status --short --branch
      ;;
    *)
      # Treat as filename.
      _ccr_show "$action"
      ;;
  esac
}
