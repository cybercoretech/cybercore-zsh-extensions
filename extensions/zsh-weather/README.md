# zsh-weather

Quick weather lookup via wttr.in — no API key, GET-only.

## Install
Copy `weather.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/weather.zsh"
```

## Usage

```zsh
cwx              # weather for detected location
cwx Tokyo        # named city
cwx -f           # 3-day forecast format
```

Requires `curl`. Graceful message when offline.

## Configuration
- `CWX_FORMAT` — wttr.in format override (default `0` = one-line)

## Safety
Single outbound GET to wttr.in, only when invoked.
