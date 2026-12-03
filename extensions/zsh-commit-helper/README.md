# zsh-commit-helper

Review staged changes and draft a conventional-commit message — heuristics only, no LLM.

## Install
Copy `commit-helper.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/commit-helper.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-commit-helper)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cch` then belongs to the loader: `cze unload zsh-commit-helper` removes it and `cze load zsh-commit-helper` brings it back. Use one way or the other: if `commit-helper.zsh` was already sourced directly, the loader refuses to load it and says why.

## Usage

```zsh
cch              # staged summary + suggested message (default)
cch amend        # same, but for HEAD's changes
cch files        # just list staged files
```

Output: staged stat, a suggested `type(scope): areas` line, and the file list in a markdown block — paste-ready for your commit message.

## Safety
Read-only: never stages, commits, or amends anything.
