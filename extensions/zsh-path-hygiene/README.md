# zsh-path-hygiene

Audits `PATH` for missing, duplicate, relative, and non-searchable entries, flags user directories that sit before system dirs (potential tool shadowing), and prints a cleaned `PATH` you can `eval` yourself. It never modifies your environment.

## Install
Copy `path-hygiene.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/path-hygiene.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-path-hygiene)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cph` and the precmd hook then belong to the loader: `cze unload zsh-path-hygiene` removes them and `cze load zsh-path-hygiene` brings them back. Use one way or the other: if `path-hygiene.zsh` was already sourced directly, the loader refuses to load it and says why.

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
