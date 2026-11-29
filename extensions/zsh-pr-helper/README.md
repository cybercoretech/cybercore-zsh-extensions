# zsh-pr-helper

Drafts a pull request title and body from the current branch's diff. Read-only — prints markdown for you to review and paste. Complements `zsh-git-sentinel` (state diagnostics) by producing the artifact itself.

## Install
Copy `pr-helper.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/pr-helper.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cpr                  # draft PR vs auto-detected base (origin/HEAD, main, master, develop)
cpr develop          # draft vs a specific base
cpr commits          # just list the commits that would be in the PR
```

Output includes a suggested title (from the latest commit subject), a commit-summary bullet list, diff stats, and the touched-file list (capped at 20).

## Safety

Pure `git log`/`git diff` reads. No pushes, no `gh` calls, no writes.
