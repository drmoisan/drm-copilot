# drm-copilot

`drm-copilot` is a mixed Python + VS Code extension workspace for packaging, publishing, and validating agentic development customizations. It provides a runtime that maps a single orchestration model onto three coding-agent ecosystems — GitHub Copilot, Claude Code, and Codex — and ships the tooling needed to author, distribute, and enforce that model.

The repository contains four primary deliverables:

- a **multi-ecosystem agentic runtime** under `.github/`, `.claude/`, `.codex/`, and `.agents/` that defines standing instructions, skills, subagents, rules, and enforcement hooks;
- a **VS Code extension and stdio MCP bridge** in [extensions/drm-harness/](extensions/drm-harness/) that runs bundled scripts against the active workspace and exposes them as MCP tools;
- a **standalone npm MCP package** in [packages/mcp-server/](packages/mcp-server/) that publishes the same stdio MCP server for `npx` or global npm usage outside the VS Code extension host.
- a **Python/Poetry toolchain** at the repo root for documentation, context collection, customization conversion/publishing, shell quality checks, and developer workflows, plus a per-language quality toolchain for Python, TypeScript, PowerShell, modern C# (.NET 8+, No-COM), legacy VSTO C# (.NET Framework), and Bash;

## Repository layout

- [scripts/dev_tools/](scripts/dev_tools/) — Python developer tools and CLI entrypoints.
- [scripts/powershell/](scripts/powershell/) — PowerShell tooling, including the PoshQC quality module.
- [scripts/bash/](scripts/bash/) — shell tooling validated by `bash scripts/bash/shell-qc.sh`.
- [extensions/drm-harness/](extensions/drm-harness/) — the VS Code extension that bundles and executes workspace-facing helpers and hosts the MCP server.
- [packages/mcp-server/](packages/mcp-server/) — the standalone npm package for the `drm-copilot` stdio MCP server.
- [.github/](.github/) — GitHub Copilot customization surface: `copilot-instructions.md`, `instructions/`, `prompts/`, `skills/`, `agents/`, `codex/`, and CI workflows.
- [.claude/](.claude/) — the Claude Code runtime surface: `rules/`, `skills/`, `agents/`, `hooks/`, `agent-memory/`, and `settings.json`.
- [.codex/](.codex/) and [.agents/](.agents/) — the Codex-native runtime surface: prompts and skills.
- [.dev/](.dev/) — feature, backlog, and planning documents, organized into `potential/`, `active/`, `completed/`, `archive/`, and `research/`. Multi-feature epics use `.dev/epics/<epic-slug>/epic.md` as their single home once created (see Epic orchestration below).
- [AGENTS.md](AGENTS.md) — the hand-authored source of standing guidance shared by every agent; [CLAUDE.md](CLAUDE.md) imports it with `@AGENTS.md` and adds the Claude-only instructions.

## Agentic runtime architecture

The repository maintains parallel customization surfaces for three coding-agent ecosystems, derived from one canonical policy set. The Claude Code surface ([.claude/](.claude/), documented in [CLAUDE.md](CLAUDE.md)) is the primary runtime and follows a four-layer architecture.

1. **Standing instructions** — [CLAUDE.md](CLAUDE.md) and [.claude/rules/](.claude/rules/) provide persistent policy context. `CLAUDE.md` carries repository-wide tone, the policy-compliance reading order, and architectural context. Rule files carry language-specific toolchain and coding standards, scoped by file path through YAML frontmatter (for example `python.md`, `typescript.md`, `powershell.md`, `csharp.md`, `quality-tiers.md`, `architecture-boundaries.md`, `orchestrator-state.md`, `ci-workflows.md`, `benchmark-baselines.md`).
2. **Skills** — [.claude/skills/](.claude/skills/) define reusable, user-invocable workflows. Each `SKILL.md` declares its own `allowed-tools`, `context`, and `agent` routing. The catalog includes `orchestrate`, `epic-orchestrate`, `feature-promotion-lifecycle`, `atomic-plan-contract`, `execute-hard-lock`, `feature-review-workflow`, `pr-author`, `pr-context-artifacts`, `pr-base-branch-merge-base`, `commit-message`, `research-issue`, `acceptance-criteria-tracking`, `policy-compliance-order`, `evidence-and-timestamp-conventions`, the per-language change-budget routers and QA gates (`python-`, `powershell-`, `csharp-`), the orchestration state machines, `remediation-handoff-atomic-planner`, `human-exception-runbook`, the review skills (`review-feature`, `review-epic`, `review-staged`), and the cross-ecosystem translator `translate-copilot-to-claude` (Claude-to-Codex conversion is handled by the Codex-native converter described below, not a separate translator skill).
3. **Subagents** — [.claude/agents/](.claude/agents/) define named specialist personas, each declaring its tool allowlist, model, preloaded skills, hooks, and memory scope. The current roster is `orchestrator`, `epic-orchestrator`, `atomic-planner`, `atomic-executor`, `feature-review`, `epic-review`, `staged-review`, `task-researcher`, `prd-feature`, `status-updater`, `pr-author`, `commit-message`, `human-exception-runbook`, and the language engineers `python-typed-engineer`, `typescript-engineer`, `powershell-typed-engineer`, and `csharp-typed-engineer`.
4. **Enforcement** — [.claude/settings.json](.claude/settings.json) defines tool/path permissions, and [.claude/hooks/](.claude/hooks/) contains `PreToolUse` and `SubagentStop` scripts that block dangerous commands and validate completion gates (for example `enforce-pr-author-skill.ps1`, `enforce-promotion-mcp-only.ps1`, `enforce-orchestration-preimplementation-gate.ps1`, `enforce-checkpoint-monotonic.ps1`, the per-language batch-budget and test-purity checks, and the `validate-*-output.ps1` gates for each subagent). `PreToolUse` hooks are registered once per runtime through a dispatcher (`.claude/hooks/invoke-pretooluse-dispatch.ps1` and `.codex/hooks/invoke-pretooluse-dispatch.ps1`) that reads the hook list from the registry beside it (`pretooluse-dispatch.json`), runs every hook whose matcher admits the tool, and emits one combined decision; the registry's `isolation` field selects `in-process` (shipped) or `per-process` (the default when the field is absent), and a new `PreToolUse` hook is added to that registry.

### Orchestration model

The runtime is orchestrator-driven. The `orchestrator` agent runs in the main thread and delegates all deep implementation to specialist subagents; it does not implement directly when a delegated specialist exists.

- **Startup** — on each invocation the orchestrator reads `CLAUDE.md`, the applicable `.claude/rules/` files, and the checkpoint at `artifacts/orchestration/orchestrator-state.json`, resuming from the recorded `next_step` when a matching objective exists.
- **Change-budget routing** — the orchestrator first estimates the change budget. A **small path** (1–3 production files plus tests) runs promotion → active folder → minimal plan → implementation → QC → small-audit review. A **large path** (4+ production files or cross-cutting changes) runs scope → promotion → research → spec → atomic planning → atomic execution → feature review.
- **Delegation** — planning goes to `atomic-planner`, task-by-task execution to `atomic-executor`, audits to `feature-review`/`epic-review`/`staged-review`, investigation to `task-researcher`, and PR creation exclusively to `pr-author` (the only authorized caller of `gh pr create`/`gh pr edit --body`, gated by the `enforce-pr-author-skill.ps1` hook, which verifies a SHA-256 receipt that binds the `--body-file` body bytes to a sibling `artifacts/pr_body_<N>.receipt.json`).
- **Checkpointing** — the orchestrator persists `artifacts/orchestration/orchestrator-state.json` after every completed step, including the selected path, workflow variables, per-step statuses, delegation receipts, and any blocked reason. The structural invariants are enforced by `validate_orchestration_artifacts` and `scripts/dev_tools/validate_orchestrator_state.py`.
- **Memory** — agents maintain persistent, file-based, project-scoped memory under [.claude/agent-memory/](.claude/agent-memory/), indexed per agent in a `MEMORY.md`.

### Epic orchestration

The `epic-orchestrate` skill and the `epic-orchestrator` agent schedule a multi-feature epic as a dependency graph of child features, run each child through the standard `orchestrator` lifecycle in parallel, isolated git worktrees, and fan the results back into a shared integration branch before driving the final integration-to-main PR. An epic's dependency manifest and free-text narrative (goal, scope, non-goals, shared design, decomposition) live together in a single home, `.dev/epics/<epic-slug>/epic.md`, whose YAML frontmatter is the machine-parsed source of truth and whose body is the human-readable narrative and the source for the epic's GitHub issue body.

### Other ecosystem surfaces

The `.github/` directory mirrors this model for GitHub Copilot (`copilot-instructions.md`, `instructions/*.instructions.md`, `skills/`, `prompts/`). The `.codex/` and `.agents/` directories provide the Codex-native equivalent (prompts plus `.agents/skills/`). The canonical policy source is the `.github/instructions/*` set; the other surfaces mirror or are generated from it (see the Codex-native converter and the push-down tools). The published MCP server is the runtime bridge that exposes the repository automation tools to all three ecosystems.

## Root Python tooling

The Poetry project (`drm-copilot`, see [pyproject.toml](pyproject.toml)) provides CLI entrypoints and supporting modules for tasks such as:

- collecting commit context and PR context;
- converting customization trees between ecosystems (Codex-native converter);
- publishing customization trees into another workspace;
- JSON formatting/validation and Markdown label formatting;
- shell quality checks;
- feature-folder, potential-entry, and issue-support workflows;
- resolving execute-plan and file prompts.

Selected CLI entrypoints exposed by Poetry:

- `atomic-executor` (also `dev.atomic-executor`)
- `codex-native-converter`
- `dev.collect-commit-context`
- `dev.pr-context`
- `dev.new-active-feature`
- `dev.new-potential-bug`
- `dev.potential-to-issue`
- `dev.format-json`, `dev.validate-json`, `dev.format-markdown`
- `dev.fix-all`
- `dev.resolve-execute-plan`, `dev.resolve-file-prompt`
- `dev.clean-devcontainer`

## Codex-native converter

The Codex-native converter reviews or applies a deterministic migration from GitHub Copilot or Claude runtime customization surfaces into the native Codex layout. It has two implementations that are kept in parity: the extension command `drmCopilotExtension.runCodexNativeConverter` and the MCP tool `run_codex_native_converter` run the in-process TypeScript port in [extensions/drm-harness/src/lib/codex-native-converter/](extensions/drm-harness/src/lib/codex-native-converter/), and the Poetry script `codex-native-converter` runs the Python package in [scripts/dev_tools/codex_native_converter/](scripts/dev_tools/codex_native_converter/). For the same input, both produce the same mapping, generated output, and report disposition.

### Review and apply commands

- Review mode: `poetry run codex-native-converter review --source-root <source-root> --source-ecosystem <github-copilot|claude>`
- Apply mode: `poetry run codex-native-converter apply --source-root <source-root> --source-ecosystem <github-copilot|claude> --destination-root <destination-root>`

Optional flags:

- `--selected-path <path>` (repeatable) restricts the reviewed source surface.
- `--artifact-root <artifact-root>` overrides the default report location.
- `--enable-repo-prompts` allows `.codex/prompts/**` output when repository prompts are intentionally enabled.

Standing-guidance sources, such as `.github/copilot-instructions.md` and repo-wide GitHub instruction files that declare `applyTo: "**"`, are reported as not emitted, with the reason that `AGENTS.md` is a hand-authored source maintained outside the converter; the converter never creates or modifies `AGENTS.md`, and references to those sources in other outputs are still rewritten to `AGENTS.md`. Narrower `.github/instructions/*.instructions.md` files map to `.agents/skills/**`. GitHub prompt assets under `.github/prompts/*.md` are treated as optional launcher inputs and do not block validation by themselves when prompt output is disabled.

### Artifact outputs

Each run writes a deterministic report set beneath the selected artifact root:

- `conversion-report.md` (includes three Mermaid topology views of the source-to-destination mapping)
- `mapping-catalog.json`
- `validation-results.json`
- `proposed-tree/`

The CLI prints the resolved artifact root and the final validation outcome to stdout so wrapper layers can surface or collect the generated evidence.

### Fail-closed validation model

The converter blocks destination writes when it finds unresolved hard-gate mappings, unresolved handoff mappings, unresolved MCP rewrites, duplicate targets, lingering `.github`, `.claude`, or `CLAUDE.md` runtime references in generated native output, malformed artifacts, unsupported ecosystems, or missing required inputs. Review mode still writes the report set so the caller can inspect blocking findings without mutating the destination tree. Both implementations apply the same validation: the TypeScript port in [extensions/drm-harness/src/lib/codex-native-converter/](extensions/drm-harness/src/lib/codex-native-converter/) and the Python package in [scripts/dev_tools/codex_native_converter/](scripts/dev_tools/codex_native_converter/), each with modules split to satisfy the 500-line file-size policy.

## VS Code extension

The active extension package lives in [extensions/drm-harness/](extensions/drm-harness/). It contributes a VS Code command surface and a Codex-facing stdio MCP server named `drm-copilot` (contributed through an `mcpServerDefinitionProviders` entry). The extension is the authoritative development surface; [packages/mcp-server/](packages/mcp-server/) provides an external distribution channel for the same MCP server source.

### Contributed commands

Context collection:

- `drmCopilotExtension.collectCommitContext`
- `drmCopilotExtension.collectPrContext`

Feature and issue workflows:

- `drmCopilotExtension.newActiveFeatureFolder`
- `drmCopilotExtension.newPotentialEntry`
- `drmCopilotExtension.newPotentialBugEntry`
- `drmCopilotExtension.potentialToIssue`
- `drmCopilotExtension.linkParentChild`

Customization conversion and publishing:

- `drmCopilotExtension.runCodexNativeConverter`
- `drmCopilotExtension.pushDownCopilotCustomizations`
- `drmCopilotExtension.pushDownCodexAndAgentsCustomizations`
- `drmCopilotExtension.pushDownClaudeCustomizations`

PowerShell quality control (PoshQC):

- `drmCopilotExtension.runPoshQCSuite`
- `drmCopilotExtension.runPoshQCFormat`
- `drmCopilotExtension.runPoshQCAnalyze`
- `drmCopilotExtension.runPoshQCTest`
- `drmCopilotExtension.runPoshQCAnalyzeAutofix`

Orchestration assets and templates:

- `drmCopilotExtension.resolvePolicyAuditTemplateAsset`
- `drmCopilotExtension.resolveExecuteHardLockPrompt`
- `drmCopilotExtension.resolveAtomicPlanPrompt`

Worktree sessions:

- `drmCopilotExtension.newClaudeWorktreeSession`
- `drmCopilotExtension.newCodexWorktreeSession`
- `drmCopilotExtension.removeSecondaryWorktrees`

Diagnostics:

- `drmCopilotExtension.helloPython`
- `drmCopilotExtension.helloPowerShell`
- `drmCopilotExtension.listMcpTools`
- `drmCopilotExtension.showSubagentTree`

### Worktree session commands

- `newClaudeWorktreeSession` creates or reuses a git worktree, optionally activates the workspace Poetry environment, runs an optional pre-session PowerShell script, and starts `claude` in an integrated terminal. The pre-session script path defaults to `.claude/hooks/pre-claude-session.ps1` and is configurable via `drmCopilotExtension.newClaudeWorktreeSession.preClaudeScriptPath`. A missing script at that path is not an error.
- `newCodexWorktreeSession` performs the equivalent flow for Codex: it adds the worktree to the Codex trusted-projects list, runs an optional post-session script (default `.codex/scripts/post-codex-worktree-session.ps1`, configurable via `drmCopilotExtension.newCodexWorktreeSession.postCodexScriptPath`), and starts `codex`.
- `removeSecondaryWorktrees` removes secondary git worktrees created by these commands.

### MCP tool surface

The `drm-copilot` MCP server exposes the following repo-automation tools (tool prefix `mcp__drm-copilot__` when consumed by Claude Code):

- `collect_commit_context`
- `collect_pr_context`
- `run_codex_native_converter`
- `push_down_copilot_customizations`
- `push_down_codex_and_agents_customizations`
- `push_down_claude_customizations`
- `new_potential_entry`
- `new_potential_bug_entry`
- `potential_to_issue`
- `new_active_feature_folder`
- `link_parent_child`
- `run_poshqc_format`
- `run_poshqc_analyze`
- `run_poshqc_test`
- `run_poshqc_analyze_autofix`
- `run_poshqc_suite`
- `resolve_policy_audit_template_asset`
- `resolve_execute_hard_lock_prompt`
- `resolve_atomic_plan_prompt`
- `validate_orchestration_artifacts`

Every tool requires a `workspace_root` argument. The MCP server cannot infer the calling agent's checkout, so callers must pass the absolute worktree/checkout root explicitly; an omitted value returns a structured `ok: false` error rather than silently defaulting. Downstream skills should depend on the MCP server name `drm-copilot` rather than on raw VS Code command IDs. The same tool surface is available through the published npm package `@danmoisan/drm-copilot-mcp`.

## Standalone npm MCP package

[packages/mcp-server/](packages/mcp-server/) publishes the same stdio MCP server implemented in `extensions/drm-harness/src/mcp-server.ts`, so consumers can run the server without cloning this repository or building from source.

### Consumer usage

- `npx -y @danmoisan/drm-copilot-mcp`
- `npm install -g @danmoisan/drm-copilot-mcp`
- `drm-copilot-mcp`

### MCP client configuration

Add the following to an MCP client configuration file such as `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "drm-copilot": {
      "command": "npx",
      "args": ["-y", "@danmoisan/drm-copilot-mcp"],
      "cwd": "/absolute/path/to/your/workspace"
    }
  }
}
```

Set `cwd` to the absolute path of the destination workspace root. Tool callers must still pass `workspace_root` explicitly on each call; it is a required argument and the server does not infer a default workspace root.

### Package behavior and contents

- The published package name is `@danmoisan/drm-copilot-mcp`.
- The package bundles `extensions/drm-harness/src/mcp-server.ts` into `packages/mcp-server/out/mcp-server.js` as a CommonJS executable with a `#!/usr/bin/env node` shebang.
- The `prepack` flow copies `extensions/drm-harness/resources/` into `packages/mcp-server/resources/` so the published tarball contains the script-backed tools and templates required at runtime.
- The npm tarball intentionally includes only `out/mcp-server.js` and `resources/`.
- The MCP tool API surface matches the VS Code extension.

### Local package build and validation

Run the standalone package workflow from the repository root:

- `npm --prefix packages/mcp-server ci`
- `npm --prefix packages/mcp-server run prepack`
- `npm --prefix packages/mcp-server run build`
- `Push-Location packages/mcp-server; npm pack; Pop-Location`
- `Push-Location packages/mcp-server; npm publish --dry-run --access public; Pop-Location`

## Push-down customizations

The repository can publish each scoped customization tree into another workspace from the Python CLI, a VS Code command, or an MCP tool.

| Surface | Python entrypoint | VS Code command | MCP tool |
|---|---|---|---|
| Copilot (`.github`) | `poetry run python -m scripts.dev_tools.push_down_copilot_customizations --destination <root>` | `pushDownCopilotCustomizations` | `push_down_copilot_customizations` |
| Codex + agents (`.codex`, `.agents`) | `poetry run python -m scripts.dev_tools.push_down_codex_and_agents_customizations --destination <root>` | `pushDownCodexAndAgentsCustomizations` | `push_down_codex_and_agents_customizations` |
| Claude Code (`.claude`, `config/`, `CLAUDE.md`) | bundled publisher | `pushDownClaudeCustomizations` | `push_down_claude_customizations` |

During Copilot publication, supported script references are rewritten to stable live VS Code command references contributed by the extension. The Claude push-down tool accepts optional `packs` (language pack selection; `core` is always included), a `csharp_variant` (`modern` default or `legacy`), and a `memory_mode` (`overwrite` default, `merge`, or `skip`).

### Destination exclusion manifest

A destination repository can keep specific Claude push-down payload paths out of its tree by committing a manifest at `.push-down-exclusions` in the destination root. The file sits outside every published root, so the push-down never writes, merges, or deletes the manifest; this repository ships no manifest and does not deliver one. The Copilot and Codex publishers do not read it.

Grammar:

- The file is UTF-8 text; a leading byte-order mark is stripped, and line endings may be LF or CRLF.
- One entry per line. Blank lines and lines whose first non-blank character is `#` are ignored, so each entry can carry a comment with its reason and issue reference.
- Each entry is a destination-relative POSIX path. Normalization trims surrounding whitespace, converts `\` to `/`, strips one leading `./`, and collapses repeated `/`.
- An entry without wildcards matches a payload path exactly, or as a directory prefix: `foo/bar` matches `foo/bar` and every path under `foo/bar/`. A trailing `/` is optional and only documents intent; `foo/bar` and `foo/bar/` match the same set.
- An entry containing `*` or `?` is a wildcard entry matched against the whole path: `**` matches any run of characters including `/`, `*` matches any run excluding `/`, and `?` matches exactly one character other than `/`. Every other character is literal.
- Comparison is ordinal and case-sensitive; an entry must use the bundle's canonical case.
- Entries are evaluated in file order, and the first matching entry is the one reported for a path.

A malformed manifest fails the run with `ExclusionManifestError` before any destination write. The error names the manifest path `.push-down-exclusions` and, where one applies, the offending line number. The eight malformed conditions are: the manifest path is not a regular file; the text is not valid UTF-8; an entry is empty after normalization; an entry is absolute (leading `/` or a drive prefix such as `X:`); an entry contains a `..` segment; an entry begins with `!`; an entry contains `[` or `]`; an entry combines a wildcard with a trailing `/`. A manifest containing only comments and blank lines is valid and filters nothing.

A matched payload path is not written. Each skipped path and each entry that matched no payload path is reported with one line:

- `push-down exclusion: skipped <path> (entry <normalized>, line <n>)` when the destination holds no file at the path.
- `push-down exclusion conflict: destination file present, not overwritten: <path> (entry <normalized>, line <n>)` when the destination already holds a file at the path. The destination bytes are unchanged and the run still succeeds.
- `push-down exclusion: entry matched no payload path: <normalized> (line <n>)` for a stale or out-of-scope entry. This is not an error.

These lines appear in the summary artifact's `exclusions` object (with `conflict_count`, `entries`, `manifest_path`, `skipped`, `skipped_count`, and `unmatched_entries`), in the MCP result's `warnings` field, in the drm-copilot output channel, and on Python CLI stdout after the `Wrote push-down summary artifact to:` line. The VS Code command additionally shows a warning notification when at least one conflict is reported. When no manifest exists, behavior is unchanged: no `exclusions` key, no `warnings` field, no additional lines, and no notification.

Limitations: the push-down never deletes destination files, so a file already present at an excluded path is removed by the destination once. Detection of dangling references (an excluded file that other pushed-down content still cites) is a non-goal of this feature and is not reported.

## Requirements

### Root toolchain

- Python 3.11+
- Poetry

### Extension development

- VS Code (engine `^1.138.0`)
- Node.js 26.13.0
- npm 11.20.0

### Development environment baseline

The Windows host manifest and both devcontainers use Python 3.13.18, Node.js 26.13.0/npm 11.20.0, PowerShell 7.6.9, and Poetry 2.5.1. Shell validation uses shfmt 3.14.1, ShellCheck 0.11.0, and actionlint 1.7.12. Both containers accept later Python patches within 3.13 and retain their separate platform settings.

Both images also install Git >=2.56.0, GitHub CLI 2.103.3, .NET SDK 10.0.403, uv 0.13.7, Claude Code 2.1.318, claude-swap 0.29.0, Codex 0.166.0, Pester 6.2.0, and PSScriptAnalyzer 1.25.0. See [.devcontainer/README.md](.devcontainer/README.md) for the shared setup and local Linux dependency volumes.

Run `scripts/dev-tools/bootstrap-host.ps1` without `-Apply` to preview missing or below-minimum managed tools. Apply mode installs or upgrades them according to `scripts/host-tools.manifest.json`; equal or newer host versions remain unchanged, and unreadable versions fail explicitly.

Python 3.11/3.12 compatibility jobs, consumer engine requirements, and release-publishing runtime pins remain independent of this development baseline.

### Copilot collision controls

GitHub Copilot in VS Code reads the shared `.agents/skills` source and, by default, also the generated Claude copies under `.claude/`, so each skill, rule, and agent can load twice. Add these keys to your VS Code user settings (user scope; the repository's `.vscode/settings.json` does not carry them) to stop Copilot from loading the Claude copies:

```json
{
  "chat.agentSkillsLocations": { ".claude/skills": false },
  "chat.instructionsFilesLocations": { ".claude/rules": false },
  "chat.agentFilesLocations": { ".claude/agents": false },
  "chat.useClaudeMdFile": false
}
```

- `chat.agentSkillsLocations` with `".claude/skills": false`: Copilot reads skills from `.agents/skills` only.
- `chat.instructionsFilesLocations` with `".claude/rules": false`: Copilot reads path-scoped instructions from `.github/instructions` only.
- `chat.agentFilesLocations` with `".claude/agents": false`: Copilot reads agents from `.github/agents` only, while that folder remains.
- `chat.useClaudeMdFile` set to `false`: Copilot reads the shared standing instructions from `AGENTS.md` and does not also load `CLAUDE.md`.

Leave `chat.useAgentsMdFile`, `chat.useClaudeHooks`, and `github.copilot.chat.codeGeneration.useInstructionFiles` at their defaults. The Copilot CLI and the Copilot cloud agent do not read these editor settings.

### Standalone MCP package

- Node.js 18+
- npm or `npx`

### Runtime expectations for extension and MCP commands

- Python commands expect `python` on `PATH`.
- PowerShell commands prefer `pwsh` and fall back to `powershell` on Windows when available.
- An open workspace folder is required for workspace-targeted extension commands.
- The MCP bridge must be built before launch: `npm --prefix extensions/drm-harness run build`.
- The standalone npm package requires `cwd` in the MCP client configuration to point at the target workspace root.
- Script-backed MCP tools require Python 3 and PowerShell 7+ on the consumer machine even when the server is started through npm.
- The checked-in workspace settings pin the VS Code PowerShell extension to `C:\Program Files\PowerShell\7\pwsh.exe` on Windows so the Pester Test Explorer runs under PowerShell 7 instead of Windows PowerShell 5.1. If your local `pwsh.exe` lives elsewhere, override `powershell.powerShellAdditionalExePaths` and `powershell.powerShellDefaultVersion` in local VS Code settings.

### Per-language toolchains (only when working in that language)

- Python: Poetry-managed Black, Ruff, Pyright, and Pytest (installed via `poetry install`).
- TypeScript: Node.js with Prettier, ESLint, `tsc`, and the configured test runner (installed via `npm ci`).
- PowerShell: PowerShell 7+ and the bundled PoshQC module (PSScriptAnalyzer, Pester 6.2.x); install tooling with `Install-PoshQCTools`.
- Modern C#: the .NET 8+ SDK with the CSharpier dotnet tool and the analyzer/test packages restored by the solution.
- Legacy VSTO C#: the .NET Framework build toolchain (`msbuild`, `vstest.console.exe`) plus CSharpier.
- Bash: `shfmt`, `shellcheck`, `bats`, and (for coverage) `kcov`.

## Language toolchain ecosystems

The repository defines a separate, fully specified quality toolchain for each supported language. Every toolchain is run in a fixed stage order and the loop restarts from stage 1 whenever a stage fails or rewrites files. The canonical definitions live in [.claude/rules/](.claude/rules/) and `.github/instructions/`. Coverage thresholds are uniform across all module tiers (T1–T4): line coverage >= 85%, with no regression on changed lines. Branch coverage >= 75% applies additionally to languages whose coverage tooling measures branch coverage; PowerShell (Pester) and bash (kcov) are exempt from the branch threshold because neither tool measures branch coverage, and they remain fully subject to the line threshold and the no-regression requirement.

| Ecosystem | Format | Lint / analyze | Type / nullable | Test | Coverage |
|---|---|---|---|---|---|
| Python | Black | Ruff | Pyright (strict) | Pytest | pytest-cov |
| TypeScript | Prettier | ESLint (typescript-eslint) | `tsc` | Vitest (Jest in the bundled extension) | c8 / coverage provider |
| PowerShell | PoshQC `Invoke-Formatter` | PSScriptAnalyzer (PoshQC) | n/a | Pester v6 | Pester + kcov export |
| Modern C# (.NET 8+, No-COM) | CSharpier | .NET / Roslyn analyzers | Nullable reference types | MSTest + NSubstitute + FluentAssertions | XPlat Code Coverage |
| Legacy VSTO C# (.NET Framework) | CSharpier | .NET analyzers via `msbuild` | Nullable via `msbuild` | MSTest via `vstest.console.exe` | `/EnableCodeCoverage` |
| Bash / shell | shfmt | shellcheck | n/a | Bats | kcov |

### Python (Black → Ruff → Pyright → Pytest)

Canonical rule: [.claude/rules/python.md](.claude/rules/python.md).

- format: `poetry run black .`
- lint: `poetry run ruff check .`
- type-check (strict): `poetry run pyright`
- test: `poetry run pytest --cov --cov-branch --cov-report=term-missing`

### TypeScript (Prettier → ESLint → tsc → Vitest)

Canonical rule: [.claude/rules/typescript.md](.claude/rules/typescript.md). Architecture boundaries are enforced with `dependency-cruiser` (`.dependency-cruiser.cjs`); T1/T2 modules add `fast-check` property tests and T1 modules add `StrykerJS` mutation testing in pre-merge or nightly pipelines.

The bundled VS Code extension uses the same format/lint/type-check stages with a Jest-based unit runner. Run extension checks from the extension folder or with `npm --prefix extensions/drm-harness ...`:

- build: `npm --prefix extensions/drm-harness run build`
- format: `npm --prefix extensions/drm-harness run format`
- lint: `npm --prefix extensions/drm-harness run lint`
- type-check: `npm --prefix extensions/drm-harness run typecheck`
- unit tests: `npm --prefix extensions/drm-harness run test`

### PowerShell (PoshQC format → analyze → Pester)

Canonical rule: [.claude/rules/powershell.md](.claude/rules/powershell.md). All scripts target PowerShell 7+. The toolchain runs through the bundled PoshQC module ([scripts/powershell/PoshQC/](scripts/powershell/PoshQC/)), invoked either via the MCP tools or directly:

- format: `mcp__drm-copilot__run_poshqc_format` (or `Invoke-PoshQCFormat`)
- analyze: `mcp__drm-copilot__run_poshqc_analyze` (autofix: `mcp__drm-copilot__run_poshqc_analyze_autofix`)
- test (Pester v6): `mcp__drm-copilot__run_poshqc_test` (or `Invoke-PoshQCTest`)
- full suite: `mcp__drm-copilot__run_poshqc_suite`

There is no type-check stage for PowerShell. Pester runs use the repo config at `scripts/powershell/PoshQC/settings/pester.runsettings.psd1`.

### Modern C# (.NET 8+, No-COM)

Canonical rule: [.claude/rules/csharp.md](.claude/rules/csharp.md). This ecosystem targets the No-COM .NET foundation and is distributed as the `csharp-modern` Claude pack.

- format: `dotnet tool restore` then `dotnet csharpier check .` (auto-format with `dotnet csharpier .`)
- lint + nullable: `dotnet build` (analyzers and `Nullable=enable` enforced as errors via `Directory.Build.props`)
- architecture: `NetArchTest.Rules` in `*.ArchitectureTests` projects
- test: `dotnet test --collect:"XPlat Code Coverage"` (MSTest + NSubstitute + FluentAssertions)

Determinism is enforced through an injected `TimeProvider` (`FakeTimeProvider` in tests); `DateTime.Now`, `DateTime.UtcNow`, `Random.Shared`, `Thread.Sleep`, and `Task.Delay` are banned via `BannedApiAnalyzers`. T1/T2 modules add `CsCheck` property tests, T1 modules add `Stryker.NET` mutation testing, and T1 classifier modules add `Verify.MSTest` golden tests.

### Legacy VSTO C# (.NET Framework)

Distributed as the `csharp-legacy` Claude pack ([.claude-variants/csharp-legacy](extensions/drm-harness/resources/claude-customizations/.claude-variants/csharp-legacy/)), selectable through the `push_down_claude_customizations` tool with `csharp_variant: "legacy"`. It applies the same stage order on the .NET Framework / VSTO toolchain:

- format: `dotnet tool run csharpier format .` (apply) and `dotnet tool run csharpier check .` (verify)
- analyze: `msbuild <solution>.sln /t:Rebuild /m /p:Configuration=Debug "/p:Platform=Any CPU" /p:EnableNETAnalyzers=true /p:EnforceCodeStyleInBuild=true`
- nullable: `msbuild <solution>.sln /t:Rebuild /m /p:Configuration=Debug "/p:Platform=Any CPU" /p:TreatWarningsAsErrors=true`
- test: `vstest.console.exe <test-assembly-paths> /EnableCodeCoverage` (MSTest)

The legacy variant uses the `IClock` clock seam rather than `TimeProvider`, reflecting pre-.NET 8 contexts that have not been migrated.

### Bash / shell (shfmt → shellcheck → Bats + kcov)

Validated through the native bash wrapper [scripts/bash/shell-qc.sh](scripts/bash/shell-qc.sh)
(no Python, no Poetry):

- format: `bash scripts/bash/shell-qc.sh format` (shfmt write mode)
- check (format + lint): `bash scripts/bash/shell-qc.sh check` (shfmt diff mode + shellcheck)
- test: `bash scripts/bash/shell-qc.sh test` or `bash scripts/bash/shell-qc.sh test --coverage` (Bats with kcov coverage)

CI builds `kcov` from source and uploads the Bash coverage artifacts.

## Development workflows

### PowerShell repo session

To activate the workspace virtual environment and replace the default PowerShell prompt with a repo-relative prompt, run:

- `& ./scripts/dev-tools/Enter-DrmCopilotShell.ps1`

When the current directory is inside this repository, the prompt renders as `(drm-copilot):\` plus the relative path from the repo root.

### Fix-all helper

- `poetry run dev.fix-all` runs the available auto-fixing stages across the repository.

## CI and release workflows

The repository uses the following GitHub Actions workflows under [.github/workflows/](.github/workflows/):

- `ci.yml` — Python quality and tests across Python 3.11–3.13 (coverage measured on 3.13 only), security scanning, documentation validation (README and LICENSE presence), package build/install verification, PowerShell formatting/analysis/tests (PoshQC on Windows), shell coverage (Bats + kcov), and `extensions/drm-harness` tests on Ubuntu and Windows.
- `publish-mcp-npm.yml` — tag-driven npm publication of `@danmoisan/drm-copilot-mcp`, gated on the extension test matrix.
- `publish-extension.yml` — tag-driven publication of the VS Code extension to the Marketplace, gated on the extension test matrix; pull requests that touch the extension build and package without publishing.
- `npm-audit-gate.yml` — npm dependency audit gate.

### npm publish release procedure

- Trigger: push a git tag matching `mcp-server-v*` such as `mcp-server-v0.0.1`.
- Gate: the workflow runs the extension test matrix on Ubuntu and Windows before publish.
- Publish steps: install `packages/mcp-server` dependencies, run `prepack`, build `out/mcp-server.js`, then `npm publish --provenance --access public`.
- Credential: publication uses npm trusted publishing over OIDC (workflow permission `id-token: write`); no npm token secret is used.
- Release prerequisite: keep `packages/mcp-server/package.json` and `extensions/drm-harness/package.json` version values aligned before tagging.
- Idempotent publish: a step before publish runs `npm view` on the exact version; when that version already resolves, the publish step is skipped, so a re-run of the workflow does not fail on an existing version.
- Propagation: after publish, the workflow polls the registry for about 10 minutes. A version that is still not listed produces a warning, not a failure; a registry that lists a different version fails the job. The extension workflow, not this workflow, waits for the version before it publishes.
- Tag push: `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` pushes the `mcp-server-v<version>` tag and the `v<version>` tag without waiting for npm, then confirms that each publish workflow started and prints the run URL of each. When an earlier run pushed only the `mcp-server-v<version>` tag at the current commit, the script resumes and pushes the remaining tag; it stops when the release tag already exists or when the remote `mcp-server-v<version>` tag points at a different commit.

### VS Code extension release procedure

- Trigger: push a git tag matching `v*`.
- Gate: the extension test matrix runs before publish.
- npm gate: before the Marketplace publish step, `scripts/ci/Wait-PinnedMcpServerVersion.ps1` reads the MCP server version pinned in the bundled Codex configuration and polls `npm view` on that exact version every 60 seconds for up to 245 attempts (about four hours). The gate step has a 300-minute timeout and the job has a 330-minute timeout. The extension is not published until npm lists the pinned version.
- Gate-timeout recovery: when the gate fails, the Marketplace publish never ran. Wait until `npm view` lists the pinned version, then re-run the failed job of `publish-extension.yml`.
- Publish: the workflow builds and packages the extension with `@vscode/vsce` and publishes with `@vscode/vsce publish --oidc` using Marketplace Trusted Publishing, so no secret is required; the trust policy is configured in the Marketplace publisher management page.

## Policy and skills references

- Repository tone and policy: [AGENTS.md](AGENTS.md) (shared tone and guidance), [CLAUDE.md](CLAUDE.md), and `.github/instructions/`; `.github/copilot-instructions.md` holds Copilot-only text.
- Language-specific rules: [.claude/rules/](.claude/rules/) (Python, PowerShell, TypeScript, C#), scoped by file path.
- Skills taxonomy: [.agents/skills/README.md](.agents/skills/README.md) (the shared skill source), [.claude/skills/](.claude/skills/), and [.agents/skills/](.agents/skills/).
