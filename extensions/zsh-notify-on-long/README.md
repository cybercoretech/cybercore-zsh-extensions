# zsh-notify-on-long

Desktop/terminal notification when a foreground command runs longer than N seconds.

## Install
Copy `notify-on-long.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/notify-on-long.zsh"
```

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
