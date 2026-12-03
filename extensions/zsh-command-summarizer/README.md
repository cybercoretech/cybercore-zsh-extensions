# zsh-command-summarizer

Turns a session's command history into a changelog-style markdown digest — command counts by verb, directories touched, exit-code failures, and notable commands. Paste-ready for commits, standups, or handoffs. Deterministic, no LLM.

## Install
Copy `command-summarizer.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/command-summarizer.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-command-summarizer)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`csum` then belongs to the loader: `cze unload zsh-command-summarizer` removes it and `cze load zsh-command-summarizer` brings it back. Use one way or the other: if `command-summarizer.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
csum              # summarize today's session
csum last 30      # summarize only the last 30 commands
csum show         # print the newest saved summary
csum list         # list saved summaries
```

When `zsh-command-auditor` is also installed, `csum` reads its daily log and gets real exit codes; otherwise it falls back to `fc -l` history (statuses shown as unknown). Common noise (`cd`, `ls`, `pwd`, the pack's own lookup commands) is filtered out.

## Configuration

- `CSUM_DIR` — output directory (default: `${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/command-summarizer`)

## Safety

Read-only over history/audit logs; writes only new `.md` files under `CSUM_DIR`.
