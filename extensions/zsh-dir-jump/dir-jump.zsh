#!/usr/bin/env zsh
#
# zsh-dir-jump — named directory bookmarks with frecent switching.
#
# Marks persist in $ZSD... (see ZDJ_DIR) as plain text: name<TAB>path<TAB>count.
#
# Commands:
#   cdj mark <name> [path]     Bookmark path (default: cwd)
#   cdj <name>                 Jump to a marked directory
#   cdj                        Interactive picker (frecency-ordered)
#   cdj list                   List marks with use counts
#   cdj unmark <name>          Remove a mark
#   cdj bump                   Record a visit for frecency ranking
#
# Configuration:
#   ZDJ_DIR   Marks file dir (default: ${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/dir-jump)

typeset -g ZDJ_DIR="${ZDJ_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/cybercore/dir-jump}"
typeset -g ZDJ_FILE="$ZDJ_DIR/marks"
mkdir -p "$ZDJ_DIR"

_cdj_load() {
  # Prints "name<TAB>path<TAB>count" lines; creates file if missing.
  [[ -f "$ZDJ_FILE" ]] || : > "$ZDJ_FILE"
  cat "$ZDJ_FILE"
}

_cdj_save() {
  # Rewrites the marks file atomically-ish.
  local tmp="$ZDJ_FILE.tmp.$$"
  cat > "$tmp"
  mv -- "$tmp" "$ZDJ_FILE"
}

_cdj_bump_path() {
  # Increment the visit count for a path, creating a mark if needed.
  local target="$1"
  local -a lines out
  lines=("${(@f)$(_cdj_load)}")
  out=()
  local found=0 line name xpath count
  # Collect in `out`, not a pipeline: a pipeline runs the loop in a
  # subshell and found=1 would be lost.
  for line in "${lines[@]}"; do
    [[ -n "$line" ]] || continue
    name="${line%%$'\t'*}"
    local rest="${line#*$'\t'}"
    xpath="${rest%%$'\t'*}"
    count="${rest##*$'\t'}"
    if [[ "$xpath" == "$target" ]]; then
      out+=("$name	$xpath	$(( ${count:-0} + 1 ))")
      found=1
    else
      out+=("$line")
    fi
  done
  (( found )) || out+=("auto	$target	1")
  print -rl -- "${out[@]}" | _cdj_save
}

_cdj_find() {
  # Echo "name<TAB>path" for a given name, or nothing.
  _cdj_load | awk -F '\t' -v n="$1" '$1 == n { print $1 "\t" $2 }'
}

cdj() {
  local action="$1"
  case "$action" in
    mark)
      shift
      local name="$1" xpath="${2:-$PWD}"
      [[ "$name" =~ '^[A-Za-z0-9_.-]+$' ]] || { print "Usage: cdj mark <name> [path]  (name: letters, digits, _ . -)"; return 2; }
      [[ -d "$xpath" ]] || { print -u2 "cdj: not a directory: $xpath"; return 1; }
      # Replace existing mark with same name.
      _cdj_load | awk -F '\t' -v OFS='\t' -v n="$name" -v p="$xpath" '$1 != n { print } END { print n, p, 0 }' > "$ZDJ_FILE.tmp.$$"
      mv -- "$ZDJ_FILE.tmp.$$" "$ZDJ_FILE"
      print -r -- "Marked '$name' -> $xpath"
      ;;
    unmark)
      [[ -n "$2" ]] || { print "Usage: cdj unmark <name>"; return 2; }
      _cdj_load | awk -F '\t' -v OFS='\t' -v n="$2" '$1 != n' > "$ZDJ_FILE.tmp.$$"
      mv -- "$ZDJ_FILE.tmp.$$" "$ZDJ_FILE"
      print "Unmarked '$2'."
      ;;
    list)
      _cdj_load | awk -F '\t' '{ printf "%-20s %6d  %s\n", $1, $3, $2 }'
      ;;
    bump)
      _cdj_bump_path "$PWD"
      ;;
    ""|--pick)
      local -a entries
      entries=("${(@f)$(_cdj_load | awk -F '\t' '{ print $3 "\t" $1 "\t" $2 }' | sort -rn | cut -f2-)}")
      (( ${#entries} )) || { print "No marks. Use: cdj mark <name>"; return 1; }
      local pick
      if (( ${#entries} == 1 )); then
        pick="${entries[1]}"
      else
        print -r -- "${(@)entries}" | nl -w2 -s') ' >&2
        print -n "Pick [1-${#entries}]: " >&2
        read -r n </dev/tty
        pick="${entries[$n]}"
      fi
      local dest="${pick##*$'\t'}"
      [[ -d "$dest" ]] && cd -- "$dest" && { _cdj_bump_path "$dest"; print -P "%F{cyan}[cdj]%f $PWD" }
      ;;
    *)
      # Treat as a mark name lookup.
      local hit="$(_cdj_find "$action")"
      if [[ -n "$hit" ]]; then
        local dest="${hit##*$'\t'}"
        [[ -d "$dest" ]] && cd -- "$dest" && { _cdj_bump_path "$dest"; print -P "%F{cyan}[cdj]%f $PWD" } || print -u2 "cdj: marked path no longer exists: $dest"
      else
        print "Usage: cdj mark <name> [path] | cdj <name> | cdj | cdj list | cdj unmark <name> | cdj bump"
        return 2
      fi
      ;;
  esac
}

# Auto-record visits to marked dirs for frecency ranking.
_cdj_precmd() {
  [[ -f "$ZDJ_FILE" ]] && _cdj_bump_path "$PWD"
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _cdj_precmd
