# zsh-dir-jump

Named directory bookmarks with frecency ranking. Marks persist across sessions in a plain-text file under XDG data.

## Install
Copy `dir-jump.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/dir-jump.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cdj mark api ~/Devspace/api     # bookmark a directory
cdj api                         # jump to it
cdj                             # interactive picker, most-used first
cdj list                        # show marks with visit counts
cdj unmark api                  # remove a mark
cdj bump                        # manually record a visit
```

A `precmd` hook automatically records directory visits (as `auto` entries, deduplicated by path), so the bare `cdj` picker behaves like a small frecent directory jumper — most-used directories float to the top. Named marks via `cdj mark` coexist with these entries.

## Configuration

- `ZDJ_DIR` — directory holding the `marks` file (default: `${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/dir-jump`)

## Safety

Marks are stored as `name<TAB>path<TAB>count` lines. Jumping only works while the marked path still exists; stale marks report an error instead of failing silently.
