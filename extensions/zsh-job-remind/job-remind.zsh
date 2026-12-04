#!/usr/bin/env zsh
#
# zsh-job-remind — remind you about forgotten background jobs.
#
# A precmd hook checks for running background jobs (`jobs -r`). When
# the first one appears in a shell session, it prints a one-line
# reminder so you don't orphan dev servers/builds. Warns once per
# session, not on every prompt.
#
# Commands:
#   cjr status    Show whether background jobs are running
#   cjr list      Equivalent to `jobs`
#
# Configuration:
#   CJR_DISABLE   Set to 1 to disable without removing the file

_CJR_WARNED=0

_cjr_check() {
  (( _CJR_WARNED )) && return 0
  local -a running
  # $jobstates, not $(jobs -r): a subshell cannot see this shell's jobs.
  zmodload -F zsh/parameter p:jobstates 2>/dev/null
  running=( ${(M)jobstates:#running:*} )
  (( ${#running} )) || return 0
  _CJR_WARNED=1
  local n="${#running}"
  print -P "%F{yellow}[job-remind]%f $n background job(s) running — check 'jobs' before closing this shell."
}

cjr() {
  case "$1" in
    status)
      local -a running
      zmodload -F zsh/parameter p:jobstates 2>/dev/null
      running=( ${(M)jobstates:#running:*} )
      print -r -- "${#running} running job(s)."
      ;;
    list) jobs ;;
    *)
      print "Usage: cjr status | cjr list"
      return 2
      ;;
  esac
}

[[ -z "${CJR_DISABLE:-}" ]] && {
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _cjr_check
}
