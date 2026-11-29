# zsh-safe-delete

Moves files to a timestamped trash directory instead of deleting them permanently, with restore support. Complements `zsh-workflow-guardian`, which warns about destructive commands — this extension makes them recoverable.

## Install
Copy `safe-delete.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/safe-delete.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
zsd rm file.txt dir/          # move to trash
zsd mv old.txt new.txt        # move via trash (original recoverable)
zsd list                      # list trashed items
zsd restore 3                 # restore the 3rd listed item
zsd empty --confirm           # permanently empty trash (explicit opt-in)
```

Trash lives in `${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/safe-delete/` as timestamped slots; every operation is appended to `.trash-log` inside it.

## Configuration

- `ZSD_TRASH_DIR` — trash location
- `ZSD_KEEP` — reserved for future retention pruning (currently all slots are kept)

## Safety

Nothing runs automatically. Deletion only happens through explicit `zsd` calls, and `zsd empty` refuses without `--confirm`.
