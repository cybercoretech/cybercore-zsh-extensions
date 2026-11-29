#!/usr/bin/env zsh
#
# zsh-commit-message-ai — AI-drafted commit message from the staged diff,
# with a heuristic fallback when no LLM endpoint is configured.
#
# Uses an OpenAI-compatible chat endpoint. Configuration:
#   CCMSG_API_KEY    API key (required for AI path)
#   CCMSG_BASE_URL   Base URL (default: https://api.openai.com/v1)
#   CCMSG_MODEL      Model (default: gpt-4o-mini)
#
# Commands:
#   ccmsg            Draft a commit message for staged changes
#   ccmsg --heuristic   Force the built-in heuristic (same as zsh-commit-helper)
#
# The diff is truncated to ~12k chars before sending. Never commits —
# prints the suggestion for you to review and use.

_ccmsg_heuristic() {
  # Lightweight fallback: reuse filename/type heuristics.
  local files
  files="$(git diff --cached --name-only 2>/dev/null)"
  [[ -n "$files" ]] || { print -u2 "ccmsg: nothing staged."; return 1; }
  local t=chore
  print -r -- "$files" | grep -qiE 'test|spec' && t=test
  print -r -- "$files" | grep -qiE '\.md$|docs?/' && t=docs
  print -r -- "$files" | grep -qiE 'package-lock|Cargo.lock|pnpm-lock' && t=chore
  local scope
  scope="$(print -r -- "$files" | awk -F/ 'NF>1{print $1}' | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')"
  local areas
  areas="$(print -r -- "$files" | sed 's|.*/||; s|\.[^.]*$||' | sort -u | head -3 | tr '\n' ' ' | sed 's/ $//')"
  print -r -- "$t${scope:+($scope)}: ${areas:-updates}"
  print -P "%F{yellow}[ccmsg]%f heuristic fallback (set CCMSG_API_KEY for AI drafts)"
}

ccmsg() {
  git rev-parse --show-toplevel >/dev/null 2>&1 || { print -u2 "ccmsg: not in a git repository."; return 1; }
  [[ "$1" == "--heuristic" || -z "${CCMSG_API_KEY:-}" || -z "${CCMSG_API_KEY:-${OPENAI_API_KEY:-}}" ]] && { _ccmsg_heuristic; return; }

  local key="${CCMSG_API_KEY:-$OPENAI_API_KEY}"
  local base="${CCMSG_BASE_URL:-https://api.openai.com/v1}"
  local model="${CCMSG_MODEL:-gpt-4o-mini}"
  local diff
  diff="$(git diff --cached | head -c 12000)"
  [[ -n "$diff" ]] || { print -u2 "ccmsg: empty staged diff."; return 1; }

  # Build the request body with jq so diff quotes/newlines stay valid JSON.
  if (( $+commands[jq] )); then
    local payload
    payload="$(jq -n --arg m "$model" --arg d "$diff" \
      '{model:$m, temperature:0.3, messages:[
        {role:"system", content:"You write conventional commit messages. Output ONLY the commit message: a subject line under 72 chars, optionally a blank line and 1-3 bullet body lines. No explanations."},
        {role:"user", content:("Write a commit message for this diff:\n\n" + $d)}]}')"
  else
    print -u2 "ccmsg: jq required for the AI path (or use --heuristic)"
    return 1
  fi

  local resp
  resp="$(print -r -- "$payload" | curl -fsS --max-time 30 \
    -H "Authorization: Bearer $key" -H 'Content-Type: application/json' \
    -d @- "$base/chat/completions" 2>/dev/null)"
  [[ -n "$resp" ]] || { print -u2 "ccmsg: API request failed — try --heuristic"; return 1; }

  local msg
  msg="$(print -r -- "$resp" | jq -r '.choices[0].message.content // empty' 2>/dev/null)"
  [[ -n "$msg" ]] || msg="$(print -r -- "$resp" | sed -n 's/.*"content":"\([^"]*\)".*/\1/p' | head -1)"
  [[ -n "$msg" ]] || { print -u2 "ccmsg: could not parse response."; return 1; }
  print -r -- "$msg"
  print ""
  print -P "%F{cyan}[ccmsg]%f review before committing."
}
