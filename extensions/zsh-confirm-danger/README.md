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

the preexec hook then belong to the loader: `cze unload zsh-confirm-danger` removes them and `cze load zsh-confirm-danger` brings them back. `CCD_DISABLE` works the same way: set it and the loader adds no hooks. Use one way or the other: if `confirm-danger.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage
Automatic via `preexec` hook. On a match it prints the pattern and command, then asks `Run anyway? [y/N]`.

## Built-in patterns
Recursive force deletes on `/`, `~`, `$HOME`; `dd` to raw devices; `mkfs`/`fdisk`/`wipefs`; destructive git (`reset --hard`, `clean -f`, force push); `history -c`; `chmod -R 777`; fork bombs; shutdown/reboot; `kill -9 -1`; iptables flush; user/group deletion.

## Configuration
- `CCD_DISABLE=1` — disable hook
- `CCD_MODE=warn` — warn only, never block
- `CCD_PATTERNS_FILE` — extra ERE patterns, one per line; `!` prefix = allow override

## Safety
This is the safety layer — keep it enabled.
