#!/usr/bin/env zsh
#
# zsh-file-preview — fuzzy file picker with preview, opens in $EDITOR.
#
# Uses fzf when available (with --preview for real previews); otherwise
# falls back to zsh's built-in `select` menu with a first-lines preview.
#
# Commands:
#   zfp [pattern]        Pick a file under cwd (optionally pre-filtered)
#   zfp -d <dir>         Pick under a different directory
#   zfp edit <file>      Open a file directly in $EDITOR
#
# Configuration:
#   ZFP_EDITOR   Editor command (default: $EDITOR, then vi)
#   ZFP_MAXDEPTH Max find depth (default: 6)
#   ZFP_EXCLUDE  Extra find -path prune patterns, space-separated
#                (default: .git node_modules target dist build .venv)

_zfp_editor() {
  print -r -- "${ZFP_EDITOR:-${EDITOR:-vi}}"
}

_zfp_collect() {
  # Echo relative paths of candidate files under $1 (depth-limited).
  # ZFP_EXCLUDE: space-separated dir names pruned via regex.
  local root="$1" maxdepth="${ZFP_MAXDEPTH:-6}"
  local re="(${(j:|:)${(s: :)ZFP_EXCLUDE:-.git node_modules target dist build .venv}})"
  find "$root" -maxdepth "$maxdepth" -type f \
    | grep -vE "/${re}/" \
    | sed "s|^$root/||"
}

_zfp_preview_text() {
  # Print a short head of a text file for the picker preview pane.
  local f="$1"
  file "$f" 2>/dev/null | grep -q text || { print -P "%F{yellow}(binary or non-text file)%f"; return; }
  head -n 20 -- "$f" 2>/dev/null
}

_zfp_open() {
  local f="$1"
  [[ -f "$f" ]] || { print -u2 "zfp: not a file: $f"; return 1; }
  local ed
  ed="$(_zfp_editor)"
  # shellcheck disable=SC2086
  $=ed -- "$f"
}

zfp() {
  local dir="$PWD" pattern=""
  case "$1" in
    -d) dir="$2"; shift 2 ;;
    edit) shift; _zfp_open "$1"; return ;;
  esac
  pattern="${(j: :)@}"

  if (( $+commands[fzf] )); then
    local -a files
    files=("${(@f)$(_zfp_collect "$dir" | fzf --ansi --height 60% --border \
      --preview 'file --mime-type -b {} 2>/dev/null | grep -q text && head -n 30 -- {} || echo (binary)' \
      ${pattern:+--query="$pattern"})}")
    (( ${#files} )) && [[ -n "${files[1]}" && -f "$dir/${files[1]}" ]] && _zfp_open "$dir/${files[1]}"
    return
  else
    local -a files
    files=("${(@f)$(_zfp_collect "$dir")}")
    (( ${#files} )) || { print "No files found."; return 1; }
    if [[ -n "$pattern" ]]; then
      files=("${(@)$(print -l "${files[@]}" | grep -i -- "$pattern" | grep .)}")
      (( ${#files} )) || { print "No matches for: $pattern"; return 1; }
    fi
    print -r -- "Preview: ${files[1]}"
    _zfp_preview_text "$dir/${files[1]}"
    print -r -- "---"
    local pick
    select pick in "${files[@]}"; do
      [[ -n "$pick" ]] && break
    done
    [[ -n "$pick" && -f "$dir/$pick" ]] && _zfp_open "$dir/$pick"
  fi
}
