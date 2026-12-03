# zsh-man-pages

Man-page fallback chain: `man` → `tldr` → `--help` → `whatis`, under a `cman` command that never shadows real `man`.

## Install
Copy `man-pages.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/man-pages.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-man-pages)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cman` then belongs to the loader: `cze unload zsh-man-pages` removes it and `cze load zsh-man-pages` brings it back. Use one way or the other: if `man-pages.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
cman tar           # best available docs for tar
cman -t kubectl    # prefer tldr page
```

Tries `man -w` first, then `ctldr` (zsh-tldr), then `<cmd> --help`, then `whatis`.

## Configuration
- `CMAN_TLDR` — tldr command name (default `ctldr`)

## Safety
Read-only.
