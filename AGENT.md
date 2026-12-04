# Agent Instructions

<!-- CYBERCORE HANDOFF START -->
## CyberCore Zsh Extensions — Agent Handoff

### Project purpose

This repository contains independently usable CyberCore Zsh extensions.

Core principles:
- Extensions must remain independently usable.
- Shared dependencies must not become unnecessary hard dependencies.
- Commands and consequential actions require explicit user approval.
- Reusable functionality belongs in shared abstractions only when justified.
- Preserve existing naming, configuration, compatibility, and documentation conventions.
- Do not silently execute commands on the user's behalf.

### Repository structure

- `extensions/` — individual extension implementations.
- `tests/` — shared tests and test infrastructure.
- `cybercore-zsh.plugin.zsh` — loader: sources the runtime and loads the IDs in `CZE_ENABLED`.
- `lib/cze-core.zsh` — API v1 runtime (extension discovery, lifecycle, registries).
- `lib/cze-cli.zsh` — the `cze` command (`list`, `status`, `load`, `unload`, `doctor`, `help`).
- `tests/api-v1/` — API v1 test runners, fixtures, and regression coverage.
- `tests/loader/` — loader and `cze` CLI tests, run in hermetic `zsh` instances.
- `tests/migrated/` — tests for extensions migrated to API v1, through the real loader.
- `docs/` — project documentation, where present.

Inspect the current tree before assuming paths or introducing new subsystems.

### Extension development rules

1. Inspect the target extension and neighboring implementations before editing.
2. Keep extension-specific behavior inside its extension.
3. Avoid unnecessary dependencies between extensions.
4. Use established manifest and dependency mechanisms.
5. Preserve public commands and configuration conventions unless explicitly changing them.
6. Require approval before executing commands or consequential actions.
7. Never expose credentials in logs, diagnostics, fixtures, or committed configuration.
8. Update relevant tests and documentation when behavior changes.
9. Avoid unrelated formatting, migrations, or cleanup.
10. Inspect `git status` and diffs before staging or committing.
11. Never discard or overwrite existing user work without authorization.

### API v1 implementation

The API v1 runtime lives in `lib/cze-core.zsh`. Discovery scans `CZE_PATH`, a colon-separated list of extension roots; the first root that provides an ID wins, and missing or empty entries are skipped. Registered commands are installed as shim functions; a name that is already a function, alias, builtin or reserved word is refused, while programs on `$PATH` may be wrapped. `cze_register_widget <widget> <function>` registers a zle widget: a new name is created, an existing widget (e.g. `accept-line`) is wrapped. The widget runs a core trampoline (`_cze_widget_<n>__<widget>`) that sets `local CZE_PREVIOUS_WIDGET` to a saved copy of what it wrapped (empty for a new widget) and calls the extension's function, which passes the line on with `zle "$CZE_PREVIOUS_WIDGET" -- "$@"`. One extension owns a widget at a time. Unloading restores the saved widget exactly when the trampoline is still the top of the chain; if another plugin (e.g. zsh-autosuggestions) wrapped it again, the trampoline is left as a pass-through to the saved widget and `cze status <id>` reports it. Tests drive a real line editor through `zsh/zpty` (`tests/loader/run.zsh` section 9).

`cybercore-zsh.plugin.zsh` sets `CZE_PATH` to `<repo>/extensions` when it is unset, discovers extensions and loads only the IDs listed in `CZE_ENABLED` (array or space-separated string). A missing or failing ID prints `cze: <id>: <reason>` to stderr and the rest still load; sourcing it again is a no-op. `lib/cze-cli.zsh` provides `cze`; it keeps the last error per ID in `CZE_LAST_ERROR`, and `cze doctor` is read-only. Migrated so far: `zsh-note-pad` and `zsh-notify-on-long` (Phase 4 pilot), then command-only batch 1: `zsh-alias-doctor`, `zsh-command-summarizer`, `zsh-commit-helper`, `zsh-commit-message-ai`, `zsh-conflict-resolver`, `zsh-context-aware`, `zsh-doc-lookup`, `zsh-edit-last`; batch 2: `zsh-env-audit-schedule`, `zsh-env-switch`, `zsh-file-preview`, `zsh-history-scrub`, `zsh-intent-bridge`, `zsh-log-summarizer`, `zsh-man-pages`, `zsh-memory-lane`; batch 3: `zsh-pipeline-explainer`, `zsh-pr-helper`, `zsh-process-peek`, `zsh-release-checklist`, `zsh-safe-delete`, `zsh-session-continuity`, `zsh-smart-alias`, `zsh-snippet-expander` (two commands, `csnip` and `csnipx`); batch 4: `zsh-time-trip`, `zsh-tldr`, `zsh-tmp-watcher`, `zsh-watch-output`, `zsh-weather`, `zsh-worktree-helper` (its cleanup also removes `_gwt_resolve`, which `gwt` defines when it runs), `zsh-ssh-context`, `zsh-stash-manager`. All command-only extensions are migrated. Hook batch 1: `zsh-command-auditor`, `zsh-confirm-danger` (no command; its guard is `_ccd_hook`), `zsh-git-sentinel`, `zsh-workflow-guardian`, `zsh-job-remind`, `zsh-shellcheck-on-save`; hook batch 2: `zsh-dir-jump`, `zsh-env-audit`, `zsh-glob-guard` (off switch `ZGG_DISABLE`), `zsh-multi-cd`, `zsh-path-hygiene`. A hook entrypoint sources the standalone file, removes the exact hooks it just added (`add-zsh-hook -d`), and on activate registers namespaced wrappers (`cze_<id>__preexec`, `cze_<id>__precmd`) that pass `"$@"` and the return status through; when the file has its own off switch (`CCD_DISABLE`, `CJR_DISABLE`, `CSLINT_DISABLE`, `ZGG_DISABLE`) activation adds no hooks while it is set. Hook migrations are tested table-driven in `HOOKED`. `zsh-confirm-danger` gates Enter with an `accept-line` widget instead of a preexec hook (a preexec hook cannot stop a command): the standalone file installs `_ccd_accept_line` (wrapping any existing user accept-line, given back by `_ccd_uninstall_widget`); the entrypoint calls `_ccd_uninstall_widget` and registers it with `cze_register_widget`. Inside zle it asks with `read -q` before `zle -I`, because `zle -I` puts the terminal back in line mode. Its zpty tests are `tests/migrated/run.zsh` section 11; zpty commands there use `exec` so the forked script does not run its EXIT trap (which removes `$TMP`). Through the loader, errors that zsh itself prints inside a command name the namespaced function (`cze_<id>__<cmd>:...`), so keep such errors out of COMMAND_ONLY comparisons. Command-only migrations are tested table-driven in `tests/migrated/run.zsh` (`COMMAND_ONLY`): add a row per extension. Each keeps its standalone file unchanged and adds `extension.conf` plus a thin `extension.zsh` entrypoint that sources the standalone file, moves its command under the extension namespace, and registers commands and hooks through the API. The entrypoint refuses to load if the standalone file was already sourced directly. No extension depends on another yet.

Important files:

- `cybercore-zsh.plugin.zsh`
- `lib/cze-core.zsh`
- `lib/cze-cli.zsh`
- `tests/api-v1/run.zsh`
- `tests/api-v1/regressions.zsh`
- `tests/api-v1/fixtures/`
- `tests/loader/run.zsh`
- `tests/migrated/run.zsh`

Lifecycle coverage includes:

- Manifest parsing and validation.
- Extension discovery.
- Dependency loading and cycle detection.
- Initialization and activation failures.
- Registration rollback.
- Cleanup and error reporting.
- Command ownership and unregistration.
- Command shims, name collisions and `$PATH` wrapping.
- Loader opt-in via `CZE_ENABLED` and every `cze` subcommand.
- Deactivation dependency guards.
- Shared dependency activation and retention.
- Isolation of healthy extensions when a dependent fails.
- Rescanning while extensions are active.
- Repeated load/deactivate cycles.
- Restoration of `CZE_CURRENT`.
- Removal of an extension's lifecycle functions (`initialize`, `activate`, `deactivate`, `cleanup`) once it is inactive or failed; they are kept when its deactivate hook fails and it stays active.

The shared-dependency rollback regression verifies that a failing dependent loses only its own registrations. The shared dependency and healthy dependents remain operational.

When modifying lifecycle behavior, test both the failing extension and unaffected extensions.

### Last verified repository state

Last reported synchronized state:

- Branch: `main`
- HEAD: `1e4bd66`
- Commit: `test(api-v1): cover shared dependency rollback isolation`
- Remote: `origin/main`
- Last reported working tree: clean and synchronized.

Previously recorded API v1 regression result: **164 passed, 0 failed**.

The latest comprehensive validation, commit, and push script completed successfully. It ran the API v1 runners, discovered and ran extension test runners matching its conventional filename list, performed configured syntax checks, checked the diff, pushed, fetched, and verified synchronization.

Do not invent test counts for that comprehensive run: its individual logs were not included in the handoff.

Historical checks:
- API v1 prototype: 18 passed, 0 failed.
- Earlier API v1 regression suite: 151 passed, 0 failed.
- Expanded API v1 regression suite: 164 passed, 0 failed.
- After Phase 3 (loader + `cze`): run.zsh 18/0, regressions.zsh 206/0, loader 58/0. CI workflow `API v1` runs all three on zsh 5.8 and 5.9.
- After Phase 4 (pilot migration): migrated 32/0, loader 58/0, run.zsh 18/0, regressions.zsh 206/0; CI runs all four.
- After command-only batch 1: migrated 75/0, loader 58/0, run.zsh 18/0, regressions.zsh 206/0.
- After lifecycle-function cleanup: regressions.zsh 219/0, migrated 86/0 (unload may leave only `add-zsh-hook`).
- After the option-leak fixes (#13, #14) and command-only batch 2: loader 62/0, run.zsh 18/0, regressions.zsh 219/0, migrated 131/0. The core and extensions must never change the user's shell options; use `setopt localoptions ...` inside functions.
- After command-only batch 3: loader 62/0, run.zsh 18/0, regressions.zsh 219/0, migrated 174/0.
- After command-only batch 4: loader 62/0, run.zsh 18/0, regressions.zsh 219/0, migrated 215/0.
- After hook batch 1: loader 62/0, run.zsh 18/0, regressions.zsh 219/0, migrated 256/0.
- After the confirm-danger/job-remind fixes and widget support: loader 70/0, run.zsh 18/0, regressions.zsh 252/0, migrated 268/0.
- After the confirm-danger accept-line gate: loader 70/0, run.zsh 18/0, regressions.zsh 252/0, migrated 294/0.
- After hook batch 2: loader 70/0, run.zsh 18/0, regressions.zsh 252/0, migrated 325/0.
- After the dir-jump visit-recording fix: loader 70/0, run.zsh 18/0, regressions.zsh 252/0, migrated 329/0.
- After the env-audit directory-variable fix: loader 70/0, run.zsh 18/0, regressions.zsh 252/0, migrated 333/0.
- Previous syntax sweep: 44 scripts passed.
- `git diff --check`: passed.

These are historical results. Rerun relevant tests after making changes.

### Validation workflow

For API v1 changes, run:

```zsh
zsh -n cybercore-zsh.plugin.zsh lib/*.zsh tests/api-v1/*.zsh tests/loader/*.zsh tests/migrated/*.zsh extensions/*/extension.zsh
zsh tests/api-v1/run.zsh
zsh tests/api-v1/regressions.zsh
zsh tests/loader/run.zsh
zsh tests/migrated/run.zsh
git diff --check
```

For broader changes, inspect and run the affected extensions' test runners and syntax checks.

Previously used conventional runner names include:

- `run.zsh`
- `run.sh`
- `test.zsh`
- `test.sh`
- `syntax.sh`
- `regressions.zsh`

This list is not guaranteed to cover every custom runner.

Before finishing:
1. Report exactly which tests were run.
2. Report actual pass/fail counts.
3. Run `git diff --check`.
4. Review the complete diff.
5. Report working-tree state.
6. Do not commit or push unless explicitly requested.

### Working style

- Prefer small, focused, tested changes.
- Read existing implementations before replacing them.
- Preserve compatibility.
- Never fabricate test results or repository state.
- Avoid destructive operations without explicit permission.
- Provide complete, copy-pasteable Zsh commands.
- Keep terminal sessions open.
- Verify changes with reproducible output.
- Investigate unclear behavior instead of guessing.

### Immediate next-agent instructions

Start with:

```zsh
git status --short --branch
git log -1 --oneline --decorate
```

Confirm the repository and branch. If HEAD differs from `1e4bd66`, inspect intervening commits and treat the current checkout as authoritative.

Do not repeat completed work unnecessarily. Identify the current task, inspect the relevant implementation and tests, make the smallest justified change, and validate it.
<!-- CYBERCORE HANDOFF END -->
