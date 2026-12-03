# zsh-alias-doctor

Audit your aliases and functions: broken targets, missing commands, and function/command shadows.

## Install
Copy `alias-doctor.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/alias-doctor.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-alias-doctor)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cad` then belongs to the loader: `cze unload zsh-alias-doctor` removes it and `cze load zsh-alias-doctor` brings it back. Use one way or the other: if `alias-doctor.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
cad              # full audit (aliases + functions)
cad aliases      # aliases only
cad funcs        # function shadow report
```

Reports aliases whose first word resolves to no command, and functions that shadow external binaries.

## Configuration
- `CAD_DIR` — reserved for future report output

## Safety
Read-only — never modifies aliases or functions.
