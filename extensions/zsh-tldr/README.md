# zsh-tldr

Instant command cheatsheets — a built-in `tldr`-style page set plus support for custom pages. No network needed.

## Install
Copy `tldr.zsh` to `~/.zsh/` and add to `~/.zshrc`:

```zsh
source "$HOME/.zsh/tldr.zsh"
```

## Usage

```zsh
ctldr tar              # show tar cheatsheet
ctldr git              # git quick reference
ctldr list             # list all covered commands
ctldr search ssh       # search page names
```

Built-in pages: `tar git ssh docker kubectl journalctl systemctl find grep sed awk curl jq rsync chmod dd openssl`.

## Custom pages
Drop `<command>.md` files into `${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/tldr/pages/` (or set `CTLRD_PAGES_DIR`). A custom page overrides the built-in one for the same command.

## Safety
Read-only lookup — never executes the commands it prints.
