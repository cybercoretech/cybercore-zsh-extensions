# zsh-memory-lane

Searches local Zsh history, narrows recall by project path, and stores named text recipes. Recipe display never executes commands.

## Install
Copy `memory-lane.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/memory-lane.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-memory-lane)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cml` then belongs to the loader: `cze unload zsh-memory-lane` removes it and `cze load zsh-memory-lane` brings it back. Use one way or the other: if `memory-lane.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Safety
This extension does not silently execute proposed commands or destructive recovery actions.
