#!/usr/bin/env zsh
#
# zsh-confirm-danger — hard interactive gate for dangerous command
# patterns. Stronger than zsh-workflow-guardian's warning: these block
# until you explicitly confirm.
#
# An accept-line widget checks the line when you press Enter, before it
# runs (a preexec hook cannot stop a command). On a match:
#   - prints what matched and why
#   - asks "Run anyway? [y/N]"
#   - 'n' keeps the line in the editor without running it, 'y' runs it
#
# Configuration (env vars, set before sourcing):
#   CCD_DISABLE=1        Disable the gate entirely
#   CCD_PATTERNS_FILE    Extra patterns file: one regex per line,
#                        '#' comments, '!' prefix = allow (override)
#   CCD_MODE=block|warn  'block' asks interactively; 'warn' only prints
#
# Built-in patterns are deliberately conservative — things that can
# destroy data or the machine, not things that are merely scary.

_ccd_disabled() { [[ -n "${CCD_DISABLE:-}" ]]; }

# Returns 0 if command should trigger the gate.
_ccd_match() {
  local cmd="$1"
  # Already-safe wrappers and read-only inspection never trigger.
  case "$cmd" in
    *"zsd "*|*"zfp "*|*"cdj "*|*"cpp "*|"git status"*|"git diff"*|"git log"*|"ls "*|"cat "*) return 1 ;;
  esac
  # Pattern list: description|ERE-regex
  local -a pats=(
    'recursive force delete|rm[[:space:]]+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r|--recursive)[[:space:]]'
    'delete root/home|rm[[:space:]].*(-[a-zA-Z]*r[a-zA-Z]*|--recursive)[[:space:]]+(/|~|\$HOME|\$\{HOME\})[[:space:]/]*([[:space:]]|$)'
    'dd raw device|dd[[:space:]].*(of=/dev/|if=/dev/)'
    'mkfs/format|mkfs|fdisk[[:space:]]|parted[[:space:]]|wipefs|shred[[:space:]]'
    'git destructive|git[[:space:]]+(reset[[:space:]]+--hard|clean[[:space:]]+-[a-zA-Z]*f|push[[:space:]]+.*--force|checkout[[:space:]]+\.|restore[[:space:]]+\.)'
    'history erase|history[[:space:]]+-c|fc[[:space:]]+-P'
    'chmod recursive 777|chmod[[:space:]]+(-R[[:space:]]+)?777'
    'fork bomb-ish|:\(\)\{[[:space:]]*:\|[[:space:]]*&[[:space:]]*\}[[:space:]]*;:'
    'shutdown/reboot|shutdown|reboot|poweroff|halt|init[[:space:]]+[06]|systemctl[[:space:]]+(poweroff|reboot|halt)'
    'disk fill|dd[[:space:]].*of=/dev/zero|yes[[:space:]]|cat[[:space:]]+/dev/urandom'
    'kill all|kill(all|-9[[:space:]]+-1|--all)'
    'iptable flush|iptables[[:space:]]+-F|nft[[:space:]]+flush'
    'userdel/groupdel|userdel[[:space:]]|groupdel[[:space:]]|deluser[[:space:]]'
  )
  local p desc re
  for p in "${pats[@]}"; do
    desc="${p%%|*}"
    re="${p#*|}"
    if [[ "$cmd" =~ "$re" ]]; then
      CCD_MATCH_DESC="$desc"
      return 0
    fi
  done
  # Extra user patterns file.
  local pf="${CCD_PATTERNS_FILE:-${XDG_CONFIG_HOME:-$HOME/.config}/cybercore/confirm-danger.patterns}"
  if [[ -f "$pf" ]]; then
    while IFS= read -r line; do
      [[ -z "$line" || "$line" == \#* ]] && continue
      if [[ "$line" == '!'* ]]; then
        local allow_re="${line#!}"
        [[ "$cmd" =~ "$allow_re" ]] && return 1
      elif [[ "$cmd" =~ "$line" ]]; then
        CCD_MATCH_DESC="custom pattern: $line"
        return 0
      fi
    done < "$pf"
  fi
  return 1
}

_ccd_hook() {
  _ccd_disabled && return 0
  local cmd="$1"
  # Don't recurse on our own prompts or editors.
  case "$cmd" in
    *ccd*|*vared*|*nano*|*vim*|*emacs*) return 0 ;;
  esac
  # An unset EDITOR would make the pattern ** and skip every command.
  [[ -n "${EDITOR:-}" && "$cmd" == *"$EDITOR"* ]] && return 0
  _ccd_match "$cmd" || return 0
  if [[ "${CCD_MODE:-block}" == "warn" ]]; then
    # In the line editor, start below the command line.
    [[ -n "${WIDGET:-}" ]] && print ""
    print -P "%F{red}[ccd]%f WARNING: '$cmd' matches dangerous pattern: ${CCD_MATCH_DESC}"
    return 0
  fi
  print ""
  print -P "%F{red}⚠ ccd:%f command matches a dangerous pattern."
  print -P "  %F{yellow}pattern:%f ${CCD_MATCH_DESC}"
  print -P "  %F{yellow}command:%f ${cmd[1,200]}"
  print -n "Run anyway? [y/N] "
  local reply
  if [[ -n "${WIDGET:-}" ]]; then
    # Inside the line editor: one key, no Enter needed.
    read -q reply
    print ""
  else
    read -r reply
  fi
  case "$reply" in
    y|Y|yes) return 0 ;;
    *)
      print -P "%F{cyan}[ccd]%f aborted."
      return 1
      ;;
  esac
}

# Enter: check the line, then pass it on to the accept-line this one
# wraps. Under the CyberCore loader that is CZE_PREVIOUS_WIDGET.
_ccd_accept_line() {
  if [[ -n "$BUFFER" ]] && ! _ccd_disabled; then
    local CCD_MATCH_DESC="" rc=0
    # Ask before `zle -I`: it puts the terminal back in line mode, and
    # read -q would then wait for Enter.
    _ccd_hook "$BUFFER" || rc=1
    # Something was printed: have zle redraw the prompt below it.
    [[ -n "$CCD_MATCH_DESC" ]] && zle -I
    # Aborted: keep the line in the editor, do not run it.
    (( rc == 0 )) || return 0
  fi
  zle "${CZE_PREVIOUS_WIDGET:-${_CCD_NEXT_WIDGET:-.accept-line}}" -- "$@"
}

_ccd_install_widget() {
  zmodload zsh/zle 2>/dev/null || return 0
  [[ "${widgets[accept-line]-}" == "user:_ccd_accept_line" ]] && return 0
  _CCD_NEXT_WIDGET=.accept-line
  if [[ "${widgets[accept-line]-}" == user:* ]]; then
    zle -A accept-line _ccd_orig_accept_line
    _CCD_NEXT_WIDGET=_ccd_orig_accept_line
  fi
  zle -N accept-line _ccd_accept_line
}

_ccd_uninstall_widget() {
  zmodload zsh/zle 2>/dev/null || return 0
  if [[ "${widgets[accept-line]-}" == "user:_ccd_accept_line" ]]; then
    if (( ${+widgets[_ccd_orig_accept_line]} )); then
      zle -A _ccd_orig_accept_line accept-line
      zle -D _ccd_orig_accept_line
    else
      zle -A .accept-line accept-line
    fi
  fi
  unset _CCD_NEXT_WIDGET
}

if [[ -z "${CCD_DISABLE:-}" ]]; then
  _ccd_install_widget
fi
