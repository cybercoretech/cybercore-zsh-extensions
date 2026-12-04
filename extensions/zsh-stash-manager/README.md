# zsh-stash-manager

Named git stashes — `git stash` has no names; this adds them via stash message conventions.

## Install
Copy `stash-manager.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/stash-manager.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-stash-manager)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cstash` then belongs to the loader: `cze unload zsh-stash-manager` removes it and `cze load zsh-stash-manager` brings it back. Use one way or the other: if `stash-manager.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
cstash save wip-login       # stash with a name
cstash list                 # show named stashes
cstash pop wip-login        # pop by name
cstash apply wip-login      # apply without dropping
cstash drop wip-login       # drop by name
cstash show wip-login       # diff stat of a stash
```

Names map to `git stash` entries via message matching. Plain `git stash list` still works — named entries appear with their tag.

## Safety
Wraps `git stash` subcommands; no force operations.
