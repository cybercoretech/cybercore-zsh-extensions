# zsh-notify-on-long

Desktop/terminal notification when a foreground command runs longer than N seconds.

## Install
Copy `notify-on-long.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/notify-on-long.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-notify-on-long)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cnl` then belongs to the loader: `cze unload zsh-notify-on-long` removes it and `cze load zsh-notify-on-long` brings it back. Its `preexec`/`precmd` hooks are registered through the API too, and `CNL_DISABLE=1` still turns them off. Use one way or the other: if `notify-on-long.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
cnl status         # show threshold and notifier
cnl set 30          # notify after 30s (default 10)
cnl test            # fire a test notification
```

## Notifiers (auto-detected)
1. `notify-send` (desktop)
2. OSC 9 / OSC 777 escape (terminal bell-style)
3. `printf '\a'` audible bell fallback

## Configuration
- `CNL_THRESHOLD` — seconds before notify (default 10)
- `CNL_DISABLE=1` — disable hook

## Safety
Notification only; the command runs normally.
