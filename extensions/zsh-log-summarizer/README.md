# zsh-log-summarizer

Tail a log file and get a deduplicated error digest: unique error lines, counts, and first/last timestamps.

## Install
Copy `log-summarizer.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/log-summarizer.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-log-summarizer)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cls` then belongs to the loader: `cze unload zsh-log-summarizer` removes it and `cze load zsh-log-summarizer` brings it back. Use one way or the other: if `log-summarizer.zsh` was already sourced directly, the loader refuses to load it and says why.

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
