# zsh-commit-helper

Review staged changes and draft a conventional-commit message — heuristics only, no LLM.

## Install
Copy `commit-helper.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/commit-helper.zsh"
```

## Usage

```zsh
cch              # staged summary + suggested message (default)
cch amend        # same, but for HEAD's changes
cch files        # just list staged files
```

Output: staged stat, a suggested `type(scope): areas` line, and the file list in a markdown block — paste-ready for your commit message.

## Safety
Read-only: never stages, commits, or amends anything.
