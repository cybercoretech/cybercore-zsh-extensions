#!/usr/bin/env zsh
#
# zsh-process-peek — see what processes and ports belong to your work.
#
# Read-only inspection helpers built on ss/lsof/fuser. Nothing is killed
# or signalled — this extension only reports.
#
# Commands:
#   cpp                 Summary: listeners + processes rooted in $PWD
#   cpp ports [filter]  Listening TCP/UDP sockets (optionally grep filter)
#   cpp who <port>      What process listens on a port (TCP or UDP)
#   cpp here            Processes whose cwd is inside $PWD
#   cpp name <pattern>  Processes matching a name/cmdline pattern
#   cpp tree [pid]      Parent/child view (default: self)
#
# Notes: requires ss(8) for ports/who, lsof or fuser for `here`.
# All degrade gracefully with a clear message when a tool is missing.

_cpp_have() { (( $+commands[$1] )); }

_cpp_ports() {
  local filter="${1:-}"
  if _cpp_have ss; then
    ss -tlnup 2>/dev/null | { [[ -n "$filter" ]] && grep -i -- "$filter" || cat; }
  elif _cpp_have netstat; then
    netstat -tlnup 2>/dev/null | { [[ -n "$filter" ]] && grep -i -- "$filter" || cat; }
  else
    print -u2 "cpp: neither ss nor netstat found."
    return 1
  fi
}

_cpp_who() {
  local port="$1"
  [[ "$port" == <-> ]] || { print "Usage: cpp who <port>"; return 2; }
  # ss shows process info only with sufficient privileges; still try.
  if _cpp_have ss; then
    ss -tlnup "sport = :$port" 2>/dev/null
    ss -tlnup "dport = :$port" 2>/dev/null | tail -n +2
    ss -ulnp "sport = :$port" 2>/dev/null
    return 0
  fi
  if _cpp_have lsof; then
    lsof -nP -iTCP:"$port" -sTCP:LISTEN 2>/dev/null
    lsof -nP -iUDP:"$port" 2>/dev/null
    return 0
  fi
  print -u2 "cpp: need ss or lsof."
  return 1
}

_cpp_here() {
  # Processes whose cwd resolves inside $PWD. /proc scan first — fast and
  # dependency-free; lsof as fallback for non-Linux.
  if [[ -d /proc ]]; then
    local pid cwd
    for pid in /proc/[0-9]*/cwd; do
      cwd="$(readlink "$pid" 2>/dev/null)" || continue
      [[ "$cwd" == "$PWD" || "$cwd" == "$PWD"/* ]] || continue
      print -r -- "${pid:h:t}  ${cwd#$PWD}  $(tr '\0' ' ' < "${pid:h}/cmdline" 2>/dev/null)"
    done
    return 0
  fi
  if _cpp_have lsof; then
    lsof -nP -a -d cwd 2>/dev/null | awk -v p="$PWD" 'index($NF, p) == 1'
    return 0
  fi
  print -u2 "cpp: need /proc or lsof."
  return 1
}

_cpp_name() {
  local pat="$1"
  [[ -n "$pat" ]] || { print "Usage: cpp name <pattern>"; return 2; }
  if _cpp_have pgrep; then
    pgrep -af -- "$pat" 2>/dev/null || print "No matches."
  else
    ps -eo pid,ppid,etime,cmd | grep -i -- "$pat" | grep -v grep
  fi
}

_cpp_tree() {
  local pid="${1:-$$}"
  if _cpp_have pstree; then
    pstree -pal "$pid" 2>/dev/null || print "No such pid or pstree missing."
  else
    ps -eo pid,ppid,etime,cmd | awk -v p="$pid" '$1==p || $2==p'
  fi
}

cpp() {
  local action="${1:-summary}"; shift || true
  case "$action" in
    ports) _cpp_ports "$1" ;;
    who) _cpp_who "$1" ;;
    here) _cpp_here ;;
    name) _cpp_name "$1" ;;
    tree) _cpp_tree "$1" ;;
    summary|"")
      print -P "%F{cyan}[cpp]%f $PWD"
      print ""
      print -P "%F{blue}Listening sockets:%f"
      _cpp_ports | head -20
      print ""
      print -P "%F{blue}Processes in this directory:%f"
      _cpp_here | head -20
      ;;
    *)
      print "Usage: cpp [summary] | ports [filter] | who <port> | here | name <pattern> | tree [pid]"
      return 2
      ;;
  esac
}
