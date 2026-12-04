# zsh-ssh-context

Per-host notes and quick-connect for SSH. Store what you need to remember about each host — "prod runs k8s", "bastion jumps to the db" — and look it up before connecting.

## Install
Copy `ssh-context.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/ssh-context.zsh"
```

### Through the CyberCore loader
This extension also works with the API v1 loader. Instead of the `source` line above:

```zsh
CZE_ENABLED=(zsh-ssh-context)
source /path/to/cybercore-zsh-extensions/cybercore-zsh.plugin.zsh
```

`cssh` then belongs to the loader: `cze unload zsh-ssh-context` removes it and `cze load zsh-ssh-context` brings it back. Use one way or the other: if `ssh-context.zsh` was already sourced directly, the loader refuses to load it and says why.

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cssh mark prod Kubernetes cluster, use kubectl ctx prod
cssh prod              # shows the note + suggested `ssh prod`
cssh list              # all saved hosts
cssh unmark old-box    # remove a note
cssh path              # show the data file
```

Notes live in `host<TAB>note` lines under `CSSH_FILE` (`~/.local/share/cybercore/ssh-context/hosts` by default) — hand-editable.

## Safety

Lookup prints the suggested `ssh` command for you to run; it never connects or executes anything itself.
