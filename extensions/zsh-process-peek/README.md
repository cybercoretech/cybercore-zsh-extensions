# zsh-process-peek

Read-only visibility into the processes and ports tied to your current work: listeners, port owners, processes rooted in `$PWD`, and name lookups. Nothing is killed or signalled.

## Install
Copy `process-peek.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/process-peek.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cpp                 # summary: listeners + processes in $PWD
cpp ports           # listening TCP/UDP sockets
cpp ports 3000      # filter listeners
cpp who 5432        # what listens on a port
cpp here            # processes whose cwd is inside $PWD
cpp name node       # processes matching a pattern
cpp tree            # parent/child view (default: current shell)
cpp tree 1234       # tree for a specific pid
```

## Requirements

`ss` or `netstat` for ports, `/proc` or `lsof` for `here`, `pgrep` or `ps` for `name`, `pstree` or `ps` for `tree`. Missing tools produce a clear message, not a crash.

## Safety

Strictly read-only — inspect, report, never signal.
