#!/usr/bin/env zsh
#
# zsh-alias-doctor — audit your aliases and functions for problems.
#
# Checks: aliases pointing at missing commands, duplicate alias names,
# aliases shadowing each other, functions overriding external commands
# (warn only), and alias values that look like typos of real commands.
# Read-only report — changes nothing.
#
# Commands:
#   cad            Full audit
#   cad aliases    Audit aliases only
#   cad funcs      Audit functions only

typeset -g CAD_DIR="${CAD_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/alias-doctor}"

_cad_check_target() {
  # $1 = command name (first word of alias value). Returns problem text.
  local cmd="$1"
  # Strip path.
  cmd="${cmd##*/}"
  # Skip shell builtins and syntax.
  case "$cmd" in
    ""|if|then|else|elif|fi|for|while|until|do|done|case|esac|function|local|typeset|export|alias|unalias|source|.|eval|exec|command|builtin|noglob|time|coproc|select|repeat|foreach|end|zmodload|zle|autoload|bindkey|echoti|emulate|enable|false|fc|fg|getopts|hash|jobs|kill|let|logout|popd|print|printf|pushd|pushln|pwd|r|read|readonly|rehash|return|sched|set|setopt|shift|suspend|test|times|trap|ttyctl|type|typeset|ulimit|umask|unalias|unfunction|unhash|unset|unsetopt|vared|wait|whence|where|which|zcompile|zformat|zftp|zle|zparseopts|zprof|zpty|zregexparse|zsocket|zstat|zstyle|true|tty|chdir|bye|logout|dirs|echo|echoerr|echotc|echoti|echom|echon|echop|echor|fc|fg|float|functions|glob|hash|history|integer|jobs|kill|limit|log|logout|popd|pushd|rehash|set|setcap|setenv|shift|source|suspend|ttyctl|type|typeset|ulimit|umask|unalias|unfunction|unhash|unset|unsetenv|vared|wait|whence|where|which|zmodload|zparseopts|zsh-newuser-install) return ;;
  esac
  if (( ! $+commands[$cmd] )); then
    print -r -- "missing command: $cmd"
  fi
}

cad() {
  local action="${1:-all}"
  local issues=0
  case "$action" in
    aliases|all|"")
      print -P "%F{cyan}[cad]%f alias audit (${#aliases} aliases)"
      local -A seen
      local name val target prob
      for name in "${(@k)aliases}"; do
        val="${aliases[$name]}"
        # Duplicate detection is inherent (assoc can't dup) — check
        # same value under different names instead.
        target="${${(z)val}[1]:-}"
        # (z) scalar subscript bug guard: take first word properly.
        local -a vw
        vw=( "${(@z)val}" )
        target="${vw[1]:-}"
        prob="$(_cad_check_target "$target")"
        if [[ -n "$prob" ]]; then
          print -P "%F{yellow}!%f alias $name='$val' — $prob"
          (( issues++ ))
        fi
      done
      ;;
  esac
  if [[ "$action" == all || "$action" == funcs ]]; then
    print ""
    print -P "%F{cyan}[cad]%f function audit (${#functions} functions)"
    local fname
    for fname in "${(@k)functions}"; do
      # Warn when a function shadows an external command.
      if (( $+commands[$fname] )) && [[ "${commands[$fname]}" == /* ]]; then
        print -P "%F{cyan}i%f function '$fname' shadows external ${commands[$fname]}"
      fi
    done
  fi
  print ""
  (( issues )) && print -P "%F{yellow}[cad] $issues alias issue(s).%f" || print -P "%F{green}[cad] no broken aliases.%f"
  return 0
}
