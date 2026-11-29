#!/usr/bin/env zsh
#
# zsh-env-audit-schedule — periodic environment audit digest.
#
# Runs a compact PATH + directory-var audit and appends a dated report
# to a log file, so environment rot accumulates visibly instead of
# silently. Standalone (does not depend on zsh-env-audit being loaded).
#
# Commands:
#   ceas run       Run audit now and append to the digest log
#   ceas show [n]  Show last n digest entries (default 5)
#   ceas path      Print the digest file location
#   ceas install   Print a systemd --user timer suggestion (does NOT install)
#
# Configuration:
#   CEAS_FILE   Digest file (default: ${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/env-audit-schedule/digest.log)

typeset -g CEAS_FILE="${CEAS_FILE:-${XDG_STATE_HOME:-$HOME/.local/state}/cybercore/env-audit-schedule/digest.log}"
mkdir -p "${CEAS_FILE:h}"

_ceas_dir_vars() {
  local -a vars=( VIRTUAL_ENV CONDA_PREFIX CDPATH MANPATH GOROOT GOPATH \
    CARGO_HOME RUSTUP_HOME NVM_DIR JAVA_HOME ANDROID_HOME BUN_INSTALL \
    PNPM_HOME DOTNET_ROOT FLUTTER_ROOT )
  local v val entry
  for v in "${vars[@]}"; do
    val="${(P)v}"
    [[ -z "$val" ]] && continue
    local -a entries
    entries=( "${(@s.:.)val}" )
    for entry in "${entries[@]}"; do
      [[ -n "$entry" && "$entry" == /* && ! -d "$entry" ]] && \
        print -r -- "  $v -> missing: $entry"
    done
  done
}

ceas() {
  local action="${1:-run}"
  case "$action" in
    run)
      local issues=0
      {
        print -r -- "=== $(date -Iseconds) ==="
        # PATH problems.
        local -A seen
        local i=0 e
        for e in "${path[@]}"; do
          (( ++i ))
          [[ -n "${seen[$e]:-}" ]] && { print -r -- "  dup PATH #$i: $e"; (( issues++ )); }
          seen[$e]=1
          [[ "$e" != /* ]] && { print -r -- "  relative PATH #$i: $e"; (( issues++ )); }
          [[ "$e" == /* && ! -d "$e" ]] && { print -r -- "  missing PATH #$i: $e"; (( issues++ )); }
        done
        _ceas_dir_vars
        (( issues )) || print -r -- "  (no PATH issues)"
      } >> "$CEAS_FILE"
      print -P "%F{cyan}[ceas]%f audit appended to $CEAS_FILE"
      ;;
    show)
      local n="${2:-5}"
      [[ -f "$CEAS_FILE" ]] && tail -"$n" "$CEAS_FILE" || print "No digest yet. Run: ceas run"
      ;;
    path) print "$CEAS_FILE" ;;
    install)
      cat <<'EOF'
Suggested systemd --user timer (install manually if wanted):

~/.config/systemd/user/env-audit.service:
  [Service]
  Type=oneshot
  ExecStart=/usr/bin/zsh -ic 'source ~/.zsh/env-audit-schedule.zsh && ceas run'

~/.config/systemd/user/env-audit.timer:
  [Timer]
  OnCalendar=weekly
  Persistent=true
  [Install]
  WantedBy=timers.target

Then: systemctl --user daemon-reload && systemctl --user enable --now env-audit.timer
EOF
      ;;
    *)
      print "Usage: ceas run | show [n] | path | install"
      return 2
      ;;
  esac
}
