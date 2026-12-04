# zsh-watch-output

Re-run a command when watched files change — a lightweight `entr`/`watchexec` for the shell.

## Install
Copy `watch-output.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/watch-output.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-watch-output)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cwatch` then belongs to the loader: `cze unload zsh-watch-output` removes it and `cze load zsh-watch-output` brings it back. Use one way or the other: if `watch-output.zsh` was already sourced directly, the loader refuses to load it and says why.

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
