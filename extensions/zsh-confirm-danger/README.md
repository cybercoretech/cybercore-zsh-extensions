# zsh-confirm-danger

Hard interactive gate for dangerous command patterns — stronger than `zsh-workflow-guardian`'s warning: matched commands block until you confirm.

## Install
Copy `confirm-danger.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/confirm-danger.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-confirm-danger)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

the `accept-line` widget then belongs to the loader: `cze unload zsh-confirm-danger` gives Enter back and `cze load zsh-confirm-danger` gates it again. `CCD_DISABLE` works the same way: set it and the loader adds no widget. Use one way or the other: if `confirm-danger.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage
Automatic: it wraps the `accept-line` widget, so the line is checked when you press Enter, before it runs. On a match it prints the pattern and command, then asks `Run anyway? [y/N]` (one key). `y` runs the line; anything else keeps it in the editor so you can fix or clear it. If another plugin already wrapped `accept-line`, confirm-danger passes the line on to it; `_ccd_uninstall_widget` puts it back.

## Built-in patterns
Recursive force deletes on `/`, `~`, `$HOME`; `dd` to raw devices; `mkfs`/`fdisk`/`wipefs`; destructive git (`reset --hard`, `clean -f`, force push); `history -c`; `chmod -R 777`; fork bombs; shutdown/reboot; `kill -9 -1`; iptables flush; user/group deletion.

## Configuration
- `CCD_DISABLE=1` — disable the gate (set before sourcing to skip the widget; set later to let every line through)
- `CCD_MODE=warn` — print a warning and run the line, never ask
- `CCD_PATTERNS_FILE` — extra ERE patterns, one per line; `!` prefix = allow override

## Safety
This is the safety layer — keep it enabled.
