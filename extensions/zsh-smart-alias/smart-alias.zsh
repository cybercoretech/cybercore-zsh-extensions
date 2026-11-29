#!/usr/bin/env zsh
#
# zsh-smart-alias — find repeatedly-typed long commands in your history
# and suggest aliases for them. Suggestions only — nothing is installed
# or added to your config automatically.
#
# Commands:
#   cali suggest [min-count] [min-len]   Suggest aliases (defaults: 3 runs, 40 chars)
#   cali list                           Show current shell aliases
#   cali check <command>                Show how often an exact command ran
#
# Notes: reads `fc -l` history (current session + saved). Commands that
# already start with an existing alias name are skipped.

_cali_history() {
  fc -ln 1 2>/dev/null
}

_cali_is_aliasable() {
  # Skip commands that are already short, aliases, or interactive/editor.
  case "$1" in
    ""|"cd "*|"ls"|"ls "*|"pwd"|"clear"|"exit"|"history"|"fc "*|\
    vim*|nvim*|nano*|emacs*|ssh*|"su "*|"sudo "*|exit|logout|reset|cd) return 1 ;;
  esac
  # First word must be a real command, not a shell builtin loop keyword.
  local -a w0
  w0=( "${(@z)1}" )
  local w="${w0[1]:-}"
  [[ -n "$w" ]] || return 1
  return 0
}

cali() {
  local action="${1:-suggest}"; shift || true
  case "$action" in
    suggest)
      local min_count="${1:-3}" min_len="${2:-40}"
      [[ "$min_count" == <-> && "$min_len" == <-> ]] || { print "Usage: cali suggest [min-count] [min-len]"; return 2; }

      # Count occurrences of each full command line.
      local -A counts
      local line
      while IFS= read -r line; do
        _cali_is_aliasable "$line" || continue
        (( ${#line} < min_len )) && continue
        counts["$line"]=$(( ${counts["$line"]:-0} + 1 ))
      done < <(_cali_history)

      # Emit suggestions for commands meeting the threshold, count-desc.
      local -a lines
      for cmd in "${(@k)counts}"; do
        (( ${counts[$cmd]} >= min_count )) && lines+=("${counts[$cmd]}\t$cmd")
      done
      (( ${#lines} )) || { print "No repeated long commands found (tried ${min_count}x/${min_len} chars)."; return 0; }

      print -P "%F{cyan}[cali]%f suggested aliases (review before adding):"
      print ""
      local entry n cmd alias_name i=0 shown=0
      while IFS=$'\t' read -r n cmd; do
        (( ++i > 15 )) && { print "... and more"; break; }
        # Derive alias name from first two words.
        local -a w
        w=( "${(@z)cmd}" )
        alias_name="${w[1]:-cmd}"
        (( ${#w} > 1 )) && alias_name+="-${w[2]%%-*}"
        alias_name="${alias_name//[^a-zA-Z0-9_-]/}"
        alias_name="${alias_name:0:20}"
        [[ -z "$alias_name" ]] && alias_name="alias$i"
        # Skip if an alias/function with that name already exists.
        (( $+aliases[$alias_name] || $+functions[$alias_name] )) && continue
        (( ++shown ))
        print -r -- "alias $alias_name=${(q)cmd}   # ran ${n}x"
        print -r -- "#   $cmd"
      done < <(print -l "${lines[@]}" | sort -rn)
      (( shown == 0 )) && print "Candidates exist but all alias names collide — review manually."
      ;;
    list)
      alias 2>/dev/null | head -50
      ;;
    check)
      local target="$*"
      [[ -n "$target" ]] || { print "Usage: cali check <command>"; return 2; }
      local n
      n="$(_cali_history | grep -cxF -- "$target")"
      print -r -- "'$target' ran $n time(s) in available history."
      ;;
    *)
      print "Usage: cali suggest [min-count] [min-len] | list | check <command>"
      return 2
      ;;
  esac
}
