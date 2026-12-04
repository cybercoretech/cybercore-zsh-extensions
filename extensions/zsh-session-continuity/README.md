# zsh-session-continuity

Stores project-scoped objectives, progress notes, decisions, and next steps in local Markdown handoff files.

## Install
Copy `session-continuity.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/session-continuity.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-session-continuity)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`csc` then belongs to the loader: `cze unload zsh-session-continuity` removes it and `cze load zsh-session-continuity` brings it back. Use one way or the other: if `session-continuity.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Safety
This extension does not silently execute proposed commands or destructive recovery actions.
