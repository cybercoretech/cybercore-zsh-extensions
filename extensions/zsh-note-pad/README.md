# zsh-note-pad

Freeform per-project scratchpad — timestamped notes keyed by git root (or cwd outside repos). Lighter than `zsh-session-continuity`.

## Install
Copy `note-pad.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/note-pad.zsh"
```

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
