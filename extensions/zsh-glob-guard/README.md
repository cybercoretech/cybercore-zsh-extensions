# zsh-glob-guard

Warns before destructive commands whose glob arguments expand to a large number of files. A `preexec` hook — it prints a warning and lets you decide; it never blocks or modifies anything.

## Install
Copy `glob-guard.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/glob-guard.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
zgg status          # show hook state and threshold
zgg test "rm -rf *.log"   # dry-run the check on any command string
```

## Behavior

- Watches destructive verbs: `rm mv chmod chown chgrp rsync unlink wipe shred`, plus `find … -delete`.
- Counts how many files each glob argument would match in `$PWD`.
- Warns loudly at `ZGG_MAX` matches (default 25), prints the count for smaller expansions.
- Recursive (`**`), absolute, hidden, and parent-relative globs are flagged as "too large to count" rather than expanded — expanding them could be expensive or dangerous.
- Set `ZGG_DISABLE=1` before sourcing to keep the file installed but inactive.

## Safety

Warn-only by design. It complements `zsh-workflow-guardian` (which flags the command itself) by quantifying the blast radius of globs.
