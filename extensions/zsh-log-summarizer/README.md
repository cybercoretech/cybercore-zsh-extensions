# zsh-log-summarizer

Tail a log file and get a deduplicated error digest: unique error lines, counts, and first/last timestamps.

## Install
Copy `log-summarizer.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/log-summarizer.zsh"
```

## Usage

```zsh
cls app.log              # error digest of the whole file
cls -n 500 app.log       # last 500 lines only
cls -t app.log           # show timestamps range
cls --errors app.log     # grep-style raw error lines instead
```

Groups by normalized message (timestamps, PIDs, hex addresses stripped) so repeated stack traces collapse into counts.

## Safety
Read-only file access.
