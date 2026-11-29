window.EXTENSIONS = [
 {
  "dir": "zsh-alias-doctor",
  "title": "zsh-alias-doctor",
  "desc": "Audit your aliases and functions: broken targets, missing commands, and function/command shadows.",
  "category": "context and productivity",
  "file": "alias-doctor.zsh",
  "cmds": [
   "cad"
  ]
 },
 {
  "dir": "zsh-command-auditor",
  "title": "zsh-command-auditor",
  "desc": "Records command text, timestamp, working directory, and exit status in a local daily log. Logs may contain secrets.",
  "category": "workflow and safety",
  "file": "command-auditor.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-command-summarizer",
  "title": "zsh-command-summarizer",
  "desc": "Turns a session's command history into a changelog-style markdown digest — command counts by verb, directories touched, exit-code failures, and notable commands. Paste-ready for commits, standups, or handoffs. Determinis",
  "category": "context and productivity",
  "file": "command-summarizer.zsh",
  "cmds": [
   "csum"
  ]
 },
 {
  "dir": "zsh-commit-helper",
  "title": "zsh-commit-helper",
  "desc": "Review staged changes and draft a conventional-commit message — heuristics only, no LLM.",
  "category": "git and release",
  "file": "commit-helper.zsh",
  "cmds": [
   "cch"
  ]
 },
 {
  "dir": "zsh-commit-message-ai",
  "title": "zsh-commit-message-ai",
  "desc": "Generate a commit message from your staged diff — via an LLM if `OPENAI_API_KEY`/`OPENROUTER_API_KEY` is set, or a heuristic fallback otherwise.",
  "category": "git and release",
  "file": "commit-message-ai.zsh",
  "cmds": [
   "ccmsg"
  ]
 },
 {
  "dir": "zsh-confirm-danger",
  "title": "zsh-confirm-danger",
  "desc": "Hard interactive gate for dangerous command patterns — stronger than `zsh-workflow-guardian`'s warning: matched commands block until you confirm.",
  "category": "workflow and safety",
  "file": "confirm-danger.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-conflict-resolver",
  "title": "zsh-conflict-resolver",
  "desc": "Detect git merge/rebase conflict markers and walk you through each conflicted file.",
  "category": "git and release",
  "file": "conflict-resolver.zsh",
  "cmds": [
   "ccr"
  ]
 },
 {
  "dir": "zsh-context-aware",
  "title": "zsh-context-aware",
  "desc": "Detects local project manifests, Git context, virtual environments, container files, and installed developer tools.",
  "category": "context and productivity",
  "file": "context-aware.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-dir-jump",
  "title": "zsh-dir-jump",
  "desc": "Named directory bookmarks with frecency ranking. Marks persist across sessions in a plain-text file under XDG data.",
  "category": "context and productivity",
  "file": "dir-jump.zsh",
  "cmds": [
   "cdj"
  ]
 },
 {
  "dir": "zsh-doc-lookup",
  "title": "zsh-doc-lookup",
  "desc": "Find docs for a command: man page → whatis → tldr page → local README mentions.",
  "category": "context and productivity",
  "file": "doc-lookup.zsh",
  "cmds": [
   "cdoc"
  ]
 },
 {
  "dir": "zsh-edit-last",
  "title": "zsh-edit-last",
  "desc": "Edit your last command in `$EDITOR` and re-run it on save.",
  "category": "context and productivity",
  "file": "edit-last.zsh",
  "cmds": [
   "cel"
  ]
 },
 {
  "dir": "zsh-env-audit",
  "title": "zsh-env-audit",
  "desc": "Health-checks your shell environment: PATH entries that are missing, duplicated, relative, or not searchable — plus directory-valued variables (`VIRTUAL_ENV`, `CONDA_PREFIX`, `MANPATH`, `JAVA_HOME`, …) pointing at paths ",
  "category": "context and productivity",
  "file": "env-audit.zsh",
  "cmds": [
   "cea"
  ]
 },
 {
  "dir": "zsh-env-audit-schedule",
  "title": "zsh-env-audit-schedule",
  "desc": "Periodic environment audit digest — appends dated PATH/directory-var findings to a log so environment rot is visible over time.",
  "category": "session continuity",
  "file": "env-audit-schedule.zsh",
  "cmds": [
   "ceas"
  ]
 },
 {
  "dir": "zsh-env-switch",
  "title": "zsh-env-switch",
  "desc": "Named environment variable profiles: save your exported environment under a name, switch between profiles, and diff them against the live environment. Complements `zsh-context-aware`, which detects environments — this on",
  "category": "context and productivity",
  "file": "env-switch.zsh",
  "cmds": [
   "cenv"
  ]
 },
 {
  "dir": "zsh-explain-autofix",
  "title": "️ zsh-explain-autofix",
  "desc": " Alt+E error diagnostic & auto-fix injector for zsh",
  "category": "ai-assisted shell workflows",
  "file": "explain-autofix.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-file-preview",
  "title": "zsh-file-preview",
  "desc": "Fuzzy file picker with preview that opens the selection in your editor. Uses `fzf` with a live preview pane when available; falls back to zsh's built-in `select` menu otherwise.",
  "category": "context and productivity",
  "file": "file-preview.zsh",
  "cmds": [
   "zfp"
  ]
 },
 {
  "dir": "zsh-ghost-ai",
  "title": " zsh-ghost-ai",
  "desc": "Inline AI ghost text for zsh: as you type a command, a completion appears in",
  "category": "ai-assisted shell workflows",
  "file": "zsh-ghost-ai.plugin.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-git-sentinel",
  "title": "zsh-git-sentinel",
  "desc": "Read-only Git status assistant for working-tree changes, untracked files, branches, upstreams, and ahead/behind counts. It never mutates repository state.",
  "category": "workflow and safety",
  "file": "git-sentinel.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-glob-guard",
  "title": "zsh-glob-guard",
  "desc": "Warns before destructive commands whose glob arguments expand to a large number of files. A `preexec` hook — it prints a warning and lets you decide; it never blocks or modifies anything.",
  "category": "context and productivity",
  "file": "glob-guard.zsh",
  "cmds": [
   "zgg"
  ]
 },
 {
  "dir": "zsh-history-scrub",
  "title": "zsh-history-scrub",
  "desc": "Find accidentally-pasted secrets in shell history and audit logs, then redact them.",
  "category": "workflow and safety",
  "file": "history-scrub.zsh",
  "cmds": [
   "chs"
  ]
 },
 {
  "dir": "zsh-intent-bridge",
  "title": "zsh-intent-bridge",
  "desc": "Maps a few plain-language filesystem requests to visible command proposals. This starter implementation uses local templates and never executes them.",
  "category": "context and productivity",
  "file": "intent-bridge.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-job-remind",
  "title": "zsh-job-remind",
  "desc": "Warns about still-running background jobs when you `cd` or exit the shell, so dev servers don't get orphaned silently.",
  "category": "async and jobs",
  "file": "job-remind.zsh",
  "cmds": [
   "cjr"
  ]
 },
 {
  "dir": "zsh-log-summarizer",
  "title": "zsh-log-summarizer",
  "desc": "Tail a log file and get a deduplicated error digest: unique error lines, counts, and first/last timestamps.",
  "category": "ai-assisted shell workflows",
  "file": "log-summarizer.zsh",
  "cmds": [
   "cls"
  ]
 },
 {
  "dir": "zsh-man-pages",
  "title": "zsh-man-pages",
  "desc": "Man-page fallback chain: `man` → `tldr` → `--help` → `whatis`, under a `cman` command that never shadows real `man`.",
  "category": "context and productivity",
  "file": "man-pages.zsh",
  "cmds": [
   "cman"
  ]
 },
 {
  "dir": "zsh-memory-lane",
  "title": "zsh-memory-lane",
  "desc": "Searches local Zsh history, narrows recall by project path, and stores named text recipes. Recipe display never executes commands.",
  "category": "context and productivity",
  "file": "memory-lane.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-multi-cd",
  "title": "zsh-multi-cd",
  "desc": "Directory stack for quick navigation — every `cd` automatically pushes the previous directory onto a deduplicated stack.",
  "category": "context and productivity",
  "file": "multi-cd.zsh",
  "cmds": [
   "mcd"
  ]
 },
 {
  "dir": "zsh-note-pad",
  "title": "zsh-note-pad",
  "desc": "Freeform per-project scratchpad — timestamped notes keyed by git root (or cwd outside repos). Lighter than `zsh-session-continuity`.",
  "category": "session continuity",
  "file": "note-pad.zsh",
  "cmds": [
   "cnote"
  ]
 },
 {
  "dir": "zsh-notify-on-long",
  "title": "zsh-notify-on-long",
  "desc": "Desktop/terminal notification when a foreground command runs longer than N seconds.",
  "category": "async and jobs",
  "file": "notify-on-long.zsh",
  "cmds": [
   "cnl"
  ]
 },
 {
  "dir": "zsh-path-hygiene",
  "title": "zsh-path-hygiene",
  "desc": "Audits `PATH` for missing, duplicate, relative, and non-searchable entries, flags user directories that sit before system dirs (potential tool shadowing), and prints a cleaned `PATH` you can `eval` yourself. It never mod",
  "category": "context and productivity",
  "file": "path-hygiene.zsh",
  "cmds": [
   "cph"
  ]
 },
 {
  "dir": "zsh-pipeline-explainer",
  "title": "zsh-pipeline-explainer",
  "desc": "Explains what a shell pipeline does, stage by stage, before you run it. Complements `zsh-intent-bridge` (goal → command) and `zsh-explain-autofix` (error → fix): this one reviews a command you already typed.",
  "category": "context and productivity",
  "file": "pipeline-explainer.zsh",
  "cmds": [
   "cpe"
  ]
 },
 {
  "dir": "zsh-pr-helper",
  "title": "zsh-pr-helper",
  "desc": "Drafts a pull request title and body from the current branch's diff. Read-only — prints markdown for you to review and paste. Complements `zsh-git-sentinel` (state diagnostics) by producing the artifact itself.",
  "category": "git and release",
  "file": "pr-helper.zsh",
  "cmds": [
   "cpr"
  ]
 },
 {
  "dir": "zsh-process-peek",
  "title": "zsh-process-peek",
  "desc": "Read-only visibility into the processes and ports tied to your current work: listeners, port owners, processes rooted in `$PWD`, and name lookups. Nothing is killed or signalled.",
  "category": "context and productivity",
  "file": "process-peek.zsh",
  "cmds": [
   "cpp"
  ]
 },
 {
  "dir": "zsh-release-checklist",
  "title": "zsh-release-checklist",
  "desc": "Pre-release gate report for the current repo: working-tree state, upstream sync, distance from the base branch, a merge-conflict preview, and tag context. Run it before tagging or opening a release PR.",
  "category": "git and release",
  "file": "release-checklist.zsh",
  "cmds": [
   "crc"
  ]
 },
 {
  "dir": "zsh-safe-delete",
  "title": "zsh-safe-delete",
  "desc": "Moves files to a timestamped trash directory instead of deleting them permanently, with restore support. Complements `zsh-workflow-guardian`, which warns about destructive commands — this extension makes them recoverable",
  "category": "workflow and safety",
  "file": "safe-delete.zsh",
  "cmds": [
   "zsd"
  ]
 },
 {
  "dir": "zsh-session-continuity",
  "title": "zsh-session-continuity",
  "desc": "Stores project-scoped objectives, progress notes, decisions, and next steps in local Markdown handoff files.",
  "category": "session continuity",
  "file": "session-continuity.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-shellcheck-on-save",
  "title": "zsh-shellcheck-on-save",
  "desc": "Run `shellcheck` on shell files after you write to them from the command line — reports only, never modifies.",
  "category": "context and productivity",
  "file": "shellcheck-on-save.zsh",
  "cmds": [
   "cssh-status",
   "cssh"
  ]
 },
 {
  "dir": "zsh-smart-alias",
  "title": "zsh-smart-alias",
  "desc": "Mines your command history for repeatedly-typed long commands and suggests aliases for them. Suggestions are printed for review — nothing is installed automatically.",
  "category": "context and productivity",
  "file": "smart-alias.zsh",
  "cmds": [
   "cali"
  ]
 },
 {
  "dir": "zsh-snippet-expander",
  "title": "zsh-snippet-expander",
  "desc": "Named command snippets you trigger on demand with `csnipx` — store a trigger → command mapping, run it with args.",
  "category": "context and productivity",
  "file": "snippet-expander.zsh",
  "cmds": [
   "csnip",
   "csnipx"
  ]
 },
 {
  "dir": "zsh-ssh-context",
  "title": "zsh-ssh-context",
  "desc": "Per-host notes and quick-connect for SSH. Store what you need to remember about each host — \"prod runs k8s\", \"bastion jumps to the db\" — and look it up before connecting.",
  "category": "context and productivity",
  "file": "ssh-context.zsh",
  "cmds": [
   "cssh"
  ]
 },
 {
  "dir": "zsh-stash-manager",
  "title": "zsh-stash-manager",
  "desc": "Named git stashes — `git stash` has no names; this adds them via stash message conventions.",
  "category": "git and release",
  "file": "stash-manager.zsh",
  "cmds": [
   "cstash"
  ]
 },
 {
  "dir": "zsh-time-trip",
  "title": "zsh-time-trip",
  "desc": "History search that shows *when* commands ran — `fc -li` with timestamps.",
  "category": "context and productivity",
  "file": "time-trip.zsh",
  "cmds": [
   "ctrip"
  ]
 },
 {
  "dir": "zsh-tldr",
  "title": "zsh-tldr",
  "desc": "Instant command cheatsheets — a built-in `tldr`-style page set plus support for custom pages. No network needed.",
  "category": "context and productivity",
  "file": "tldr.zsh",
  "cmds": [
   "ctldr"
  ]
 },
 {
  "dir": "zsh-tmp-watcher",
  "title": "zsh-tmp-watcher",
  "desc": "Find stale files in temp/cache/build dirs with size totals — read-only candidates for cleanup.",
  "category": "context and productivity",
  "file": "tmp-watcher.zsh",
  "cmds": [
   "ctw"
  ]
 },
 {
  "dir": "zsh-watch-output",
  "title": "zsh-watch-output",
  "desc": "Re-run a command when watched files change — a lightweight `entr`/`watchexec` for the shell.",
  "category": "async and jobs",
  "file": "watch-output.zsh",
  "cmds": [
   "cwatch"
  ]
 },
 {
  "dir": "zsh-weather",
  "title": "zsh-weather",
  "desc": "Quick weather lookup via wttr.in — no API key, GET-only.",
  "category": "context and productivity",
  "file": "weather.zsh",
  "cmds": [
   "cwx"
  ]
 },
 {
  "dir": "zsh-workflow-guardian",
  "title": "zsh-workflow-guardian",
  "desc": "Tracks a task and last command, recognizes Git projects, warns on selected risky command patterns, and suggests manual checkpoints. It never runs or blocks commands.",
  "category": "workflow and safety",
  "file": "workflow-guardian.zsh",
  "cmds": []
 },
 {
  "dir": "zsh-worktree-helper",
  "title": "zsh-worktree-helper",
  "desc": "Safe `git worktree` management with sensible defaults: worktrees are created as siblings of the repo, branches are made from a chosen base, and removal delegates to `git worktree remove` (which refuses dirty trees).",
  "category": "git and release",
  "file": "worktree-helper.zsh",
  "cmds": [
   "gwt"
  ]
 }
];
