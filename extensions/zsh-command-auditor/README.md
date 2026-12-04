# zsh-command-auditor

Records command text, timestamp, working directory, and exit status in a local daily log. Logs may contain secrets.

## Install
Copy `command-auditor.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/command-auditor.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-command-auditor)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`ccaudit` and the preexec and precmd hooks then belong to the loader: `cze unload zsh-command-auditor` removes them and `cze load zsh-command-auditor` brings them back. Use one way or the other: if `command-auditor.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Safety
This extension does not silently execute proposed commands or destructive recovery actions.
