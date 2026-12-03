# zsh-note-pad

Freeform per-project scratchpad — timestamped notes keyed by git root (or cwd outside repos). Lighter than `zsh-session-continuity`.

## Install
Copy `note-pad.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/note-pad.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-note-pad)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cnote` then belongs to the loader: `cze unload zsh-note-pad` removes it and `cze load zsh-note-pad` brings it back. Use one way or the other: if `note-pad.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
cnote add "deploy needs --flag X"
cnote list          # last 20 notes
cnote list 50       # last 50
cnote clear         # delete this project's notes
cnote path          # show the notes file
```

Notes live in `${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/note-pad/<project>.md`.

## Safety
Writes only to its own data dir.
