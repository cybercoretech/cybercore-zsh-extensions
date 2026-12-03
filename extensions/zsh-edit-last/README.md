# zsh-edit-last

Edit your last command in `$EDITOR` and re-run it on save.

## Install
Copy `edit-last.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/edit-last.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-edit-last)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cel` then belongs to the loader: `cze unload zsh-edit-last` removes it and `cze load zsh-edit-last` brings it back. Use one way or the other: if `edit-last.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
cel            # edit last command; saving + closing re-runs it
cel -n         # edit without re-running (copies to clipboard-style reuse)
```

Uses `fc` to fetch history and `$EDITOR` (falls back to `vi`) for editing.

## Safety
The edited command is shown before execution. Use `cel -n` to edit without running.
