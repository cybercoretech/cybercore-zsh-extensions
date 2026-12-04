# zsh-release-checklist

Pre-release gate report for the current repo: working-tree state, upstream sync, distance from the base branch, a merge-conflict preview, and tag context. Run it before tagging or opening a release PR.

## Install
Copy `release-checklist.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/release-checklist.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-release-checklist)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`crc` then belongs to the loader: `cze unload zsh-release-checklist` removes it and `cze load zsh-release-checklist` brings it back. Use one way or the other: if `release-checklist.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
crc              # checklist for HEAD
crc v1.2.3       # checklist evaluated at a specific ref
```

Each check prints PASS / WARN / FAIL with a one-line detail. The command exits non-zero when blockers exist, so it can gate scripts: `crc || echo "not ready"`.

## Safety

Read-only — `git status`, `rev-list`, `merge-tree --write-tree` (a dry-run merge that writes only to the object store), and `describe`. No commits, pushes, or tags.
