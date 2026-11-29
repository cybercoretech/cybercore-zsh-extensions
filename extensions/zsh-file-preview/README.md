# zsh-file-preview

Fuzzy file picker with preview that opens the selection in your editor. Uses `fzf` with a live preview pane when available; falls back to zsh's built-in `select` menu otherwise.

## Install
Copy `file-preview.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/file-preview.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
zfp                  # pick any file under cwd (depth-limited)
zfp auth             # pre-filter with a query
zfp -d ~/projects    # pick under a different directory
zfp edit src/main.rs # open a file directly in $EDITOR
```

With `fzf`, the preview pane shows a text head or `(binary)` for non-text files. Without `fzf`, the first match's head is shown before the menu.

## Configuration

- `ZFP_EDITOR` — editor command (default: `$EDITOR`, then `vi`)
- `ZFP_MAXDEPTH` — max find depth (default: `6`)
- `ZFP_EXCLUDE` — space-separated directory names pruned from results (default: `.git node_modules target dist build .venv`)

## Safety

The picker is read-only; it only reads file heads for preview. Files open in your editor — nothing is executed or modified by the extension itself.
