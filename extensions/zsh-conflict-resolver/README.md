# zsh-conflict-resolver

Detect git merge/rebase conflict markers and walk you through each conflicted file.

## Install
Copy `conflict-resolver.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/conflict-resolver.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-conflict-resolver)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`ccr` then belongs to the loader: `cze unload zsh-conflict-resolver` removes it and `cze load zsh-conflict-resolver` brings it back. Use one way or the other: if `conflict-resolver.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
ccr              # list conflicted files + conflict counts
ccr <file>       # show each <<<<<<< block in that file
ccr --markers    # show raw conflict markers only
ccr status       # merge/rebase state summary
```

During a merge or rebase it reads `git diff --name-only --diff-filter=U` and scans for `<<<<<<<`/`=======`/`>>>>>>>` markers.

## Safety
Read-only — never edits files or runs `git checkout --theirs` etc.
