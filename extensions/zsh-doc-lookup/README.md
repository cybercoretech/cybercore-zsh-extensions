# zsh-doc-lookup

Find docs for a command: man page → whatis → tldr page → local README mentions.

## Install
Copy `doc-lookup.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/doc-lookup.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-doc-lookup)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cdoc` then belongs to the loader: `cze unload zsh-doc-lookup` removes it and `cze load zsh-doc-lookup` brings it back. Use one way or the other: if `doc-lookup.zsh` was already sourced directly, the loader refuses to load it and says why.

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
