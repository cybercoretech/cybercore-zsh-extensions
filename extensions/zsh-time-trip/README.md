# zsh-time-trip

History search that shows *when* commands ran — `fc -li` with timestamps.

## Install
Copy `time-trip.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/time-trip.zsh"
```

## Usage

```zsh
ctrip docker          # history entries matching 'docker', with timestamps
ctrip -n 20           # last 20 commands with timestamps
ctrip show 3          # timestamp of the 3rd-from-last command
```

Timestamps require `EXTENDED_HISTORY` or `INC_APPEND_HISTORY` in your zsh options.

## Safety
Read-only history access.
