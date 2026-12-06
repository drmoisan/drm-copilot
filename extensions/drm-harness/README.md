# drm-harness

`extensions/drm-harness` provides repository automation, customization publishing, and MCP bridge for drm-harness workflows. It exposes two workspace-facing adapter surfaces over the same bundled repo-automation workflows:

- VS Code commands for interactive editor use.
- A stdio MCP server for Codex and other MCP clients.

The bundled workflows continue to execute from extension package resources. They do not copy repo-local scripts into the destination workspace before execution.

## VS Code Commands

The extension continues to contribute these stable command IDs:

- `drmHarnessExtension.helloPython`
- `drmHarnessExtension.helloPowerShell`
- `drmHarnessExtension.collectCommitContext`
- `drmHarnessExtension.collectPrContext`
- `drmHarnessExtension.runCodexNativeConverter`
- `drmHarnessExtension.pushDownCopilotCustomizations`
- `drmHarnessExtension.pushDownCodexAndAgentsCustomizations`
- `drmHarnessExtension.newPotentialBugEntry`
- `drmHarnessExtension.newPotentialEntry`
- `drmHarnessExtension.linkParentChild`
- `drmHarnessExtension.potentialToIssue`
- `drmHarnessExtension.newActiveFeatureFolder`
- `drmHarnessExtension.resolvePolicyAuditTemplateAsset`
- `drmHarnessExtension.resolveExecuteHardLockPrompt`
- `drmHarnessExtension.resolveAtomicPlanPrompt`
- `drmHarnessExtension.listMcpTools`
- `drmHarnessExtension.newClaudeWorktreeSession`
- `drmHarnessExtension.removeSecondaryWorktrees`
- `drmHarnessExtension.resolveAdditiveIndexConflicts`

`drm-harness: Resolve Additive Index Conflicts` (`drmHarnessExtension.resolveAdditiveIndexConflicts`, issue #1248) resolves purely additive merge conflicts in index files such as `MEMORY.md` and stages each resolved path without committing. It is available from the Command Palette, from the merge-changes group context menu in the Source Control view (`scm/resourceGroup/context`), and from the Source Control title bar (`scm/title`). The two Source Control entries appear only for Git repositories with unmerged paths: the context-menu entry belongs to the Git extension's merge-changes group, and the title-bar entry is shown while the context key `drmHarness.additiveIndexConflictsPresent` is true. The command writes the JSON result to the `drm-harness` output channel and shows a warning when any path was refused.

The interactive VS Code flows keep their current prompts and branch/file pickers, but now delegate through the shared repo-automation service used by the MCP bridge.

## Deprecated command ids

The previous extension contributed its commands under the deprecated prefix `drmCopilotExtension.`. This release keeps those deprecated ids as aliases:

- Each deprecated `drmCopilotExtension.<command>` id runs the matching `drmHarnessExtension.<command>` command with the same arguments, shows a warning that names both ids, and writes a line to the `drm-harness` output channel.
- The aliases are not listed in the Command Palette; keybindings, tasks, and scripts that use the old ids keep working.
- The aliases are removed in the next release. Update keybindings, tasks, and scripts to the `drmHarnessExtension.` ids.
- When the previous extension is already installed when the new extension activates, the aliases are not registered, because the previous extension owns those ids; uninstall it to use the aliases.
- When the previous extension is installed after the new extension activates, its activation fails on its own command ids in that session, because the aliases already hold them; reload the window or uninstall the previous extension.

Settings stored under the old prefix are copied once to the matching `drmHarnessExtension.` settings at the user and workspace level. Folder-level values in a multi-root workspace are reported in the output channel and are not copied.

## New Claude Worktree Session

Use the `drm-harness: New Claude Worktree Session` command (command ID: `drmHarnessExtension.newClaudeWorktreeSession`) from the Command Palette to open an integrated PowerShell terminal that creates a new git worktree, navigates into it, optionally installs and activates the poetry environment when the workspace declares poetry, and then starts an interactive `claude` session. The command prompts for an optional objective to pass to `claude` as the initial prompt.

How the session is delivered:

- The setup steps and the `claude` launch run as one PowerShell script that is passed to the shell at process start through `-NoLogo -NoExit -EncodedCommand <base64>`. Nothing is typed into the terminal input stream, so the session does not depend on shell start-up timing and behaves the same in a local Windows terminal and in a Linux dev container.
- The terminal is created with `hideFromUser` and then shown immediately. A hidden-at-creation terminal is skipped by the Python extension's automatic environment activation, so no activation text is injected into the session.
- Setup is fail-fast: setup stops at the first failed step (a non-zero exit code from `git worktree add` or `poetry install`, or a terminating error such as a failed `New-Item` or `Set-Location`), a red failure message is written, and `claude` is not started. The terminal stays open at an interactive prompt.
- Each step prints a `Write-Host` progress banner (for example `==> Adding git worktree`) before it runs, in place of a per-command echo.
- When the workspace uses poetry, the virtual environment is activated from `.venv/Scripts/Activate.ps1` or `.venv/bin/Activate.ps1`, whichever exists in the new worktree.
- The objective is embedded in the encoded script. An objective long enough to push the encoded argument past 30000 characters is rejected before the terminal is created.
- Terminal shell-integration decorations (command markers) may be absent in these terminals, because the shell is started with an encoded command.
- `drm-harness: New Codex Worktree Session` (command ID: `drmHarnessExtension.newCodexWorktreeSession`) uses the same delivery, banners, fail-fast setup, and activation probe, with its trust and post-codex steps in place of the pre-`claude` step.

### Injecting a pre-`claude` script

The command can run a local PowerShell script in the new worktree immediately before `claude` is started. This lets a repository carry its own pre-session setup (for example, copying machine-local configuration, seeding environment variables, or running a repo-specific bootstrap) in the local repository rather than centrally in the extension.

How it works:

- The script path is read from the `drmHarnessExtension.newClaudeWorktreeSession.preClaudeScriptPath` configuration setting.
- The default value is `.claude/hooks/pre-claude-session.ps1`, resolved relative to the new worktree root.
- After the worktree is created, navigated into, and (when applicable) the poetry environment is installed and activated, the session script runs the configured script if it exists in the worktree, then starts `claude`.
- The script runs only when it exists: the session script includes a runtime existence guard (`if (Test-Path -LiteralPath '<path>') { & '<path>' }`), so a missing script is not an error and the session proceeds directly to `claude`.
- Non-terminating errors written by the script do not stop the session; a terminating error thrown by the script stops setup and `claude` is not started.

To use the default convention, commit a PowerShell script to the repository at `.claude/hooks/pre-claude-session.ps1`. Because the script lives in the repository, it is present in the new worktree after `git worktree add` and runs automatically on the next worktree session.

To use a different path, set the configuration value in the repository's `.vscode/settings.json` so the setting travels with the local repository:

```json
{
  "drmHarnessExtension.newClaudeWorktreeSession.preClaudeScriptPath": ".claude/hooks/my-bootstrap.ps1"
}
```

Notes:

- The path is resolved relative to the worktree root and is embedded with PowerShell single-quote escaping, so paths containing spaces or apostrophes are preserved literally.
- Leaving the setting empty or whitespace-only suppresses the pre-`claude` step entirely; the session script contains no pre-`claude` step or banner.
- The script runs in the worktree's PowerShell session before `claude` takes over the terminal.

## Remove Secondary Worktrees

Use the `drm-harness: Remove Secondary Worktrees` command (command ID: `drmHarnessExtension.removeSecondaryWorktrees`) from the Command Palette to remove all secondary git worktrees of the current repository. The primary (main) worktree is never removed.

How it works:

- The command first shows a modal confirmation. It proceeds only when you select "Remove All"; any other choice (including dismissal) cancels the operation without issuing any git command.
- It enumerates worktrees via `git worktree list --porcelain` and excludes the primary worktree by position (the first reported block), so the primary is never selected for removal.
- Each secondary worktree is removed with NON-force `git worktree remove <path>`. The `--force` option is never used, so a worktree that cannot be fully removed (for example, one with modified or untracked files) fails the removal cleanly and is left intact rather than partially deleted.
- Locked worktrees and prunable worktrees (those whose working directory is missing on disk) are skipped with a reason and left intact; no removal is attempted for them.
- `git worktree prune` is not invoked automatically. Prunable worktrees are reported as skipped rather than pruned.
- A worktree that cannot be removed does not abort the operation; the command continues with the remaining worktrees.
- Removed and skipped outcomes (with reasons) are written to the `drm-harness` output channel. A summary notification is shown when the command completes: an information message when everything was removed or no secondary worktrees were found, and a warning message when one or more worktrees were skipped.

## MCP Server

The extension package also builds a stdio MCP server named `drmHarnessExtension`.

## List MCP Tools

Use the `drm-harness: List MCP Tools` command (command ID: `drmHarnessExtension.listMcpTools`) from the Command Palette to inspect the tools currently exposed by the `drmHarnessExtension` MCP server. The command shows the semantic tool names, each tool's description, and its required input fields in a Quick Pick list, and it also writes the full list to the `drm-harness` output channel for reference.

Downstream Codex skills should depend on the MCP server name `drmHarnessExtension`, not on raw VS Code command IDs such as `drmHarnessExtension.collectPrContext`.

### Exposed MCP Tools

- `collect_commit_context`
- `collect_pr_context`
- `run_codex_native_converter`
- `push_down_copilot_customizations`
- `push_down_codex_and_agents_customizations`
- `new_potential_bug_entry`
- `new_potential_entry`
- `link_parent_child`
- `potential_to_issue`
- `new_active_feature_folder`
- `resolve_atomic_plan_prompt`
- `resolve_execute_hard_lock_prompt`
- `run_poshqc_format`
- `run_poshqc_analyze`
- `run_poshqc_test`
- `run_poshqc_analyze_autofix`
- `run_poshqc_suite`
- `resolve_policy_audit_template_asset`
- `validate_orchestration_artifacts`
- `migrate_development_docs`
- `run_docs_check`
- `run_docs_inventory`
- `run_docs_coverage`
- `update_docs_ledger`
- `generate_docs_reference`
- `validate_docs_artifacts`
- `detect_push_down_integration`
- `validate_push_down_integration`
- `resolve_additive_index_conflicts`

The six docs tools run the workspace's `.claude/lib/docs/Invoke-DocsCommand.ps1` with `pwsh -NoProfile -File <script> -Command <subcommand> -Json`, with the workspace root as working directory. They require PowerShell 7.4 or later on `PATH` (there is no fallback to Windows PowerShell) and the pushed-down `.claude/lib/docs/` library in the target workspace; run `push_down_claude_customizations` first when it is missing. Only `update_docs_ledger` can change files, and only when `write` is `true`; every other docs tool is read-only.

`migrate_development_docs` (issue #1016) plans or applies the move of development records from `docs/` to `.dev/`. The dry run writes nothing outside `report_directory` and reports the planned moves, folder renames, held items, reference rewrites, excluded files, retained production documentation and a `decision_skeleton`. Apply mode moves with `git mv`, renames feature folders, rewrites references and never commits; it refuses without a decision file when the dry run reports held items or open global choices. The same tool runs from the standalone package as `npx -y @danmoisan/drm-harness-mcp migrate-development-docs`; see `packages/mcp-server/README.md`.

The two push-down integration tools are read-only and deterministic, and neither calls a model. `detect_push_down_integration` reports a destination's harness ecosystems and language packs, its `.github/workflows/` files with their jobs, the structured integration conflicts, and a summary of `.push-down-integration-needed.json`, which an apply-mode push-down writes when it meets a decision it cannot make mechanically. `validate_push_down_integration` returns a `pass` or `fail` verdict over rules V1 to V5 and the fixed `not_checked` list; a completed run is `ok: true` even when the verdict is `fail`. The `push-down-integration` skill describes the read, resolve and validate loop.

`resolve_additive_index_conflicts` (issue #1248) takes only `workspace_root`. It unions purely additive conflicts in the index files that match `additive_index_paths` of `config/blast-radius.json` (default `**/MEMORY.md`), writes and stages each resolved path with `git add`, leaves refused and non-matching paths conflicted, and creates no commit. It returns `additive_index` with the operation, the globs in effect, and the `resolved`, `refused`, and `untouched` paths. The orchestrate, parallel-orchestrate, and cleanup-merged-worktrees skills call it before any manual conflict resolution. Installed MCP clients get `resolve_additive_index_conflicts` only after an extension and MCP package release that carries it is installed; until then those skills run their existing procedure unchanged.

### MCP Runtime Expectations

- MCP tools are fully non-interactive.
- `workspace_root` is required by all workspace-targeted tools; the MCP server cannot infer the calling agent's checkout, so callers must pass the absolute worktree/checkout root explicitly. An omitted value returns a structured `ok: false` error rather than silently defaulting.
- `collect_pr_context` requires an explicit `base` branch/ref in MCP mode.
- `resolve_policy_audit_template_asset` requires `asset` and optionally accepts `target_path`; valid selectors are `template`, `code-review-template`, `feature-audit-template`, and `agents`. When `target_path` is omitted, callers receive the bundled source path for the requested asset.
- Bundled scripts are resolved from `extensions/drm-harness/resources/...` at runtime.
- Subprocesses are launched with explicit argv arrays and `shell: false`.

### Codex Configuration Example

Build the extension package first:

```powershell
npm --prefix extensions/drm-harness run build
```

Then configure the repo checkout as an MCP server:

```json
{
  "mcpServers": {
    "drmHarnessExtension": {
      "command": "node",
      "args": ["extensions/drm-harness/out/mcp-server.js"]
    }
  }
}
```

If the server is launched from a different working directory, pass `workspace_root` explicitly in tool calls so the destination workspace stays deterministic.

### MCP Input Summary

- `collect_commit_context`: required `workspace_root`
- `collect_pr_context`: required `workspace_root`, required `base`
- `run_codex_native_converter`: required `workspace_root`, required `mode`, required `source_ecosystem`, required `source_root`, optional `selected_paths`, optional `destination_root`, optional `artifact_root`, optional `enable_repo_prompts`
- `push_down_copilot_customizations`: required `workspace_root`, optional `packs`, optional `dry_run`, optional `overwrite_unmanaged`
- `push_down_codex_and_agents_customizations`: required `workspace_root`, optional `packs`, optional `csharp_variant`, optional `memory_mode`, optional `dry_run`, optional `overwrite_unmanaged`
- `push_down_claude_customizations`: required `workspace_root`, optional `packs`, optional `csharp_variant`, optional `memory_mode`, optional `dry_run`, optional `overwrite_unmanaged`
- `new_potential_bug_entry`: required `workspace_root`, required `short_name`
- `new_potential_entry`: required `workspace_root`, required `short_name`
- `link_parent_child`: required `workspace_root`, required `child_issue_number`, required `parent_issue_number`
- `potential_to_issue`: required `workspace_root`, required `potential_path`, `promotion_type`, `work_mode`
- `new_active_feature_folder`: required `workspace_root`, required `feature_name`, `type`, `work_mode`, optional `issue_number`
- `resolve_policy_audit_template_asset`: required `workspace_root`, required `asset` (`template` | `code-review-template` | `feature-audit-template` | `agents`), optional `target_path`
- `resolve_atomic_plan_prompt`: required `workspace_root`, required `target`
- `resolve_execute_hard_lock_prompt`: required `workspace_root`, required `target`
- run_poshqc_format: required `workspace_root`, optional `scan_folders`
- run_poshqc_analyze: required `workspace_root`, optional `scan_folders`
- run_poshqc_test: required `workspace_root`, optional `scan_folders`
- run_poshqc_analyze_autofix: required `workspace_root`, optional `scan_folders`
- run_poshqc_suite: required `workspace_root`, optional `scan_folders`
- validate_orchestration_artifacts: required `workspace_root`, required `artifact_type`, required `artifact_path`, optional `require_complete`
- `migrate_development_docs`: required `workspace_root`, required `mode` (`dry-run` | `apply`), optional `rename_decisions_path` (required by apply when the dry run reports held items or open global choices), optional `report_directory`
- `run_docs_check`: required `workspace_root`, optional `profile`, optional `paths`
- `run_docs_inventory`: required `workspace_root`, optional `profile`, optional `analyzers`, optional `revision`
- `run_docs_coverage`: required `workspace_root`, optional `profile`
- `update_docs_ledger`: required `workspace_root`, required `operation`, required `actor_kind`, required `actor_id`, optional `profile`, `element` or `limit`, `disposition`, `pages`, `rationale`, `owner`, `target`, `dimension`, `state`, `claim`, and `write` (default `false`, a dry run); the fields each operation requires or permits are checked before launch
- `generate_docs_reference`: required `workspace_root`, optional `profile`, optional `snapshot`, optional `output_directory` (always a dry run)
- `validate_docs_artifacts`: required `workspace_root`, required `mode`, required `revision`, optional `profile` (never persists a receipt)
- `detect_push_down_integration`: required `workspace_root` (no other property)
- `validate_push_down_integration`: required `workspace_root` (no other property)

### MCP Result Shape

MCP tool calls return structured JSON with:

- `ok`
- `tool`
- `workspace_root`
- `artifacts` when the workflow has deterministic or discovered output paths
- `summary`
- `stderr_excerpt` when a subprocess failure surfaces stderr diagnostics
- `docs` for the docs tools: the `Invoke-DocsCommand.ps1 -Json` envelope (`command`, `exit_code`, `findings`, `ok`, `result`) passed through unchanged; `ok` equals the envelope `ok`, `summary` is `<command>: exit=<n> errors=<n> warnings=<n> infos=<n>`, and `stderr_excerpt` is added only for exit code 3
- `integration` for the two push-down integration tools: the detect facts (`ecosystems`, `workflows`, `conflicts`, `integration_needed`) or the validate verdict (`verdict`, `rules`, `not_checked`)

A docs tool that fails before or instead of producing a valid envelope returns `ok: false` without `docs`, and its `summary` begins with one of these host failure codes:

- `DOCS_INPUT_INVALID`: the input failed validation; no process was started.
- `DOCS_WORKSPACE_ROOT_INVALID`: `workspace_root` is missing, not a string, or not absolute.
- `DOCS_ENTRY_SCRIPT_MISSING`: `.claude/lib/docs/Invoke-DocsCommand.ps1` is absent; run `push_down_claude_customizations`.
- `DOCS_PWSH_UNAVAILABLE`: `pwsh` is not on `PATH` or could not be started.
- `DOCS_RUNTIME_UNAVAILABLE`: the host provides no docs command runtime.
- `DOCS_ENVELOPE_EMPTY`, `DOCS_ENVELOPE_MALFORMED`, `DOCS_ENVELOPE_EXIT_MISMATCH`, `DOCS_ENVELOPE_COMMAND_MISMATCH`: stdout was empty, was not one valid envelope, or disagreed with the process exit code or the requested subcommand.

## Runtime Requirements

- All commands run in-process in TypeScript; no `python` interpreter is required for any extension or MCP command.
- PowerShell commands prefer `pwsh` and fall back to `powershell` on Windows when available. The docs tools are the exception: they require `pwsh` (PowerShell 7.4 or later) and the pushed-down `.claude/lib/docs/` library in the workspace.
- An open workspace folder is required for workspace-targeted VS Code commands.
- MCP clients must build the package so `out/mcp-server.js` exists before launching the server.

`Resolve Execute Hard-Lock Prompt` and `Resolve Atomic Plan Prompt` run entirely in-process in TypeScript; they no longer require a Python runtime.

## Execution Model

The shared repo-automation service runs the formerly-Python commands in-process in TypeScript (no interpreter is spawned). The remaining bundled wrapper resources it executes are PowerShell scripts and data assets:

- `resources/templates/new-potential-entry.ps1`
- `resources/templates/link-parent-child.ps1`
- `resources/templates/policy_audit/policy-audit.yyyy-MM-ddTHH-mm.md`
- `resources/templates/policy_audit/code-review.yyyy-MM-ddTHH-mm.md`
- `resources/templates/policy_audit/feature-audit.yyyy-MM-ddTHH-mm.md`
- `resources/templates/policy_audit/AGENTS.md`
- `resources/templates/run-poshqc-format.ps1`
- `resources/templates/run-poshqc-analyze.ps1`
- `resources/templates/run-poshqc-test.ps1`
- `resources/templates/run-poshqc-analyze-autofix.ps1`
- `resources/templates/run-poshqc-suite.ps1`
- `resources/powershell/PoshQC/`

In-process commands (commit context, PR context, Codex-native converter, push-down publishers, new potential bug entry, potential-to-issue, new active feature folder, resolve hard-lock prompt, resolve atomic-plan prompt, and the `helloPython` smoke test) execute directly in TypeScript against the workspace and the bundled data payloads under `resources/`; they spawn no Python.

The VS Code command adapters and the MCP server both call that same service layer. This preserves backward compatibility for the command IDs while providing a semantic MCP tool surface for downstream automation.

`resolve_policy_audit_template_asset` and `drmHarnessExtension.resolvePolicyAuditTemplateAsset` are additive surface adapters over the same bundled policy-audit assets. They support the selectors `template`, `code-review-template`, `feature-audit-template`, and `agents`. In MCP mode, callers receive the canonical asset id plus the bundled source path and, when requested, the copied destination path. In VS Code, interactive use opens the bundled asset when no target is supplied and copies it into the workspace when `-target <path>` is supplied.

## Codex-native converter wrapper

Use the `drm-harness: Run Codex-native Converter` command (command ID: `drmHarnessExtension.runCodexNativeConverter`) from the Command Palette to run the in-process TypeScript converter against the active workspace. The command prompts for review or apply mode and the source ecosystem, then runs the converter in-process.

The same workflow is available through the semantic MCP tool `run_codex_native_converter`. MCP callers provide the non-interactive input contract directly:

- required `mode`: `review` or `apply`
- required `source_ecosystem`: `github-copilot` or `claude`
- required `source_root`: workspace-relative or absolute source runtime root
- optional `selected_paths`: repeated workspace-relative or absolute source paths to limit the run scope
- optional `destination_root`: required when `mode` is `apply`
- optional `artifact_root`: override for the report-set root
- optional `enable_repo_prompts`: allow `.codex/prompts/**` output when the destination repository explicitly uses that surface

The command adapter remains thin by design: it does not implement a second converter. It passes the resolved input to the in-process TypeScript converter, surfaces the artifact root, and relies on the converter's fail-closed validation model before any destination writes occur.

## Push Down Codex and Agents Customizations

Use the `drm-harness: Push Down Codex and Agents Customizations` command (command ID: `drmHarnessExtension.pushDownCodexAndAgentsCustomizations`) from the Command Palette to copy the bundled `.codex` and `.agents` payload into the active workspace. The in-process TypeScript publisher uses the extension-packaged payload root at `resources/codex-and-agents-customizations/` and writes a JSON summary artifact under `artifacts/codex-and-agents-customizations/` in the destination workspace.

The command and MCP tool accept optional Codex language-pack selection. Omitted or empty `packs` publishes the complete `.codex` and `.agents` trees. When `packs` is supplied, `core` is included automatically. Supported public pack names are `core`, `python`, `powershell`, `typescript`, and `csharp`. Use `csharp_variant` to select the modern or legacy C# content.

The optional `csharp_variant` field accepts `modern` or `legacy`. The `modern` value uses the root Codex C# profile. The `legacy` value reads C# content from the bundle-only `.agents-variants/csharp-legacy/` and `.codex-variants/csharp-legacy/` roots and writes it to the canonical `.agents` and `.codex` destination paths. The variant roots are not destination roots.

The optional `memory_mode` field accepts `overwrite`, `merge`, or `skip` for schema parity with Claude push-down. It is inert for the current Codex bundle because no Codex memory subtree is present.

## Push-Down Pipeline

The three push-down tools (`push_down_claude_customizations`, `push_down_codex_and_agents_customizations`, and `push_down_copilot_customizations`) and the three push-down commands share one pipeline. Each tool selects exactly its own ecosystem.

- Shared layer: every run installs the shared layer first: `AGENTS.md`, the shared `.agents/skills/<name>/` files listed by `resources/codex-and-agents-customizations/pack-manifests/shared.json`, and the shared configuration files. `config/orchestration-routing.json` is merged into the destination copy, never overwritten. A run then installs only the selected ecosystem's layer and packs, and writes nothing under another ecosystem's layer.
- Packs: `packs` is accepted by all three tools; `core` is always included. Copilot packs are `python`, `powershell`, `typescript`, and `csharp`. When `packs` is omitted, the selection recorded in the destination manifest is reused; with no recorded selection the full tree is published.
- `dry_run` (all three tools, default `false`): plan and return the report without writing any file. A dry run returns no summary-artifact path.
- `overwrite_unmanaged` (all three tools, default `false`): overwrite destination files that have no manifest entry and differ from the payload.
- Destination manifest: an apply run writes `.push-down-manifest.json` at the destination root. It records the selection per ecosystem and, per managed file, the layer, the owning pack, and the SHA-256 of the LF-normalized text. It holds no timestamp and no absolute path, and it is rewritten only when its text changes. Destinations commit it.
- No-overwrite rule: a destination file edited since the last push-down is reported as `conflict` and left in place. A file with no manifest entry that differs from the payload is reported as `unmanaged-conflict` and left in place unless `overwrite_unmanaged` is `true`. Files of a deselected pack are reported as `orphaned` and never deleted. Paths listed in `.push-down-exclusions` are withheld for every ecosystem and reported as `excluded`.
- `push_down_report`: every call returns the report with `mode` (`dry-run` or `apply`), the selection per ecosystem, every planned, merged, excluded, and orphaned path with its `layer`, `pack`, `action`, and `reason`, and `counts` per action. `conflict`, `unmanaged-conflict`, and `deleted-locally` lines are also returned in `warnings` with the prefix `push-down conflict:`. A second run with no source or destination change writes no file outside `artifacts/`.

## Push-Down CI Workflows

The three push-down tools accept the optional `ci_workflows` input with the values `off` (default), `reference`, and `copy`; when it is omitted, the mode recorded in the destination manifest is reused.

- `off`: no CI file is planned; CI files delivered earlier are reported as `orphaned` and left in place.
- `reference`: the push-down writes the caller `.github/workflows/drm-harness-ci.yml` (workflow `CI` with one job per selected language pack and the `CI Required Gate` job) and the data file `.github/drm-harness/ci-required-checks.json`; each caller job calls `drmoisan/drm-copilot/.github/workflows/harness-<pack>.yml` at the pinned tag.
- `copy`: the push-down also writes the selected packs' reusable workflows as `.github/workflows/drm-harness-<pack>.yml`, and the caller jobs use those local copies.
- Pin: reference mode pins the harness workflows at the release tag `v<payload_version>`, where `payload_version` is the extension version that ran the push-down.
- Bump process: upgrade the extension and re-run the push-down; an unedited caller is reported `update` and rewritten with the new tag.
- Risk: an unprotected tag can be moved, because no tag ruleset protects the release tags of the source repository.
- Risk: a build without a published tag references a missing tag, so reference mode works only with a published extension release.
- Rule: a private source repository requires copy mode, because a destination cannot call a reusable workflow it cannot read.
- Limitation: the #1049 vendored-code exemption is unavailable in copy mode, because copy mode runs Pester directly and does not load PoshQC.
- Requirement: copy mode runs Pester over the top-level tests directory, and the PowerShell job fails with `Copy mode requires a top-level tests directory` when it is absent; reference mode (PoshQC) has no such requirement.
- No CI file is written over an existing unmanaged file, even with `overwrite_unmanaged`; an edited caller is reported `conflict` and kept; when another destination workflow is already named `CI`, the caller is withheld and a `push-down conflict:` warning names that file.
- Opt-in branch protection: `.github/drm-harness/Set-CiRequiredChecks.ps1` (`Set-CiRequiredChecks.ps1`) is delivered with the CI files and never run by the push-down; by default it prints the planned ruleset, and with `-Apply` it creates one ruleset on the default branch that requires `CI Required Gate`, without editing or deleting an existing ruleset.

## Run PoshQC Suite

Use the `drm-harness: Run PoshQC Suite` command (command ID: `drmHarnessExtension.runPoshQCSuite`) from the Command Palette to run the bundled PowerShell quality gate from extension resources against the destination workspace. The bundled PowerShell wrapper executes `resources/templates/run-poshqc-suite.ps1`, imports the colocated `resources/powershell/PoshQC/` module copy, and can limit scanning to one or more selected destination-workspace folders.

Additional granular bundled PoshQC surfaces are also available through both VS Code commands and semantic MCP tools:

- `drmHarnessExtension.runPoshQCFormat` / `run_poshqc_format`
- `drmHarnessExtension.runPoshQCAnalyze` / `run_poshqc_analyze`
- `drmHarnessExtension.runPoshQCTest` / `run_poshqc_test`
- `drmHarnessExtension.runPoshQCAnalyzeAutofix` / `run_poshqc_analyze_autofix`

Each command/tool uses the same `workspace_root` plus optional `scan_folders` contract as the bundled suite. The autofix operation is intentionally mutating: it applies `PSScriptAnalyzer -Fix` to the selected PowerShell files, then reruns bundled analysis and fails if findings remain.
