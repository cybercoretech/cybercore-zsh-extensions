#!/usr/bin/env bash
set -euo pipefail
command -v zsh >/dev/null || { echo "zsh required" >&2; exit 77; }
zsh -n "$(dirname "$0")/../command-summarizer.zsh"
zsh -n "$(dirname "$0")/../extension.zsh"
echo "Syntax OK: zsh-command-summarizer"
