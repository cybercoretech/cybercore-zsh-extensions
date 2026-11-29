# zsh-path-hygiene

Audits `PATH` for missing, duplicate, relative, and non-searchable entries, flags user directories that sit before system dirs (potential tool shadowing), and prints a cleaned `PATH` you can `eval` yourself. It never modifies your environment.

## Install
Copy `path-hygiene.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/path-hygiene.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cph              # full PATH audit
cph fix          # print `export PATH='...'` cleaned (deduped, existing only)
cph which git    # show which PATH entries provide a command
```

A `precmd` hook also warns if `$PWD` has been deleted out from under the shell.

## Safety

`cph fix` only prints the export line — applying it is your choice. The precmd hook is warn-only.
