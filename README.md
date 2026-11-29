# CyberCore Zsh Extensions


<!-- CYBERCORE-SEVEN-EXTENSIONS -->
## Extensions

### Workflow and safety
- **[zsh-workflow-guardian](extensions/zsh-workflow-guardian/README.md)** — Workflow checkpoints and warnings around potentially destructive commands.
- **[zsh-safe-delete](extensions/zsh-safe-delete/README.md)** — Trash-based `rm`/`mv` replacement with restore.
- **[zsh-confirm-danger](extensions/zsh-confirm-danger/README.md)** — Hard interactive gate for dangerous command patterns.
- **[zsh-history-scrub](extensions/zsh-history-scrub/README.md)** — Find and redact accidentally-pasted secrets in history.
- **[zsh-command-auditor](extensions/zsh-command-auditor/README.md)** — Command and exit-status audit logging.
- **[zsh-git-sentinel](extensions/zsh-git-sentinel/README.md)** — Read-only Git state diagnostics and warnings.

### Context and productivity
- **[zsh-context-aware](extensions/zsh-context-aware/README.md)** — Project, language, environment, and tooling detection.
- **[zsh-dir-jump](extensions/zsh-dir-jump/README.md)** — Named directory bookmarks and frecent directory jumping.
- **[zsh-file-preview](extensions/zsh-file-preview/README.md)** — Fuzzy file picker with preview that opens in your editor.
- **[zsh-pipeline-explainer](extensions/zsh-pipeline-explainer/README.md)** — Stage-by-stage explanation of a pipeline before you run it.
- **[zsh-command-summarizer](extensions/zsh-command-summarizer/README.md)** — Session command history as a paste-ready changelog digest.
- **[zsh-env-switch](extensions/zsh-env-switch/README.md)** — Named environment variable profiles with diff.
- **[zsh-process-peek](extensions/zsh-process-peek/README.md)** — Read-only view of listeners, ports, and processes in your directory.
- **[zsh-env-audit](extensions/zsh-env-audit/README.md)** — PATH and directory-variable health check.
- **[zsh-path-hygiene](extensions/zsh-path-hygiene/README.md)** — PATH audit plus cleaned-PATH suggestion.
- **[zsh-glob-guard](extensions/zsh-glob-guard/README.md)** — Warns when destructive-command globs expand widely.
- **[zsh-ssh-context](extensions/zsh-ssh-context/README.md)** — Per-host SSH notes and quick-connect.
- **[zsh-smart-alias](extensions/zsh-smart-alias/README.md)** — Suggest aliases for repeatedly-typed long commands.
- **[zsh-memory-lane](extensions/zsh-memory-lane/README.md)** — Search command history and save reusable command recipes.
- **[zsh-intent-bridge](extensions/zsh-intent-bridge/README.md)** — Natural-language intent translated into proposed commands for review.
- **[zsh-tldr](extensions/zsh-tldr/README.md)** — Built-in command cheatsheets plus custom pages.
- **[zsh-doc-lookup](extensions/zsh-doc-lookup/README.md)** — Docs fallback chain: man → whatis → tldr → local README.
- **[zsh-man-pages](extensions/zsh-man-pages/README.md)** — `cman`: man → tldr → `--help` fallback chain.
- **[zsh-multi-cd](extensions/zsh-multi-cd/README.md)** — Auto directory stack: `mcd back`, `mcd list`.
- **[zsh-edit-last](extensions/zsh-edit-last/README.md)** — Edit last command in `$EDITOR`, re-run on save.
- **[zsh-snippet-expander](extensions/zsh-snippet-expander/README.md)** — Named command snippets triggered with `csnipx`.
- **[zsh-time-trip](extensions/zsh-time-trip/README.md)** — History search with timestamps.
- **[zsh-tmp-watcher](extensions/zsh-tmp-watcher/README.md)** — Find stale files in temp/cache/build dirs.
- **[zsh-alias-doctor](extensions/zsh-alias-doctor/README.md)** — Audit aliases/functions for broken targets and shadows.
- **[zsh-shellcheck-on-save](extensions/zsh-shellcheck-on-save/README.md)** — Lint shell files after command-line edits.
- **[zsh-weather](extensions/zsh-weather/README.md)** — Quick weather via wttr.in.

### Git and release
- **[zsh-pr-helper](extensions/zsh-pr-helper/README.md)** — Draft PR title/body from the current branch diff.
- **[zsh-worktree-helper](extensions/zsh-worktree-helper/README.md)** — Safe git worktree create/remove/jump.
- **[zsh-release-checklist](extensions/zsh-release-checklist/README.md)** — Pre-release gate report (sync, conflicts, tags).
- **[zsh-commit-helper](extensions/zsh-commit-helper/README.md)** — Staged-change review + conventional-commit suggestion.
- **[zsh-commit-message-ai](extensions/zsh-commit-message-ai/README.md)** — LLM or heuristic commit message from staged diff.
- **[zsh-stash-manager](extensions/zsh-stash-manager/README.md)** — Named git stashes (`cstash save/pop/apply`).
- **[zsh-conflict-resolver](extensions/zsh-conflict-resolver/README.md)** — List and inspect merge conflict markers.

### Async and jobs
- **[zsh-notify-on-long](extensions/zsh-notify-on-long/README.md)** — Notify when a command runs longer than N seconds.
- **[zsh-job-remind](extensions/zsh-job-remind/README.md)** — Remind about running background jobs on cd/exit.
- **[zsh-watch-output](extensions/zsh-watch-output/README.md)** — Re-run a command when watched files change.

### Session continuity
- **[zsh-session-continuity](extensions/zsh-session-continuity/README.md)** — Record objectives, progress, decisions, and handoff notes.
- **[zsh-note-pad](extensions/zsh-note-pad/README.md)** — Freeform per-project scratchpad notes.
- **[zsh-env-audit-schedule](extensions/zsh-env-audit-schedule/README.md)** — Periodic environment audit digest log.

### AI-assisted shell workflows
- **[zsh-explain-autofix](extensions/zsh-explain-autofix/README.md)** — Explain shell errors and help develop corrective commands.
- **[zsh-ghost-ai](extensions/zsh-ghost-ai/README.md)** — AI-assisted Zsh command-line workflow support.
- **[zsh-log-summarizer](extensions/zsh-log-summarizer/README.md)** — Deduplicated error digest for log files.
