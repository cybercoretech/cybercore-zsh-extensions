# zsh-edit-last

Edit your last command in `$EDITOR` and re-run it on save.

## Install
Copy `edit-last.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/edit-last.zsh"
```

## Usage

```zsh
cel            # edit last command; saving + closing re-runs it
cel -n         # edit without re-running (copies to clipboard-style reuse)
```

Uses `fc` to fetch history and `$EDITOR` (falls back to `vi`) for editing.

## Safety
The edited command is shown before execution. Use `cel -n` to edit without running.
