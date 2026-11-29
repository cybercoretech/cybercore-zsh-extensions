# zsh-ssh-context

Per-host notes and quick-connect for SSH. Store what you need to remember about each host — "prod runs k8s", "bastion jumps to the db" — and look it up before connecting.

## Install
Copy `ssh-context.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/ssh-context.zsh"
```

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
