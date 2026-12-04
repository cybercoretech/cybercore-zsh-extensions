# zsh-weather

Quick weather lookup via wttr.in — no API key, GET-only.

## Install
Copy `weather.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/weather.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-weather)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cwx` then belongs to the loader: `cze unload zsh-weather` removes it and `cze load zsh-weather` brings it back. Use one way or the other: if `weather.zsh` was already sourced directly, the loader refuses to load it and says why.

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
