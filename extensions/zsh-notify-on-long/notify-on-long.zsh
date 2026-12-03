#!/usr/bin/env zsh
#
# zsh-notify-on-long — notify when a foreground command runs long.
#
# preexec records the command + start time; precmd compares elapsed
# time. If a command exceeds CNL_SECS (default 10), you get a desktop
# notification (notify-send), an OSC 9 escape, or a terminal bell —
# whichever is available.
#
# Commands:
#   cnl status   Show threshold and notifier
#   cnl test     Simulate a long command notification
#
# Configuration:
#   CNL_SECS     Threshold in seconds (default: 10)
#   CNL_DISABLE  Set to 1 to disable without removing the file
#   CNL_METHOD   auto|notify-send|osc|bell (default: auto)

zmodload zsh/datetime  # EPOCHSECONDS
typeset -g CNL_SECS="${CNL_SECS:-10}"
typeset -g CNL_CMD="" CNL_START=0

_cnl_notify() {
  local msg="$1"
  local method="${CNL_METHOD:-auto}"
  if [[ "$method" == auto ]]; then
    (( $+commands[notify-send] )) && method=notify-send || \
    [[ -t 1 && -n "$ZSH_VERSION" ]] && method=osc || method=bell
  fi
  case "$method" in
    notify-send)
      notify-send -u normal "Long command finished" "$msg" 2>/dev/null || print -r -- "\a$msg" ;;
    osc)
      # OSC 9;4 desktop notification (supported by many terminals)
      print -rn -- "\e]9;4;${msg}\a" ;;
    *)
      print -rn -- "\a" ;;
  esac
  print -P "%F{yellow}[cnl]%f $msg"
}

_cnl_preexec() {
  CNL_CMD="$1"
  CNL_START=$EPOCHSECONDS
}

_cnl_precmd() {
  local rc=$?
  if (( CNL_START > 0 )); then
    local elapsed=$(( EPOCHSECONDS - CNL_START ))
    if (( elapsed >= CNL_SECS )); then
      _cnl_notify "'$CNL_CMD' took ${elapsed}s"
    fi
    CNL_START=0
  fi
  return $rc
}

cnl() {
  case "$1" in
    status)
      print -r -- "cnl: $([[ -n "${CNL_DISABLE:-}" ]] && print disabled || print enabled), threshold ${CNL_SECS}s, method ${CNL_METHOD:-auto}"
      ;;
    test)
      _cnl_notify "test notification — command took ${CNL_SECS}s"
      ;;
    *)
      print "Usage: cnl status | cnl test"
      return 2
      ;;
  esac
}

[[ -z "${CNL_DISABLE:-}" ]] && {
  autoload -Uz add-zsh-hook
  add-zsh-hook preexec _cnl_preexec
  add-zsh-hook precmd _cnl_precmd
}
