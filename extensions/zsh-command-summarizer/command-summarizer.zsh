#!/usr/bin/env zsh
#
# zsh-command-summarizer — turn a session's command history into a
# changelog-style digest you can paste into commits, standups, or handoffs.
#
# Reads `fc -l` history (or the zsh-command-auditor log when present) and
# produces a deterministic markdown summary: command counts by verb,
# directories touched, and failed commands. No LLM, no execution.
#
# Commands:
#   csum              Generate a summary for the current session/day
#   csum last [n]     Summarize the last n history entries (default 50)
#   csum show [file]  Show a saved summary
#   csum list         List saved summaries
#
# Configuration:
#   CSUM_DIR   Output dir (default: ${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/command-summarizer)

typeset -g CSUM_DIR="${CSUM_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/command-summarizer}"
mkdir -p "$CSUM_DIR"

_csum_history() {
  # Echo "exit_status<TAB>command" lines. With $1 = N, only the last N
  # records are emitted. Prefers zsh-command-auditor's log (has exit
  # codes); falls back to fc -l (status unknown).
  local limit="${1:-all}"
  local audit="${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/command-auditor/session-$(date +%Y%m%d).log"
  if [[ -f "$audit" ]]; then
    awk '
      /^.* START / { cmd=$0; sub(/^.* command=/, "", cmd); pending=cmd; next }
      /^.* END / { rc=$0; sub(/^.* exit=/, "", rc); if (pending != "") { print rc "\t" pending; pending="" } }
    ' "$audit" | { if [[ "$limit" == all ]]; then cat; else tail -n "$limit"; fi }
  else
    if [[ "$limit" == all ]]; then
      fc -ln 1 2>/dev/null | awk '{ print "?\t" $0 }'
    else
      fc -ln -"$limit" 2>/dev/null | awk '{ print "?\t" $0 }'
    fi
  fi
}

_csum_is_noise() {
  # Skip commands that carry no signal for a changelog.
  case "$1" in
    ""|"cd "*|"ls"*|"pwd"|"clear"|"exit"|"cdj "*|"cml "*search*|"ccaudit "*|"gits"*|"csum "*|"cpe "*) return 0 ;;
    *) return 1 ;;
  esac
}

csum() {
  local action="${1:-gen}"; shift || true
  case "$action" in
    gen|last)
      local limit="all"
      [[ "$action" == last ]] && limit="${1:-50}"
      local -a records
      records=("${(@f)$(_csum_history "$limit")}")
      (( ${#records} )) || { print "No history found."; return 1; }

      local -A verbs dirs fails
      local total=0 rc cmd verb first
      local -a interesting
      for rec in "${records[@]}"; do
        rc="${rec%%$'\t'*}"
        cmd="${rec#*$'\t'}"
        _csum_is_noise "$cmd" && continue
        (( total++ ))
        local -a cwords
        cwords=( "${(@z)cmd}" )
        verb="${cwords[1]:-?}"
        verb="${verb:t}"; verb="${verb##*/}"
        (( ${+verbs[$verb]} )) && (( verbs[$verb]++ )) || verbs[$verb]=1
        # Track directories touched via cd/git -C patterns.
        if [[ "$cmd" == cd\ * ]]; then
          dirs["${cmd#cd }"]=$(( ${dirs["${cmd#cd }"]:-0} + 1 ))
        fi
        [[ "$rc" != "0" && "$rc" != "?" ]] && fails["$rc"]=$(( ${fails[$rc]:-0} + 1 ))
        interesting+=("$cmd")
      done

      local file="$CSUM_DIR/$(date +%Y%m%d-%H%M%S).md"
      {
        print -r -- "# Session summary — $(date '+%Y-%m-%d %H:%M')"
        print -r -- ""
        print -r -- "## Commands run: $total meaningful (of ${#records} total)"
        print -r -- ""
        if (( ${#verbs} )); then
          print -r -- "### By command"
          print -r -- '```'
          for v in "${(ok)verbs}"; do print -r -- "$(printf '%4d' "${verbs[$v]}")  $v"; done
          print -r -- '```'
          print -r -- ""
        fi
        if (( ${#dirs} )); then
          print -r -- "### Directories visited"
          print -r -- '```'
          for d in "${(ok)dirs}"; do print -r -- "$d"; done
          print -r -- '```'
          print -r -- ""
        fi
        if (( ${#fails} )); then
          print -r -- "### Exit codes seen"
          print -r -- '```'
          for f in "${(ok)fails}"; do print -r -- "exit $f: ${fails[$f]}x"; done
          print -r -- '```'
          print -r -- ""
        fi
        if (( ${#interesting} )); then
          print -r -- "### Notable commands"
          print -r -- '```'
          print -l "${(@)interesting[1,20]}"
          (( ${#interesting} > 20 )) && print -r -- "... and $(( ${#interesting} - 20 )) more"
          print -r -- '```'
        fi
      } > "$file"
      print -r -- "Summary written: $file"
      ;;
    show)
      local f="${1:-}"
      [[ -n "$f" ]] || f="$(ls -1t "$CSUM_DIR"/*.md(N) | head -1)"
      [[ -n "$f" && -f "$f" ]] && cat "$f" || { print "No summaries yet."; return 1; }
      ;;
    list)
      ls -1t "$CSUM_DIR"/*.md(N) 2>/dev/null || print "No summaries yet."
      ;;
    *)
      print "Usage: csum [gen] | csum show [file] | csum list"
      return 2
      ;;
  esac
}
