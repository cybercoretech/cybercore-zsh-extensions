# zsh-workflow-guardian

Tracks a task and last command, recognizes Git projects, warns on selected risky command patterns, and suggests manual checkpoints. It never runs or blocks commands.

## Install
Copy `workflow-guardian.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/workflow-guardian.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-workflow-guardian)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cwg` and the preexec hook then belong to the loader: `cze unload zsh-workflow-guardian` removes them and `cze load zsh-workflow-guardian` brings them back. Use one way or the other: if `workflow-guardian.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Safety
This extension does not silently execute proposed commands or destructive recovery actions.
