# Changelog

All notable changes to the drm-harness extension are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Settings migration and deprecated command aliases (issue #1249): on activation the extension copies each setting from the old `drmCopilot` key prefix to the new `drmHarness` prefix once per scope, without overwriting a value already set under the new key. Every old command id `drmCopilotExtension.<suffix>` stays registered as a deprecated alias of `drmHarnessExtension.<suffix>`, forwards its arguments to the new command, and shows a warning that names both ids. The aliases are skipped while the old extension `DanMoisan.drm-copilot` is installed and are removed in the next release.
- Agent memory commit points (issue #1273): agent memory notes under `.claude/agent-memory/<agent>/` are committed together with the work that produced them. The preimplementation gates classify `git add` and a path-limited `git commit` of memory notes as bookkeeping through the declared roots of `config/preimplementation-gate.json` (`bookkeeping_roots`, default `.claude/agent-memory/`), so a coordinator can stage them in every gate branch, including an epic merge in progress. The epic merge gate review guard, the review-verdict records rule, and the docs-only diff check treat memory paths as records. The new commit check `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1` lists the memory paths to commit, reports ignored mode when the checkout ignores `.claude/agent-memory/`, and scans every listed note for personal data (exit 2 for an invalid configuration, exit 3 for a finding, never printing the matched text); the new SubagentStop hook `validate-agent-memory-committed.ps1` blocks a coordinator stop while memory changes are uncommitted. `cleanup-worktrees` classifies memory-only dirt as `AGENT_MEMORY`, relocates the notes to the memory home through preserve mode, and clears the worktree copy only after the relocated content is verified there. The `orchestrate`, epic, parallel, and cleanup skills and the five coordinator agents name the commit points, `MEMORY.md` index conflicts go through the additive index resolver, and the new standing rule `agent-memory` states the owner rule. Configuration: the optional `config/agent-memory.json` (schema version 1) has exactly the keys `schema_version` (the integer 1) and `privacy_patterns`, a repository-relative path with no leading `/`, no `..` segment, and no backslash, naming a pattern file whose patterns are added to the built-in host-token baseline (`cleanup-wt-host-tokens-v1`, pattern ids HT1 to HT6); without the file only the baseline applies. Destination action: run the commit check once in each checkout; commit tracked-mode notes on the checkout's own non-trunk branch, or through the `documentationandmemories` consolidation branch on the trunk checkout; resolve any privacy finding before committing; ignored-mode destinations need no action.
- Harness workflow inputs and derived bundle (issue #1247): the four destination harness workflows `harness-dotnet.yml`, `harness-powershell.yml`, `harness-python.yml`, and `harness-typescript.yml` gain the input `working_directory` (default `.`), and the .NET, PowerShell, and Python harnesses gain `artifact_name` (defaults `dotnet-coverage`, `powershell-coverage`, `python-coverage`); a destination caller passes neither, so destination behavior is unchanged. In copy mode, `harness-powershell.yml` matches its coverage-source exclusion against the path relative to the working directory. The bundled copies under `resources/ci-workflows/workflows/` are no longer committed: `npm run sync:ci-workflows` (run by `compile`, `build`, and `vscode:prepublish`) and the MCP package's `prepack.cjs` derive them from `.github/workflows/`, so the VSIX and the npm MCP package carry harness workflows byte-identical to the sources.
- Additive index conflict resolver (issue #1248): the command `drm-harness: Resolve Additive Index Conflicts` (`drmHarnessExtension.resolveAdditiveIndexConflicts`) and the MCP tool `resolve_additive_index_conflicts` union purely additive merge conflicts in index files (default `**/MEMORY.md`, configurable through the optional `additive_index_paths` key of `config/blast-radius.json`), stage each resolved path without committing, and refuse every conflict in which a side removed or changed a base line or changed its BOM or line endings. The command is available from the Command Palette, from the merge-changes group context menu of the Source Control view, and from the Source Control title bar; the Source Control entries appear only for Git repositories with unmerged paths. The orchestrate, parallel-orchestrate, and cleanup-merged-worktrees skills call the tool before any manual resolution. Codex enables the tool through `enabled_tools` with prompt approval. Installed MCP clients get `resolve_additive_index_conflicts` only after an extension and MCP package release that carries it is installed.
- Push-down integration (issue #1051): an apply-mode push-down writes `.push-down-integration-needed.json` at the destination root when it meets a decision it cannot make mechanically (an existing `ci.yml`, another workflow named like the pushed caller, a missing required check, a different tool version, or an edited, unmanaged or deleted managed file), and every push-down returns the items in `push_down_report.integration_needed`; the new read-only MCP tools `detect_push_down_integration` and `validate_push_down_integration` report the destination's facts and structured conflicts and a deterministic verdict over rules V1 to V5; the shared `push-down-integration` skill describes the read, resolve and validate loop. Codex enables both tools through `enabled_tools` with prompt approval. No component calls a model or uses MCP sampling.
- Push-down CI workflows (issue #1050): the three push-down tools accept the optional `ci_workflows` input (`off` default, `reference`, `copy`; omitted reuses the recorded mode); `reference` delivers the caller `.github/workflows/drm-harness-ci.yml` (workflow `CI`, one job per selected language pack plus `CI Required Gate`) and the data file `.github/drm-harness/ci-required-checks.json`, with caller jobs pinned to the new `harness-<pack>.yml` reusable workflows at the release tag `v<payload_version>`; `copy` also delivers the selected `.github/workflows/drm-harness-<pack>.yml` copies; to bump, upgrade the extension and re-run the push-down, and an unedited caller is reported `update` and rewritten; risks: an unprotected tag can be moved, and a build without a published tag references a missing tag; a private source repository requires copy mode; the #1049 vendored-code exemption is unavailable in copy mode; the opt-in `.github/drm-harness/Set-CiRequiredChecks.ps1` creates the `CI Required Gate` ruleset only when run with `-Apply`.
- Unified push-down pipeline (issue #1029): the Claude, Codex, and Copilot push-down tools
  and commands run one pipeline that installs the shared layer (`AGENTS.md`, the shared
  `.agents/skills`, and the shared configuration) on every run, then only the selected
  ecosystem's layer and packs. Every call plans before its first write and returns
  `push_down_report`. All three tools accept optional `dry_run` and `overwrite_unmanaged`;
  `push_down_copilot_customizations` accepts `packs`, backed by new Copilot pack manifests,
  and the Copilot command offers a pack selection. Apply runs write the destination manifest
  `.push-down-manifest.json` (SHA-256 per managed file, selection per ecosystem).
  Behavior changes: a destination file edited since the last push-down is reported as a
  conflict and kept; a destination file with no manifest entry that differs from the payload
  is reported as `unmanaged-conflict` and kept unless `overwrite_unmanaged` is `true` (it was
  overwritten before); and the Codex push-down now merges `config/orchestration-routing.json`
  into the destination copy, as the Claude push-down does, instead of overwriting it.

- Release-commit allowance leg (issue #1201): the Claude and Codex preimplementation gates
  allow a checkpoint-free `git add` and `git commit` of the paths that a repository lists in
  `.claude/release-commit-allowance.json`, on a branch that matches one of its patterns.
  Destinations receive the leg through the next push-down refresh after the extension release
  and opt in by committing `.claude/release-commit-allowance.json`; push-down never creates,
  overwrites, or deletes that file, and without it the gates decide as before.
- Docs MCP tools (issue #1036): `run_docs_check`, `run_docs_inventory`, `run_docs_coverage`,
  `update_docs_ledger`, `generate_docs_reference`, and `validate_docs_artifacts` run the
  workspace's `.claude/lib/docs/Invoke-DocsCommand.ps1 -Json` with `pwsh` 7.4 or later and
  return its envelope unchanged in the `docs` result field. Inputs are validated before launch,
  `update_docs_ledger` is the only tool that can write (only with `write: true`), and the tools
  carry read-only or destructive MCP annotations. Host failures return a code-prefixed `summary`
  such as `DOCS_ENTRY_SCRIPT_MISSING` or `DOCS_PWSH_UNAVAILABLE`.
- Claude core pack skill `/epic-progress-report` (issue #1093): the core pack now carries
  `.claude/skills/epic-progress-report/SKILL.md` and its five bundled PowerShell scripts under
  `.claude/skills/epic-progress-report/scripts/` (the report entry script and its Logic, State,
  Metrics, and Render files). The skill schedules the coordinator's TL;DR and hourly epic
  progress reports, and the script keeps its baseline and samples in
  `.claude/state/epic-progress-<epic-folder>.json`. A destination repository receives the skill
  through the push-down only after the extension is rebuilt and reinstalled.

### Changed

- Repository rename: the source repository is now `drmoisan/drm-harness`. Reference-mode callers written by `ci_workflows` call `drmoisan/drm-harness/.github/workflows/harness-<pack>.yml`, and the legacy-name scan reports a managed file that still names the old repository. Destination action: GitHub does not forward `uses:` references, so re-run the push-down with this version; an unedited caller is rewritten, and an edited caller needs its `uses:` lines and `harness_repository` input changed by hand.
- Product rename (issue #1249): the extension id moves from `DanMoisan.drm-copilot` to `DanMoisan.drm-harness`, the MCP package from `@danmoisan/drm-copilot-mcp` to `@dmoisan/drm-harness-mcp`, the MCP server key and tool prefix from `drm-copilot` and `mcp__drm-copilot__` to `drm-harness` and `mcp__drm-harness__`, the command id prefix from `drmCopilotExtension` to `drmHarnessExtension`, and the settings key prefix from `drmCopilot` to `drmHarness`.
- Planned deprecation of the old listings (issue #1254): the old Marketplace extension and the old npm package are deprecated in favor of the new listings only after the first release of the new listings is published and verified. This entry states the intent; no deprecation has been performed.
- Claude core pack skill `/epic-progress-report` (issue #1118): the report measures progress
  in typed steps (research, spec, plan, preflight, one execution step per plan task, review,
  pr, ci, merge, main-sync, and integration-pr) instead of checked plan tasks, counts the steps
  each opened remediation cycle adds, and estimates the time remaining as the sum over step
  types of remaining steps times the median measured duration, with stated default durations
  for types that have no sample (`-StepDefaultMinutes` overrides them). Blocked items are
  excluded by recorded checkpoint state. The TL;DR keeps four lines; the velocity, standard
  deviation, and range lines are replaced by a Now line and a per-type table. A new `Item`
  parameter set (`-Issue <n>`) reports a standalone item. The state file is version 2 with a
  duration ledger and per-item tick anchors; version 1 files are migrated. The core pack adds
  four scripts under `.claude/skills/epic-progress-report/scripts/` (Stages, Steps, Durations,
  and Gather). The live stage names the orchestrator records (for example `feature_review`,
  `atomic_execution`, and `S8_create_pr`) map to their step types, a running execution task is
  timed from the later of the stage start and the last plan tick, and item-mode and
  single-feature reports use item and singular wording. A running step without a recorded
  start reads `start not recorded` on the Now line, the `S2_feature_documents` stage maps to
  `spec`, and a merged item's tick anchors are removed from the state file.
- PoshQC code-coverage population (issue #527): `Invoke-PoshQCTest` derives the measured
  file set from the workspace. Declare coverage roots in `config/poshqc-coverage.json` at
  the workspace root (`{"version": 1, "roots": [...]}`). A `CodeCoverage.Path` list in the
  module's shipped `settings/pester.runsettings.psd1` is now ignored, and the ignore is
  logged. A caller-supplied settings file (`-SettingsPath`) with a non-empty
  `CodeCoverage.Path` is still honored. Without the configuration file, the population
  falls back to the effective test scan folders. Migration: move any coverage paths that
  were added to the shipped settings file into `config/poshqc-coverage.json`.
- PoshQC test coverage (issue #953): the bundled `settings/pester.runsettings.psd1` now sets
  `CodeCoverage.UseBreakpoints = $false`, so `Invoke-PoshQCTest` collects coverage with
  Pester's profiler-based tracer instead of breakpoints. The coverage population and
  thresholds are unchanged; per-file covered-line counts can differ from breakpoint mode.
  The bundled installer minimum is now Pester 5.9.0.
  Pester versions are bounded below Pester 6.0: `Install-PoshQCTool` does not accept an
  installed Pester 6.x, and `Invoke-PoshQCTest` imports Pester with `-MinimumVersion 5.9.0`
  and `-MaximumVersion 5.99.99`. When no installed Pester is in that range, `Invoke-PoshQCTest`
  stops with a message to run `Install-PoshQCTool` instead of loading another version.
- PoshQC sharded test runs (issue #953): `Invoke-PoshQCTest` accepts `-ShardIndex`, `-ShardCount`,
  `-ShardFileListPath`, and `-WriteShardFileList`, and assigns test files to shards by size in bytes.
  New exports: `Get-PoshQCShardSlice`, `New-PoshQCShardManifest`, `Test-PoshQCShardCompleteness`,
  `Test-PoshQCShardTestCount`, `Merge-PoshQCCoverageReport`, and `Get-PoshQCCoverageLineSummary`.
  The merged coverage report carries exact LINE counters and omits METHOD and CLASS figures.

### Fixed

- Claude and Codex core pack contents (issue #984): the Claude core pack now carries
  `.claude/hooks/enforce-completion-helpers.ps1`, `.claude/agents/pr-author.md`,
  `.claude/hooks/validate-pr-author-output.ps1`, and the four language hooks registered by
  `.claude/settings.json` (`check-python-test-purity.ps1`, `enforce-python-batch-budget.ps1`,
  `check-powershell-test-purity.ps1`, and `enforce-powershell-batch-budget.ps1`). The Codex core
  pack now carries `.codex/scripts/post-codex-worktree-session.ps1`.
  `enforce-completion-consistency.ps1` no longer denies edits outside
  `artifacts/orchestration/orchestrator-state.json` when its helper is absent, and it still
  denies checkpoint edits in that case. The discovery artifact gate and both batch-budget hooks
  allow out-of-scope paths when their evaluation-only dependency fails to load, and they still
  deny in-scope paths. Repositories that received the Claude push-down at 1.1.19, 1.1.20, or
  1.1.21 must re-run the Claude push-down to receive the missing files.
- Claude and Codex worktree sessions in Linux dev containers (issue #1003): the setup steps and
  the agent launch were typed into the terminal input stream and could arrive at the shell as one
  concatenated line, which failed with a PowerShell `ParserError`. Both sessions now deliver setup
  and launch as one encoded PowerShell script at process start (`-NoExit -EncodedCommand`) in a
  terminal created with `hideFromUser`, and activate the virtual environment through a runtime
  probe of `.venv/Scripts` and `.venv/bin`. Setup is now fail-fast: it stops at the first failed
  step and does not launch the agent, where previously every line ran regardless of earlier
  failures. Each step prints a progress banner, and the 5-second launch delay is removed.
- A stopped epic child can be resumed and its uncommitted work recovered (#1274). The Claude
  preimplementation gate admits a worker call bound to one epic child worktree by its delegation
  prompt's `branch:` and canonical issue lines (the bound-child step-aside), and admits the
  receipt-bound add and commit printed by the new `child-worktree-recovery` skill and its script
  (the child recovery leg). The atomic executor commits each task during execution and pushes
  after each phase gate, the stop hook resolves an item worktree by branch plus issue, and the
  epic progress report renders a recorded `gate_denial` as `policy_hold (gate: <reason_code>;
  recovery: <recovery>)`.

### Removed

- `Sync AGENTS.md from Instructions` command (issue #1032): the command, its bundled PowerShell
  script, and its push-down reference rewrite are removed, because `AGENTS.md` is now
  hand-authored and is no longer generated from the instruction files.

## [0.0.1] - 2026-05-02

### Added

- Initial Marketplace release.
- MCP server provider `drmCopilotMcpProvider` exposing repo automation tools.
- Commands for collecting commit and PR context, managing feature folders,
  promoting potential entries to issues, pushing down Copilot/Codex/Claude
  customizations, running PoshQC, and other repository workflows.
