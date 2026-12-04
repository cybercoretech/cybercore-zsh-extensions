# zsh-shellcheck-on-save

Run `shellcheck` on shell files after you write to them from the command line — reports only, never modifies.

## Install
Copy `shellcheck-on-save.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/shellcheck-on-save.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-shellcheck-on-save)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cslint` and the preexec and precmd hooks then belong to the loader: `cze unload zsh-shellcheck-on-save` removes them and `cze load zsh-shellcheck-on-save` brings them back. `CSLINT_DISABLE` works the same way: set it and the loader adds no hooks. Use one way or the other: if `shellcheck-on-save.zsh` was already sourced directly, the loader refuses to load it and says why.

Requires `shellcheck` installed (`pacman -S shellcheck`).

## Usage

```zsh
cslint status       # is shellcheck available?
cslint script.sh    # lint a file now
```

> Renamed from `cssh`, which [zsh-ssh-context](../zsh-ssh-context/) also uses. Replace `cssh` with `cslint` in your habits or scripts; the old `CSSH_*` settings still work.

A `preexec` hook remembers shell-script-looking paths from redirect/`tee`/`sed -i`/`mv`/`cp` commands; `precmd` lints the file on the next prompt.

## Configuration
- `CSLINT_DISABLE=1` — disable the hook (old name `CSSH_DISABLE` still works)
- `CSLINT_EXTS` — extensions to lint (default `.sh .zsh .bash`; old name `CSSH_EXTS` still works)

## Safety
Read-only lint output.
