# zsh-env-audit-schedule

Periodic environment audit digest — appends dated PATH/directory-var findings to a log so environment rot is visible over time.

## Install
Copy `env-audit-schedule.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/env-audit-schedule.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-env-audit-schedule)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`ceas` then belongs to the loader: `cze unload zsh-env-audit-schedule` removes it and `cze load zsh-env-audit-schedule` brings it back. Use one way or the other: if `env-audit-schedule.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
ceas run          # audit now, append to digest log
ceas show         # last 5 digest entries
ceas show 10      # last 10
ceas install      # print a systemd --user timer suggestion
ceas path         # digest file location
```

Standalone — does not require `zsh-env-audit` to be loaded.

## Configuration
- `CEAS_FILE` — digest path (default `${XDG_STATE_HOME:-~/.local/state}/cybercore/env-audit-schedule/digest.log`)

## Safety
Read-only audit; writes only to its digest file.
