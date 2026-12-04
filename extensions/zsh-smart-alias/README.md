# zsh-smart-alias

Mines your command history for repeatedly-typed long commands and suggests aliases for them. Suggestions are printed for review — nothing is installed automatically.

## Install
Copy `smart-alias.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/smart-alias.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-smart-alias)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cali` then belongs to the loader: `cze unload zsh-smart-alias` removes it and `cze load zsh-smart-alias` brings it back. Use one way or the other: if `smart-alias.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cali suggest              # commands run >=3x and >=40 chars
cali suggest 5 60         # stricter thresholds
cali check "git log --oneline -20"   # how often an exact command ran
cali list                 # show current aliases
```

Noise is filtered: short commands, `cd`/`ls`/`pwd`, editors, `ssh`, `sudo`, and the pack's own lookup commands are skipped. Alias names are derived from the command's first words and skipped if they collide with an existing alias or function.

## Safety

Reads `fc -l` history only. Output is text you copy into your config yourself.
