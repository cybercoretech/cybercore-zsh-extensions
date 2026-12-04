# zsh-multi-cd

Directory stack for quick navigation — every `cd` automatically pushes the previous directory onto a deduplicated stack.

## Install
Copy `multi-cd.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/multi-cd.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-multi-cd)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`mcd` and the precmd hook then belong to the loader: `cze unload zsh-multi-cd` removes them and `cze load zsh-multi-cd` brings them back. Use one way or the other: if `multi-cd.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
cd /some/dir          # previous dir is pushed automatically
mcd back              # return to previous dir
mcd back 3            # jump 3 dirs back
mcd jump 2            # same as back
mcd list              # show stack, most recent first
mcd                   # same as list
mcd clear             # empty the stack
mcd path              # show the stack file
```

Stack persists in `${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/multi-cd/stack`.

## Safety
Navigation only — never deletes or modifies files.
