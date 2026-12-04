# zsh-snippet-expander

Named command snippets you trigger on demand with `csnipx` — store a trigger → command mapping, run it with args.

## Install
Copy `snippet-expander.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/snippet-expander.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-snippet-expander)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`csnip` and `csnipx` then belong to the loader: `cze unload zsh-snippet-expander` removes them and `cze load zsh-snippet-expander` brings them back. Use one way or the other: if `snippet-expander.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
csnip add deploy 'cd ~/app && make deploy'
csnip list
csnip rm deploy

csnipx deploy          # prints the expanded command, then runs it
csnipx -n deploy arg   # print expansion only, don't run
csnipx deploy --fast   # args are appended to the snippet
```

Triggers may contain `a-z A-Z 0-9 _ -`. Snippets live in `${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/snippets` as `trigger<TAB>command` lines. Pipes and redirections inside a snippet work (executed via `eval`).

## Safety
`csnipx` prints the full expanded command before running it. Use `csnipx -n` to preview without executing.
