# zsh-job-remind

Warns about still-running background jobs when you `cd` or exit the shell, so dev servers don't get orphaned silently.

## Install
Copy `job-remind.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/job-remind.zsh"
```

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
