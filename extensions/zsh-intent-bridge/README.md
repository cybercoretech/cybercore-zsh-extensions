# zsh-intent-bridge

Maps a few plain-language filesystem requests to visible command proposals. This starter implementation uses local templates and never executes them.

## Install
Copy `intent-bridge.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/intent-bridge.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-intent-bridge)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cib` then belongs to the loader: `cze unload zsh-intent-bridge` removes it and `cze load zsh-intent-bridge` brings it back. Use one way or the other: if `intent-bridge.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Safety
This extension does not silently execute proposed commands or destructive recovery actions.
