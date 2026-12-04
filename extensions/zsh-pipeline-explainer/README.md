# zsh-pipeline-explainer

Explains what a shell pipeline does, stage by stage, before you run it. Complements `zsh-intent-bridge` (goal → command) and `zsh-explain-autofix` (error → fix): this one reviews a command you already typed.

## Install
Copy `pipeline-explainer.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/pipeline-explainer.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-pipeline-explainer)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cpe` then belongs to the loader: `cze unload zsh-pipeline-explainer` removes it and `cze load zsh-pipeline-explainer` brings it back. Use one way or the other: if `pipeline-explainer.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cpe cat file.log | grep ERROR | sort | uniq -c | sort -rn | head
cpe --last        # explain your previous command
```

Stages are split on `|`, `||`, `&&`, `;` using shell-style tokenization (quotes respected). Each stage is matched against a built-in dictionary of ~120 common commands; redirections (`>`, `>>`, `2>`) are called out separately. Unrecognized commands are flagged loudly rather than guessed.

## Configuration

- `CPE_STRICT` — warn on unrecognized stages (default: `1`)

## Safety

Nothing is executed. `cpe` only prints an explanation.
