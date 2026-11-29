# zsh-conflict-resolver

Detect git merge/rebase conflict markers and walk you through each conflicted file.

## Install
Copy `conflict-resolver.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/conflict-resolver.zsh"
```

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
