#!/usr/bin/env zsh
#
# zsh-release-checklist — pre-release gate report for the current repo.
#
# Read-only audit printed as a checklist: branch state, uncommitted work,
# unpushed commits, distance from base, and tag suggestions. Run it before
# tagging or opening a release PR. Nothing is committed, pushed, or tagged.
#
# Commands:
#   crc           Full checklist for HEAD
#   crc <ref>     Checklist as it would look AT <ref> (still read-only)

_crc_base() {
  local b
  b="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||')"
  [[ -n "$b" ]] && { print -r -- "$b"; return; }
  for b in main master develop; do
    git rev-parse --verify --quiet "origin/$b" >/dev/null && { print -r -- "origin/$b"; return; }
    git rev-parse --verify --quiet "$b" >/dev/null && { print -r -- "$b"; return; }
  done
  return 1
}

_crc_mark() {
  # $1 = PASS|WARN|FAIL $2 = label $3 = detail
  local -A color=( PASS $'%F{green}✔%f' WARN $'%F{yellow}!%f' FAIL $'%F{red}✘%f' )
  print -r -- "${color[$1]} $2${3:+ — $3}"
}

crc() {
  git rev-parse --show-toplevel >/dev/null 2>&1 || { print -u2 "crc: not in a git repository."; return 1; }
  local ref="${1:-HEAD}"
  git rev-parse --verify --quiet "$ref" >/dev/null || { print -u2 "crc: bad ref: $ref"; return 1; }

  local branch="$(git branch --show-current)"
  local base="$(_crc_base)"
  local fails=0 warns=0

  print -P "%F{cyan}[crc]%f release checklist — $(git rev-parse --short "$ref") on ${branch:-detached}"
  print ""

  # 1. Uncommitted changes (working tree vs ref)
  local dirty
  dirty="$(git status --porcelain 2>/dev/null | wc -l)"
  if (( dirty == 0 )); then
    _crc_mark PASS "Working tree clean"
  else
    _crc_mark WARN "Uncommitted changes" "$dirty file(s) — commit or stash before release"
    (( warns++ ))
  fi

  # 2. Unpushed commits vs upstream
  local upstream
  upstream="$(git rev-parse --abbrev-ref '@{upstream}' 2>/dev/null)"
  if [[ -n "$upstream" ]]; then
    local counts
    counts="$(git rev-list --left-right --count "HEAD...$upstream" 2>/dev/null)"
    local ahead="${counts%% *}" behind="${counts##* }"
    if (( ahead == 0 && behind == 0 )); then
      _crc_mark PASS "In sync with $upstream"
    elif (( behind > 0 )); then
      _crc_mark FAIL "Behind upstream" "$behind commit(s) behind $upstream — pull/rebase first"
      (( fails++ ))
    else
      _crc_mark WARN "Unpushed commits" "$ahead commit(s) ahead of $upstream"
      (( warns++ ))
    fi
  else
    _crc_mark WARN "No upstream" "branch '$branch' has no upstream — push with -u when ready"
    (( warns++ ))
  fi

  # 3. Distance from base branch
  if [[ -n "$base" && "$base" != "HEAD" ]]; then
    local nb
    nb="$(git rev-list --count "$base..$ref" 2>/dev/null)"
    if [[ -n "$nb" && "$nb" != "0" ]]; then
      _crc_mark PASS "Commits since $base" "$nb"
    else
      _crc_mark WARN "No commits vs $base" "nothing to release?"
      (( warns++ ))
    fi
  fi

  # 4. Merge conflicts preview (merge-tree dry run, git >= 2.38)
  if [[ -n "$base" ]] && git merge-tree --write-tree "$base" "$ref" >/dev/null 2>&1; then
    _crc_mark PASS "Clean merge preview vs $base"
  else
    _crc_mark WARN "Merge preview unavailable" "git too old or conflict — check manually"
    (( warns++ ))
  fi

  # 5. Tag suggestion
  local last_tag
  last_tag="$(git describe --tags --abbrev=0 2>/dev/null)"
  print -r -- ""
  if [[ -n "$last_tag" ]]; then
    print -P "%F{cyan}[crc]%f last tag: $last_tag — tag the next release per your versioning scheme"
  else
    print -P "%F{cyan}[crc]%f no tags yet — first release could be v0.1.0"
  fi

  print ""
  if (( fails )); then
    print -P "%F{red}[crc] $fails blocker(s), $warns warning(s) — do not release yet.%f"
    return 1
  elif (( warns )); then
    print -P "%F{yellow}[crc] 0 blockers, $warns warning(s) — review before releasing.%f"
    return 0
  else
    print -P "%F{green}[crc] all checks passed.%f"
    return 0
  fi
}
