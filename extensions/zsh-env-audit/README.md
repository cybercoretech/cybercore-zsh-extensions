# zsh-env-audit

Health-checks your shell environment: PATH entries that are missing, duplicated, relative, or not searchable — plus directory-valued variables (`VIRTUAL_ENV`, `CONDA_PREFIX`, `MANPATH`, `JAVA_HOME`, …) pointing at paths that no longer exist. Also warns if your cwd gets deleted.

## Install
Copy `env-audit.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/env-audit.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cea           # full audit (PATH + directory vars)
cea path      # PATH only
cea vars      # directory vars only
```

Set `CEA_EXTRA_VARS="MY_DIR_VAR OTHER_DIR"` to audit additional variables.

## Safety

Read-only reporting. The `precmd` hook only prints a warning when `$PWD` no longer exists — it changes nothing.
