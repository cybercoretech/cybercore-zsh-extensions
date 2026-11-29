# zsh-multi-cd

Directory stack for quick navigation — every `cd` automatically pushes the previous directory onto a deduplicated stack.

## Install
Copy `multi-cd.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/multi-cd.zsh"
```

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
