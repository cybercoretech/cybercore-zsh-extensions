# zsh-tmp-watcher

Find stale files in temp/cache/build dirs with size totals — read-only candidates for cleanup.

## Install
Copy `tmp-watcher.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/tmp-watcher.zsh"
```

## Usage

```zsh
ctw                  # files older than 7d in default dirs
ctw 30               # older than 30 days
ctw -s               # summary totals only
ctw -d /tmp ~/.cache # scan specific dirs
```

Default dirs: `/tmp`, `$XDG_CACHE_HOME`, `./target`, `./node_modules/.cache`, `./build`, `./dist`.

Pairs with `zsh-safe-delete`: review with `ctw`, remove via `zsd rm` for recoverability.

## Safety
Never deletes — lists only.
