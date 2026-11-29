# zsh-doc-lookup

Find docs for a command: man page → whatis → tldr page → local README mentions.

## Install
Copy `doc-lookup.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/doc-lookup.zsh"
```

## Usage

```zsh
cdoc tar            # show best available docs
cdoc -l kubectl     # list sources without opening a pager
cdoc git rebase     # multi-word topic
```

Checks `man -w`, `whatis`, `ctldr` (if zsh-tldr is installed), then greps `*.md` files under cwd.

## Configuration
- `CDOC_TLDR` — tldr command name (default `ctldr`)

## Safety
Read-only.
