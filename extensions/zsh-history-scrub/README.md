# zsh-history-scrub

Find accidentally-pasted secrets in shell history and audit logs, then redact them.

## Install
Copy `history-scrub.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/history-scrub.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-history-scrub)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`chs` then belongs to the loader: `cze unload zsh-history-scrub` removes it and `cze load zsh-history-scrub` brings it back. Use one way or the other: if `history-scrub.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
chs scan     # report suspicious lines (never prints the secret)
chs clean    # redact matches; backs up originals to .bak first
chs path     # show which files are scanned
```

Scans `$ZSH_HISTFILE`/`~/.zsh_history` and `zsh-command-auditor` session logs for API keys, tokens, private keys, JWTs, and `password=`/`token=` assignments.

## Safety
`chs scan` shows only line numbers and pattern classes — never the matched secret. `chs clean` always writes a `.bak` backup before rewriting.
