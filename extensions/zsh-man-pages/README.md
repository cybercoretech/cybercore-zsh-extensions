# zsh-man-pages

Man-page fallback chain: `man` → `tldr` → `--help` → `whatis`, under a `cman` command that never shadows real `man`.

## Install
Copy `man-pages.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/man-pages.zsh"
```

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
