# zsh-env-audit

Health-checks your shell environment: PATH entries that are missing, duplicated, relative, or not searchable — plus directory-valued variables (`VIRTUAL_ENV`, `CONDA_PREFIX`, `MANPATH`, `JAVA_HOME`, …) pointing at paths that no longer exist. Also warns if your cwd gets deleted.

## Install
Copy `env-audit.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/env-audit.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-env-audit)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cea` and the precmd hook then belong to the loader: `cze unload zsh-env-audit` removes them and `cze load zsh-env-audit` brings them back. Use one way or the other: if `env-audit.zsh` was already sourced directly, the loader refuses to load it and says why.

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
