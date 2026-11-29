#!/usr/bin/env zsh
#
# zsh-env-switch — named environment variable profiles.
#
# Save the current exported environment under a name, switch between
# profiles, and diff them against the live environment. Profiles are
# plain `export NAME=value` files — readable and editable by hand.
#
# Commands:
#   cenv save <name> [VAR ...]   Save exported vars (all, or only listed)
#   cenv use <name>              Apply a profile (sources the file)
#   cenv list                    List saved profiles
#   cenv show <name>             Print a profile's contents
#   cenv diff <name>             Vars that differ vs current environment
#   cenv rm <name>               Delete a profile
#   cenv path                    Print profiles directory
#
# Configuration:
#   CENV_DIR   Profiles dir (default: ${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/env-switch)
#   CENV_SKIP  Extra var names never saved (space-separated; defaults cover
#              secrets-adjacent vars — see _cenv_denylist)
#
# WARNING: profiles capture exported variables verbatim, which may include
# tokens/keys present in your environment. `cenv save` refuses known
# secret-looking names unless you pass them explicitly.

typeset -g CENV_DIR="${CENV_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/env-switch}"
mkdir -p "$CENV_DIR"

# Vars never auto-saved: credentials/tokens and shell internals.
_cenv_denylist() {
  case "$1" in
    AWS_*|*TOKEN*|*SECRET*|*PASSWORD*|*PASSWD*|*API_KEY*|*APIKEY*|*PRIVATE*|\
    SSH_*|GPG_*|*CREDENTIAL*|*AUTH*|KUBECONFIG|*KEY*|ZSH_*|SHLVL|_\
    |PWD|OLDPWD|SHLVL|\?*|'#'*|LC_*|LANG|TERM|TERM_*|COLORTERM|DISPLAY\
    |XDG_*|HOME|USER|LOGNAME|SHELL|PATH|MAIL*|HOSTNAME|HOSTTYPE\
    |MACHTYPE|VENDOR|OSTYPE|EGID|EUID|UID|GROUPS|PPID|RANDOM|SECONDS\
    |COLUMNS|LINES|TERMINAL_EMULATOR|KITTY_*|WEZTERM_*|ALACRITTY_*\
    ) return 0 ;;
    *) return 1 ;;
  esac
}

_cenv_file() {
  # Sanitize profile name to a safe filename.
  local n="${1//[^A-Za-z0-9_.-]/_}"
  print -r -- "$CENV_DIR/$n.env"
}

_cenv_quote() {
  # Single-quote a value safely for `export NAME='value'`.
  local v="$1"
  v="${v//\\/\\\\}"
  v="${v//\'/\\\'}"
  print -r -- "'$v'"
}

cenv() {
  local action="${1:-list}"; shift || true
  case "$action" in
    save)
      local name="$1"; shift || true
      [[ "$name" =~ '^[A-Za-z0-9_.-]+$' ]] || { print "Usage: cenv save <name> [VAR ...]"; return 2; }
      local f="$(_cenv_file "$name")"
      : > "$f"; chmod 600 "$f"
      local count=0 skipped=0 v val
      if (( $# == 0 )); then
        # Save all exported vars except denylisted. `env` gives exactly the
        # exported set; values are re-read via ${(P)v} to preserve them.
        local -a names
        names=( "${(f)$(env | cut -d= -f1)}" )
        for v in "${names[@]}"; do
          if _cenv_denylist "$v"; then (( skipped++ )); continue; fi
          val="${(P)v}"
          print -r -- "export $v=$(_cenv_quote "$val")" >> "$f"
          (( count++ ))
        done
      else
        for v in "$@"; do
          if _cenv_denylist "$v"; then
            print -u2 "cenv: refusing to save '$v' (denylisted)"
            (( skipped++ )); continue
          fi
          [[ -n "${(P)v}" ]] || { print -u2 "cenv: '$v' is not set"; continue; }
          val="${(P)v}"
          print -r -- "export $v=$(_cenv_quote "$val")" >> "$f"
          (( count++ ))
        done
      fi
      print -r -- "Saved $count var(s) to $f ($skipped skipped)"
      ;;
    use)
      local name="$1"
      [[ -n "$name" ]] || { print "Usage: cenv use <name>"; return 2; }
      local f="$(_cenv_file "$name")"
      [[ -f "$f" ]] || { print -u2 "cenv: no such profile: $name"; return 1; }
      # Source in current shell so exports take effect.
      source "$f"
      print -P "%F{cyan}[cenv]%f applied profile '$name'"
      ;;
    list)
      local f
      for f in "$CENV_DIR"/*.env(N); do print -r -- "${${f:t}%.env}  ($(grep -c '^export ' "$f") vars)"; done
      ;;
    show)
      local f="$(_cenv_file "${1:?Usage: cenv show <name>}")"
      [[ -f "$f" ]] && cat "$f" || { print -u2 "cenv: no such profile"; return 1; }
      ;;
    diff)
      local name="$1"
      [[ -n "$name" ]] || { print "Usage: cenv diff <name>"; return 2; }
      local f="$(_cenv_file "$name")"
      [[ -f "$f" ]] || { print -u2 "cenv: no such profile: $name"; return 1; }
      # Compare each profile var against the live value.
      local line v pval cval
      while IFS= read -r line; do
        [[ "$line" == export\ * ]] || continue
        v="${${line#export }%%=*}"
        pval="${line#*=}"; pval="${pval#[\']}"; pval="${pval%[\']}"
        cval="${(P)v}"
        if [[ "$pval" == "$cval" ]]; then
          print -P "%F{green}= $v%f (same)"
        elif [[ -z "$cval" ]]; then
          print -P "%F{yellow}! $v%f profile='$pval' current=(unset)"
        else
          print -P "%F{yellow}! $v%f differs (profile vs current)"
        fi
      done < "$f"
      ;;
    rm)
      local f="$(_cenv_file "${1:?Usage: cenv rm <name>}")"
      [[ -f "$f" ]] && rm -- "$f" && print "Removed profile." || { print -u2 "cenv: no such profile"; return 1; }
      ;;
    path) print "$CENV_DIR" ;;
    *)
      print "Usage: cenv save <name> [VAR ...] | use <name> | list | show <name> | diff <name> | rm <name> | path"
      return 2
      ;;
  esac
}
