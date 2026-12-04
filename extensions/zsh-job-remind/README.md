# zsh-job-remind

Warns about still-running background jobs when you `cd` or exit the shell, so dev servers don't get orphaned silently.

## Install
Copy `job-remind.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/job-remind.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-job-remind)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cjr` and the precmd hook then belong to the loader: `cze unload zsh-job-remind` removes them and `cze load zsh-job-remind` brings them back. `CJR_DISABLE` works the same way: set it and the loader adds no hooks. Use one way or the other: if `job-remind.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

Automatic — a `precmd` hook lists running jobs when you change directory or close the shell.

```zsh
cjr list     # show current background jobs
cjr status   # same, with details
```

## Configuration
- `CJR_DISABLE=1` — disable reminders
- `CJR_ONLY_ON_CD=1` — only remind on directory change (not every prompt)

## Safety
Read-only reporting via `jobs`.
