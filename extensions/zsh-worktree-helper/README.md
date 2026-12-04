# zsh-worktree-helper

Safe `git worktree` management with sensible defaults: worktrees are created as siblings of the repo, branches are made from a chosen base, and removal delegates to `git worktree remove` (which refuses dirty trees).

## Install
Copy `worktree-helper.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/worktree-helper.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-worktree-helper)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`gwt` then belongs to the loader: `cze unload zsh-worktree-helper` removes it and `cze load zsh-worktree-helper` brings it back. Use one way or the other: if `worktree-helper.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
gwt list                    # git worktree list
gwt new fix-login           # ../<repo>-fix-login on new branch fix-login (from HEAD)
gwt new fix-login develop   # same, branched from develop
gwt cd fix-login            # jump into the worktree
gwt rm fix-login            # remove (git refuses if it has changes)
gwt prune                   # prune stale worktree metadata
```

Worktree paths default to `<repo-parent>/<repo>-<name>`; set `GWT_ROOT` to override.

## Safety

`gwt rm` uses `git worktree remove`, which refuses to delete worktrees containing modifications or untracked files — you must clean or `--force` via plain git if you really mean it.
