# zsh-history-scrub

Find accidentally-pasted secrets in shell history and audit logs, then redact them.

## Install
Copy `history-scrub.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/history-scrub.zsh"
```

## Usage

```zsh
chs scan     # report suspicious lines (never prints the secret)
chs clean    # redact matches; backs up originals to .bak first
chs path     # show which files are scanned
```

Scans `$ZSH_HISTFILE`/`~/.zsh_history` and `zsh-command-auditor` session logs for API keys, tokens, private keys, JWTs, and `password=`/`token=` assignments.

## Safety
`chs scan` shows only line numbers and pattern classes — never the matched secret. `chs clean` always writes a `.bak` backup before rewriting.
