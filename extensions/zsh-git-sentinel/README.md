# zsh-git-sentinel

Read-only Git status assistant for working-tree changes, untracked files, branches, upstreams, and ahead/behind counts. It never mutates repository state.

## Install
Copy `git-sentinel.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/git-sentinel.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-git-sentinel)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`gits` and the precmd hook then belong to the loader: `cze unload zsh-git-sentinel` removes them and `cze load zsh-git-sentinel` brings them back. Use one way or the other: if `git-sentinel.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Safety
This extension does not silently execute proposed commands or destructive recovery actions.
