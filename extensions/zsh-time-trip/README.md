# zsh-time-trip

History search that shows *when* commands ran — `fc -li` with timestamps.

## Install
Copy `time-trip.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/time-trip.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-time-trip)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`ctrip` then belongs to the loader: `cze unload zsh-time-trip` removes it and `cze load zsh-time-trip` brings it back. Use one way or the other: if `time-trip.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
ctrip docker          # history entries matching 'docker', with timestamps
ctrip -n 20           # last 20 commands with timestamps
ctrip show 3          # timestamp of the 3rd-from-last command
```

Timestamps require `EXTENDED_HISTORY` or `INC_APPEND_HISTORY` in your zsh options.

## Safety
Read-only history access.
