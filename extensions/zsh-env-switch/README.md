# zsh-env-switch

Named environment variable profiles: save your exported environment under a name, switch between profiles, and diff them against the live environment. Complements `zsh-context-aware`, which detects environments — this one manages them.

## Install
Copy `env-switch.zsh` to `~/.zsh/` and add this line to `~/.zshrc`:

```zsh
source "$HOME/.zsh/env-switch.zsh"
```

Restart Zsh. Review the source before enabling it.

## Usage

```zsh
cenv save work                 # snapshot all exported vars (denylist applied)
cenv save ci AWS_REGION NODE_ENV  # snapshot only listed vars
cenv use work                  # apply the profile in this shell
cenv diff work                 # compare profile vs current environment
cenv list / show / rm / path
```

Profiles are plain `export NAME='value'` files under `CENV_DIR`, mode `600` — readable and hand-editable.

## Configuration

- `CENV_DIR` — profiles directory
- `CENV_SKIP` — reserved for extra denylist entries

## Safety

`cenv save` refuses variables that look secret-bearing (`*TOKEN*`, `*SECRET*`, `*KEY*`, `AWS_*`, `SSH_*`, etc.) unless you name them explicitly. `cenv use` sources the profile file — only install profiles you created or trust, since the file is executable shell syntax.
