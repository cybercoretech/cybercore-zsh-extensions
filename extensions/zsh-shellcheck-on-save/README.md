# zsh-shellcheck-on-save

Run `shellcheck` on shell files after you write to them from the command line — reports only, never modifies.

## Install
Copy `shellcheck-on-save.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/shellcheck-on-save.zsh"
```

Requires `shellcheck` installed (`pacman -S shellcheck`).

## Usage

```zsh
cssh status       # is shellcheck available?
cssh script.sh    # lint a file now
```

A `preexec` hook remembers shell-script-looking paths from redirect/`tee`/`sed -i`/`mv`/`cp` commands; `precmd` lints the file on the next prompt.

## Configuration
- `CSSH_DISABLE=1` — disable the hook
- `CSSH_EXTS` — extensions to lint (default `.sh .zsh .bash`)

## Safety
Read-only lint output.
