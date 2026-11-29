# zsh-watch-output

Re-run a command when watched files change — a lightweight `entr`/`watchexec` for the shell.

## Install
Copy `watch-output.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/watch-output.zsh"
```

## Usage

```zsh
cwo "pytest -x" src/ tests/    # re-run pytest when files change
cwo -i "npm test" .            # ignore .git etc. (default ignores)
cwo stop                      # stop the current watcher
cwo status                    # is a watcher running?
```

Uses `inotifywait` when available, falls back to polling `find -newer` every 2s.

## Configuration
- `CWO_POLL` — poll interval seconds (default 2)
- `CWO_IGNORE` — extra ignore patterns

## Safety
Runs whatever command you give it — same trust level as typing it yourself.
