# zsh-alias-doctor

Audit your aliases and functions: broken targets, missing commands, and function/command shadows.

## Install
Copy `alias-doctor.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/alias-doctor.zsh"
```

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
