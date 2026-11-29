#!/usr/bin/env zsh
#
# zsh-path-hygiene — audit PATH for problems and suggest a cleaned version.
#
# Checks: nonexistent dirs, duplicates, non-searchable dirs, relative
# entries, and PATH order issues (e.g. /usr/bin before ~/.local/bin
# shadowing). `cph fix` prints a cleaned PATH you can eval yourself —
# it never modifies your environment.
#
# Commands:
#   cph           Full PATH audit
#   cph fix       Print a cleaned PATH (deduped, existing dirs only)
#   cph which <cmd>  Show which PATH entry provides a command
#
# Also warns via precmd if $PWD has been deleted.

_cph_precmd() {
  [[ ! -d "$PWD" ]] && print -P "%F{red}[path-hygiene]%f cwd deleted: $PWD — cd elsewhere"
}

cph() {
  local action="${1:-audit}"
  case "$action" in
    fix)
      # Emit a cleaned PATH: absolute, existing, deduped, order preserved.
      local -a out seen e
      local -A seen
      for e in "${path[@]}"; do
        [[ "$e" == /* && -d "$e" && -z "${seen[$e]:-}" ]] || continue
        seen[$e]=1
        out+=("$e")
      done
      if (( ${#out} )); then
        print -r -- "export PATH='${(j.:.)out}'"
        print -P "%F{cyan}[cph]%f eval the line above to apply (not applied automatically)."
      else
        print -u2 "cph: cleaned PATH would be empty — refusing."
        return 1
      fi
      ;;
    which)
      local cmd="${2:-$1}"
      [[ -n "$cmd" ]] || { print "Usage: cph which <command>"; return 2; }
      local e
      for e in "${path[@]}"; do
        [[ -x "$e/$cmd" ]] && print -r -- "$e/$cmd"
      done
      ;;
    audit|"")
      local issues=0 i=0 e
      local -A seen
      print -P "%F{cyan}[cph]%f PATH audit (${#path} entries)"
      for e in "${path[@]}"; do
        (( ++i ))
        if [[ -n "${seen[$e]:-}" ]]; then
          print -P "%F{yellow}!%f dup #$i: $e"; (( issues++ ))
        else
          seen[$e]=1
        fi
        if [[ "$e" != /* ]]; then
          print -P "%F{yellow}!%f #$i relative: $e"; (( issues++ ))
        elif [[ ! -d "$e" ]]; then
          print -P "%F{yellow}!%f #$i missing: $e"; (( issues++ ))
        elif [[ ! -x "$e" ]]; then
          print -P "%F{yellow}!%f #$i not searchable: $e"; (( issues++ ))
        fi
      done
      # Shadow check: ~/.local/bin after system dirs is normal; flag only
      # user dirs placed BEFORE /usr/bin etc. that could shadow system tools.
      local -a sysdirs
      sysdirs=( /usr/bin /bin /usr/sbin /sbin /usr/local/bin )
      local first_sys=-1 s
      integer idx
      for (( idx=1; idx<=${#path}; idx++ )); do
        if [[ " ${(j: :)sysdirs} " == *" ${path[$idx]} "* ]]; then first_sys=$idx; break; fi
      done
      if (( first_sys > 1 )); then
        for (( idx=1; idx<first_sys; idx++ )); do
          [[ "${path[$idx]}" == /usr/* || "${path[$idx]}" == /bin/* || "${path[$idx]}" == /sbin/* ]] && continue
          if [[ -d "${path[$idx]}" ]]; then
            print -P "%F{cyan}i%f #$idx before system dirs: ${path[$idx]} (may shadow system tools)"
          fi
        done
      fi
      (( issues )) && print -P "%F{yellow}[cph] $issues issue(s). Try: cph fix%f" || print -P "%F{green}[cph] PATH looks clean.%f"
      ;;
    *)
      print "Usage: cph [audit] | cph fix | cph which <command>"
      return 2
      ;;
  esac
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _cph_precmd
