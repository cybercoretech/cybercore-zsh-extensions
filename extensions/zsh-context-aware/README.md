# zsh-context-aware

Detects local project manifests, Git context, virtual environments, container files, and installed developer tools.

## Install
Copy `context-aware.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/context-aware.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-context-aware)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cca` then belongs to the loader: `cze unload zsh-context-aware` removes it and `cze load zsh-context-aware` brings it back. Use one way or the other: if `context-aware.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Safety
This extension does not silently execute proposed commands or destructive recovery actions.
