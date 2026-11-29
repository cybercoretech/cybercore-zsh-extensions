#!/usr/bin/env zsh
#
# zsh-history-scrub — find accidentally-pasted secrets in shell history
# and audit logs, then optionally redact them.
#
# Scans ~/.zsh_history (and the command-auditor log if present) for
# patterns that look like tokens, keys, and passwords. `chs clean`
# rewrites history with matches replaced by [REDACTED] — it backs up
# the original first.
#
# Commands:
#   chs scan     Report matches (file:line:pattern-type, never the secret)
#   chs clean    Redact matches in history (backs up to .bak first)
#   chs path     Show which files are scanned
#
# NEVER prints the matched secret itself — only the line number and
# the pattern class that fired.

typeset -g CHS_HISTORY="${ZSH_HISTFILE:-$HOME/.zsh_history}"
typeset -g CHS_AUDIT="${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/command-auditor"

# Pattern classes: name|extended-regex
# Careful ordering: specific before generic.
_CHS_PATTERNS=(
  'openai-key|sk-[A-Za-z0-9_-]{20,}'
  'openrouter|sk-or-v1-[A-Za-z0-9]{20,}'
  'aws-key|AKIA[0-9A-Z]{16}'
  'github-token|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}'
  'slack-token|xox[baprs]-[A-Za-z0-9-]{10,}'
  'private-key|-----BEGIN [A-Z ]*PRIVATE KEY-----'
  'jwt|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'
  "password-assign|(password|passwd|pwd)=[^[:space:]\"']{6,}"
  "token-assign|(api[_-]?key|secret|token|bearer)[=:][^[:space:]\"']{8,}"
  'hex-secret|[0-9a-fA-F]{32,}'
)

_chs_files() {
  [[ -f "$CHS_HISTORY" ]] && print -r -- "$CHS_HISTORY"
  local f
  for f in "$CHS_AUDIT"/session-*.log(N); do print -r -- "$f"; done
}

_chs_grep_expr() {
  # Combine all patterns into one -E expression.
  local p e=""
  for p in "${_CHS_PATTERNS[@]}"; do
    e+="${e:+|}${p#*|}"
  done
  print -r -- "$e"
}

chs() {
  local action="${1:-scan}"
  local expr
  expr="$(_chs_grep_expr)"
  case "$action" in
    scan)
      local f hits=0
      for f in "$(_chs_files)"; do
        local n
        n="$(grep -cE -- "$expr" "$f" 2>/dev/null || echo 0)"
        (( n > 0 )) && { print -P "%F{yellow}!%f $f: $n suspicious line(s)"; (( hits += n )); }
      done
      (( hits )) && print -P "%F{yellow}[chs]%f $hits total — run 'chs clean' to redact (backs up first)." || \
        print -P "%F{green}[chs]%f no secrets found in scanned files."
      ;;
    clean)
      local f
      for f in "$(_chs_files)"; do
        if grep -qE -- "$expr" "$f" 2>/dev/null; then
          cp -p -- "$f" "$f.bak"
          # '#' delimiter: patterns contain '|' for alternation.
          sed -E -i.bak2 "s#($expr)#[REDACTED]#g" "$f" 2>/dev/null || \
            perl -i -pe "s#($expr)#[REDACTED]#g" "$f" 2>/dev/null
          rm -f "$f.bak2"
          print -P "%F{cyan}[chs]%f redacted $f (backup: $f.bak)"
        fi
      done
      ;;
    path)
      _chs_files
      ;;
    *)
      print "Usage: chs scan | clean | path"
      return 2
      ;;
  esac
}
