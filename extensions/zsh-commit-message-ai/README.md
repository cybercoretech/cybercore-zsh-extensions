# zsh-commit-message-ai

Generate a commit message from your staged diff — via an LLM if `OPENAI_API_KEY`/`OPENROUTER_API_KEY` is set, or a heuristic fallback otherwise.

## Install
Copy `commit-message-ai.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/commit-message-ai.zsh"
```

## Usage

```zsh
ccmsg                  # AI message for staged diff (needs API key)
ccmsg --heuristic      # heuristic message, no network
ccmsg --model gpt-4o-mini
```

## Configuration
- `CCMSG_API_BASE` — default `https://api.openai.com/v1`
- `CCMSG_MODEL` — default `gpt-4o-mini`
- API key read from `OPENAI_API_KEY` or `OPENROUTER_API_KEY` (with `OPENROUTER_API_BASE` override)

The staged diff is truncated to 12KB before sending. Requires `curl` + `jq` for the AI path.

## Safety
Read-only on the repo; sends diff content to the configured API endpoint only when you run `ccmsg`.
