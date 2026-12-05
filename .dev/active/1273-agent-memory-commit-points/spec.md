# agent-memory-commit-points (Spec)

- **Issue:** #1273
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-04
- **Status:** Draft
- **Version:** 0.2
- Work Mode: full-bug

Research: `.dev/active/1273-agent-memory-commit-points/research/research.2026-12-04T12-40.md` (sections 2 to 6 carry the design). Promoted record: `.dev/potential/promoted/2026-12-04-agent-memory-left-uncommitted.md`. The promoted record's `Status:` line names the folder `.dev/active/1273-agent-memory-left-uncommitted/`; the active folder is `.dev/active/1273-agent-memory-commit-points/`, and the plan corrects the record or notes the rename.

## Context

- Summary: agent memory notes written under `.claude/agent-memory/<agent>/` are never committed. They accumulate as uncommitted files in coordinator and child checkouts, block worktree cleanup, cannot be staged by a coordinator during an epic run because the pre-implementation gate classifies their staging as implementation, and the owner's instruction to commit them cannot be relayed through the owner-directives skill.
- Owner rule to deliver: agent memory notes are committed together with the work that produced them; when they are on a different branch or checkout than the work, they are committed periodically; they are never left uncommitted at the end of a stage.
- Observed environment: a destination repository running the pushed-down harness; `/epic-plan` followed by `/epic-run --fast` with manifest `child_ci: integration_only`.
- Customer impact and severity: High. Every destination that does not gitignore `.claude/agent-memory/` accumulates uncommitted files in every checkout an agent touches; fanned-in preparation worktrees and their branches cannot be removed; memory written in child worktrees is at risk of loss when a worktree is discarded.
- First observed: 2026-12-04, on the harness version current at that date.

## Repro & Evidence

- Steps to reproduce:
  1. Plan an epic with `/epic-plan` and run it with `/epic-run` in fast mode with `child_ci: integration_only`.
  2. Inspect `git status` in the coordinator checkout and in each child worktree.
  3. Run worktree cleanup on a child worktree recorded as `fanned_in`.
  4. In the coordinator checkout during the run, run `git add .claude/agent-memory/`.
  5. Give the owner instruction "commit the memories together with the work" and relay it through the owner-directives skill.
- Expected: memory notes are committed with the work at each stage; cleanup disposes of memory-only dirt without loss; the coordinator can stage memory notes; the instruction is recognized as a standing repository rule.
- Actual:
  1. After epic planning the coordinator checkout held 21 modified or untracked files under `.claude/agent-memory/`, and each child worktree held its own.
  2. Worktree cleanup refuses to remove a `fanned_in` worktree whose only uncommitted changes are `.claude/agent-memory/` files.
  3. `git add .claude/agent-memory/` in the coordinator checkout is denied: `PREIMPLEMENTATION_GATE_BLOCKED: ... the failed readiness predicate is 'merge-in-progress' ... a production path may be staged or edited only while a merge is in progress.`
  4. The owner-directives skill has a closed class set with no fitting class, so the instruction is recorded as `unclassified` and refused.
- Frequency: deterministic in a tracked-mode destination (one whose `.gitignore` does not ignore `.claude/agent-memory/`). This repository ignores the tree, so the uncommitted-file symptom does not appear here; the gate denial, cleanup refusal, and directive classification are reproducible here by Pester and bats fixtures.

## Scope & Non-Goals

- In scope:
  - Commit points for memory notes in the item `orchestrator` (preparation and execution modes) and in `epic-planner`, `epic-orchestrator`, `parallel-planner`, and `parallel-orchestrator`.
  - Classification-time exemption of the declared bookkeeping roots in the pre-implementation gate (Claude and Codex) and the diff-scope classifiers that currently treat memory paths as code.
  - A memory commit check with a privacy scan and ignore-mode detection.
  - A SubagentStop completion check for uncommitted memory.
  - Cleanup disposition for memory-only dirt (relocate, then discard).
  - The additive index pass at epic fan-in for `MEMORY.md` index files.
  - A standing-rule statement in the owner-directives skill and a new generated rule `agent-memory`.
  - Regenerated surfaces, mirrors, pack manifests, parity matrix, execution-environment brief, release note, and the statement for destinations with already-uncommitted notes.
- Out of scope / non-goals:
  - No edit to the files of issue #1272: `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`, and `.gitignore`.
  - No edit to the files of issue #723.
  - No change to `.gitignore`; this repository keeps ignoring `.claude/agent-memory/`.
  - No Codex SubagentStop twin of the completion check; the gap is stated in the execution-environment brief.
  - No change to where the runtime writes memory notes (the runtime controls that path).
  - No commit duty for workers (`atomic-executor` and every agent without a coordinating role keep writing notes only).
  - No extension of `resolve_additive_index_conflicts` to memory note files.
  - No `.gitattributes` `merge=union` entry.
  - No new Python file.
- Explicitly excluded: the push-down publisher's memory scope filter (`metadata.scope: general`), which is unchanged.

## Root Cause Analysis

Confirmed root causes, one per observed failure (research sections 1 to 3):

1. 21 uncommitted files per checkout: no skill or agent body defines a memory commit point. The preparation-mode commit and the review-records and runtime-tier commits are pathspec-scoped to the feature folder, so memory written during research, spec, plan, preflight, and review is never staged. Coordinators (`epic-planner`, `epic-orchestrator`, `parallel-planner`, `parallel-orchestrator`) commit only their own records. No completion check reports the residue.
2. Cleanup refuses fanned-in worktrees with memory-only dirt: `classify_dirt_entry` in `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_dirt_lib.sh` maps a memory note absent from `main` to `UNIQUE`, so `classify_worktree_dirt` reports `HAS_UNIQUE` and `clear_disposable_dirt` refuses (`REFUSED-UNIQUE`); `Get-PlannerWorktreeRemovalDecision` in `hook-planner-worktree-removal.ps1` refuses any non-empty status with `PLANNER_WORKTREE_DIRTY`.
3. `git add .claude/agent-memory/` denied with readiness predicate `merge-in-progress`: `Test-ImplementationCommand` classifies every structural `git add` and `git commit` as implementation; the issue #539 exemption `Test-ExemptOrchestrationStagingCommand` admits only the trees of `Get-OrchestrationBookkeepingTree`, which exclude `.claude/agent-memory/`. In the epic coordinator checkout `Get-OrchestrationEpicScopeDecision` runs first, `Get-EpicCommandLegReadinessFailure` returns `merge-in-progress`, and no epic-scope allowance admits memory paths, so the issue #1160 bookkeeping leg (single-feature branch only) is never reached.
4. Owner-directives closed class set has no fitting class: `.agents/skills/owner-directives/SKILL.md` does not distinguish a standing repository rule from an owner directive, so an instruction to follow a repository rule is classified `unclassified` and refused.

Affected components: `.claude/hooks/` and `.codex/hooks/` `enforce-orchestration-preimplementation-gate.ps1`, `enforce-orchestration-preimplementation-gate-helpers.ps1`, `enforce-orchestration-preimplementation-gate-bookkeeping.ps1`, `enforce-epic-merge-gate-review.ps1`, `hook-docs-only-diff.ps1`; `.claude/lib/review-verdict/ReviewVerdictEligibility.psm1`; `.claude/skills/cleanup-merged-worktrees/scripts/`; the orchestrate, epic-plan, epic-orchestrate, parallel-plan, parallel-orchestrate, cleanup-merged-worktrees, owner-directives, and execution-environment skills; the agent bodies of `orchestrator`, `epic-planner`, `epic-orchestrator`, `parallel-planner`, `parallel-orchestrator`.

## Proposed Fix

### Design summary (what changes where):

Design decisions (binding):

- **D-3 Coordinator commit targets.** Epic coordinators (`epic-planner`, `epic-orchestrator`) commit their checkout's memory on the integration branch `epic/<slug>-integration`, with each fan-in commit and at each halt or completion; the notes reach the trunk through the integration pull request. Parallel runs have no integration branch: `parallel-planner` and `parallel-orchestrator` commit memory on the run's plan branch `parallel/<slug>-plan` (with the manifest commit, at each halt, and in Run Closing substep 3), and the notes reach the trunk through the Run Closing records pull request. A standalone main session on the trunk checkout commits memory through the `documentationandmemories` consolidation branch and never commits to `main` directly. Rationale: every coordinator already owns exactly one non-trunk branch that lands through a reviewed pull request; adding no new branch keeps the landing path auditable.
- **D-4 Memory is not a production path.** `.claude/agent-memory/` is exempted at classification time in the pre-implementation gate (Claude and Codex) by extending `Test-ExemptOrchestrationStagingCommand` with an additional-tree parameter fed by the new `Get-OrchestrationBookkeepingDeclaredRoot`, reusing every issue #539 lexical rule. Only `git [-C <abs>] add [--] <paths>` and `git [-C <abs>] commit` with only `-m`, `--message`, `--trailer`, and `-- <paths>` are admitted; a pathless commit, `-a`, `--amend`, `-F`, and any operand outside the trees keep today's decision. The diff-scope classifiers `Get-EpicMergeGateReviewHeadState`, `Test-ReviewVerdictRecordsOnlyPath`, and `Get-DocsOnlyPathViolation` treat `.claude/agent-memory/` paths as records. Rationale: every other path classifier already treats the tree as non-production; a classification-time exemption covers epic scope, single-feature scope, and ready item worktrees with one rule and no new allowance; a helper that runs git internally was rejected because the gate would not see the command (research 2.4, rejected alternatives a to c).
- **D-5 Cleanup disposition is relocate-then-discard.** Memory-only dirt in a fanned-in worktree is relocated through the existing preserve mode to the memory home (the integration worktree for an epic preparation child, the `documentationandmemories` consolidation worktree otherwise), and apply mode clears it only after the relocated content is verified at the target. Rationale: committing in a worktree about to be removed leaves the notes on a dead branch; reporting only leaves the refusal in place; relocation keeps the notes and reuses the preserve mode's index handling and host-token scan.
- **D-6 Fan-in merge of memory files.** `resolve_additive_index_conflicts` is reused unchanged for `MEMORY.md` index files (default glob `**/MEMORY.md`). Note files are not passed to it: a note is free text with frontmatter, and a same-note edit/edit conflict is refused and handled by the existing conflict procedure. `.gitattributes` `merge=union` is rejected (lossy on removals, ignores duplicate link targets, would apply to notes). The additive index pass is added to epic-plan `## Preparation Fan-In` step 1 and to epic-orchestrate `## Merge-Conflict Handling (Fan-In)`. Until the installed extension carries the tool, today's procedure runs unchanged.
- **D-7 Privacy scan configuration.** A destination's configured privacy scan is the optional file `config/agent-memory.json` (schema version 1, exactly the keys `schema_version` and `privacy_patterns`), whose `privacy_patterns` value is a repository-relative path (no leading `/`, no `..`, forward slashes) to a pattern file in the push-down privacy schema version 1. The scan always applies a built-in baseline equal to the host-token set `cleanup-wt-host-tokens-v1` of `preserve_scan_host_tokens` (pattern ids HT1 to HT6), and when a pointer exists it also applies the pointed pattern file. This repository could point the file at `config/push-down-privacy-patterns.json`, but the pointer file is documented, not committed here. Rationale: a declarative pattern file executes no destination code; the built-in baseline protects a destination with no configuration; the new parser does not import `scripts/ci/PushDownPrivacyScan.psm1`, which destinations do not receive and which issue #1272 is editing.

Component summary:

1. Gate classification exemption (D-4).
2. Diff-scope classifiers (D-4).
3. Memory commit check module and entry point with privacy scan and ignore-mode detection (D-7).
4. SubagentStop completion check.
5. Cleanup disposition (D-5).
6. Procedure text: child and coordinator commit points (D-3), fan-in additive index pass (D-6), Run Closing path rule, remediation candidate rule.
7. Standing rule and owner-directives section; execution-environment brief.
8. Release note and destination statement.

### Boundaries and invariants to preserve:

- No general bypass: every staging command the exemption admits is visible to the gate as command text and satisfies the issue #539 lexical rules (no backslash, glob character, `..`, rooted path, or interpolation in an operand).
- The orchestrator issues `git add` and `git commit` itself; no helper stages or commits on its behalf.
- Commits never land directly on `main`.
- Workers do not commit.
- Commit points are stateless: no checkpoint key is added and no checkpoint validator changes. A privacy stop uses the existing halt fields.
- Ignored mode (`git check-ignore -q .claude/agent-memory/` exits 0 at the worktree root) makes every commit point a recorded no-op.
- The matched text of a privacy finding is never printed, logged, or written to evidence.
- Byte identity of the four-copy hook files (`.claude/hooks/`, `.codex/hooks/`, and both bundle copies) is preserved.
- File-size limits: `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` gains no line; `hook-epic-fan-in.ps1` and the Codex epic-scope file are not edited.
- Generated harness files change only through their sources and `scripts/harness-generation/Invoke-HarnessGeneration.ps1`.
- Committed files, tests, fixtures, and examples carry synthetic values only (for example `example-agent`, `/synthetic-worktrees/session`, `user@example.invalid`) and no absolute host path.

### Dependencies or blocked work:

- Issue #1272 edits the push-down privacy files concurrently; this change reads `config/push-down-privacy-patterns.json` read-only in one parity test and pins only pattern ids.
- `mcp__drm-copilot__resolve_additive_index_conflicts` (issue #1248) applies only after an extension and MCP package release that carries it is installed.
- Hooks fired for isolated subagents run the default branch's copies, so branch hook behavior is proven by Pester and bats, not by a live run.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

Group A, enforcement:

- `.claude/hooks/enforce-orchestration-preimplementation-gate-helpers.ps1` and `.codex/hooks/` twin plus bundle copies: optional `-AdditionalTree [string[]]` on `Test-ExemptOrchestrationStagingCommand`, passed through `Test-ExemptOrchestrationSegmentToken` to `Test-ExemptOrchestrationOperand`.
- `.claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1` and `.codex/hooks/` twin plus bundle copies: new `Get-OrchestrationBookkeepingDeclaredRoot`.
- `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` and `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` plus bundle copies: the existing index-0 line of `Test-ImplementationCommand` passes `-AdditionalTree (Get-OrchestrationBookkeepingDeclaredRoot)`.
- `.claude/hooks/enforce-epic-merge-gate-review.ps1` and `.codex/hooks/` twin plus bundle copies: `Get-EpicMergeGateReviewHeadState`.
- `.claude/hooks/hook-docs-only-diff.ps1` and `.codex/hooks/` twin plus bundle copies: `Get-DocsOnlyPathViolation`.
- `.claude/lib/review-verdict/ReviewVerdictEligibility.psm1` plus bundle copy: `Test-ReviewVerdictRecordsOnlyPath`.
- New `.claude/lib/agent-memory/AgentMemoryCommit.psm1` and `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1` plus bundle copies.
- New `.claude/hooks/validate-agent-memory-committed.ps1` plus bundle copy; `.claude/settings.json` plus bundle copy.
- `.claude/skills/cleanup-merged-worktrees/scripts/cleanup_worktrees_dirt_lib.sh` and `cleanup_worktrees_actions_lib.sh`, plus their `.agents` and bundle copies where `config/harness-parity-matrix.json` lists them; `hook-planner-worktree-removal.ps1` (optional detail).

Group B, procedure and documentation:

- `.claude/skills/orchestrate/SKILL.md` and `.agents/skills/orchestrate/SKILL.md` (both native).
- `.agents/skills/epic-plan/SKILL.md` (source; regenerate).
- `.claude/skills/epic-orchestrate/SKILL.md` and its `.agents` counterpart; `PINNED_FROZEN_SURFACE_HASHES` in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`.
- `.claude/skills/parallel-plan/SKILL.md`, `.claude/skills/parallel-orchestrate/SKILL.md`, `.claude/skills/cleanup-merged-worktrees/SKILL.md`, and their `.agents` copies.
- Agent sources for `orchestrator`, `epic-planner`, `epic-orchestrator` under `scripts/harness-generation/sources/agents/` (regenerate); native `.claude/agents/parallel-planner.md` and `.claude/agents/parallel-orchestrator.md`.
- `.agents/skills/owner-directives/SKILL.md` (source; regenerate).
- New `scripts/harness-generation/sources/rules/agent-memory.md` and `agent-memory.json` (regenerate to `.claude/rules/agent-memory.md`, `.agents/skills/agent-memory/SKILL.md`, `.github/instructions/agent-memory.instructions.md`).
- `.agents/skills/execution-environment/SKILL.md` (source) and its copies `.claude/skills/execution-environment/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`, `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`.
- `config/harness-parity-matrix.json`; `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and the Codex `core.json` where a Codex file changes; `extensions/drm-copilot/CHANGELOG.md`.

Not edited: `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`, `.gitignore`, `.claude/hooks/hook-epic-fan-in.ps1`, the Codex epic-scope file, `config/file-size-baseline.json`.

#### Functions/classes/CLI commands impacted:

- `Test-ExemptOrchestrationStagingCommand`, `Test-ExemptOrchestrationSegmentToken`, `Test-ExemptOrchestrationOperand`, `Test-ImplementationCommand`, new `Get-OrchestrationBookkeepingDeclaredRoot`.
- `Get-EpicMergeGateReviewHeadState`, `Test-ReviewVerdictRecordsOnlyPath`, `Get-DocsOnlyPathViolation`.
- New module functions in `AgentMemoryCommit.psm1` (status parsing, ignore-mode decision, pointer validation, pattern parsing for kinds `regex` and `git-user-name` with the `noreply` allow rule, matching); new entry point `Invoke-AgentMemoryCommitCheck.ps1`.
- New hook `validate-agent-memory-committed.ps1` using `Resolve-SubagentStopTargetWorktree`.
- `classify_dirt_entry`, `classify_worktree_dirt`, `clear_disposable_dirt`, `remove_worktree`; `Get-PlannerWorktreeRemovalDecision` (detail only).

#### Data flow and validation changes:

Commit point sequence (every commit point in every committing stage):

1. The orchestrator runs `Invoke-AgentMemoryCommitCheck.ps1` for the worktree it commits.
2. The check determines the mode. Ignored mode returns `mode: ignored` with empty `paths`; the orchestrator records "ignored, nothing to commit" and continues.
3. Tracked mode: the check lists changed and untracked paths under `.claude/agent-memory/`, reads `config/agent-memory.json` if present, validates it and the pointed pattern file, and scans the listed files with the baseline and the pointed patterns, before anything is staged.
4. On success the orchestrator issues `git add -- <paths>` and includes the paths in the stage commit (a pathspec commit `git commit -m '<msg>' -- <feature paths> <memory paths>` or a stage commit already allowed by a ready checkpoint).
5. On a finding the orchestrator stages nothing for that commit point and halts under the existing halt procedure.

Child commit points (item `orchestrator`, research 3.1):

| Stage | Preparation mode | Execution mode |
|---|---|---|
| Research, spec, plan, preflight fixes | Memory paths added to the post-preflight preparation commit | Memory paths added to the runtime-tier evidence commit before planning |
| Task execution | Not applicable | Pre-Feature-Review Commit, with the checked path list in place of implicit `git add -A` inclusion |
| Review and records | Not applicable | Review-records commit |
| Remediation | Not applicable | Pre-R4 commit; a change set holding only memory paths is not a remediation candidate |
| Before merge | Not applicable | Stage-timing commit |
| Halt (any `blocked_reason`) | Commit before stopping | Commit before stopping |

Coordinator commit points (D-3, research 3.2): `epic-planner` before each fan-in merge and at halt or completion; `epic-orchestrator` with each status-document or sync commit, after each child merge, and at halt or completion; `parallel-planner` with the manifest commit; `parallel-orchestrator` at each halt and in Run Closing substep 3. The Run Closing check that `git diff --name-only origin/main...HEAD` lists only `docs/` paths, and the invariant in `## Parallel Manifest Consumption`, name `.claude/agent-memory/` as the one other permitted tree.

Cleanup flow (D-5): `classify_dirt_entry` returns `AGENT_MEMORY` for an entry under `.claude/agent-memory/`; `classify_worktree_dirt` emits `DIRTSUM|<path>|MEMORY_ONLY|<detail>` when every entry has that verdict; report mode names each file; preserve mode relocates the notes to the memory home; apply mode clears the `AGENT_MEMORY` entries and retries the non-forced removal only after a verified preserve record shows the relocated content at the target.

#### Error handling and logging updates:

- Commit check exit codes: 0 with JSON on success; 3 with one line per finding `AGENT_MEMORY_PRIVACY_FINDING: <relative path> <pattern id>`; 2 with `AGENT_MEMORY_PRIVACY_CONFIG_INVALID: <detail>` for an invalid pointer or pattern file. Exit 2 and exit 3 are both stops, never a pass.
- Stop hook: `AGENT_MEMORY_UNCOMMITTED: <n> file(s): <first paths>` blocks; `AGENT_MEMORY_CHECK_UNAVAILABLE: <detail>` on stderr and allow when git fails; report and allow when `stop_hook_active` is true.
- Cleanup: refusal without a verified preserve record keeps the existing refusal action line.

#### Rollback/feature-flag considerations (if applicable):

- A destination disables the gate exemption by committing `config/preimplementation-gate.json` with `bookkeeping_roots: []` (existing issue #1160 control).
- Reverting the single pull request restores the prior behavior; no data migration is involved.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:

- `Invoke-AgentMemoryCommitCheck.ps1` input: the worktree root (repository-relative output paths only). Success output: JSON object with `mode` (`tracked` or `ignored`), `paths` (array of repository-relative memory paths to stage), and `scan` (object with `pattern_source` and `result`).
- `config/agent-memory.json`: `{ "schema_version": 1, "privacy_patterns": "<repository-relative path>" }`; any other key, another schema version, a leading `/`, a `..` segment, or a backslash is invalid.
- Pattern file: push-down privacy schema version 1, kinds `regex` and `git-user-name`, `allow` rule `noreply`; an unknown kind or key is invalid.

#### Required configuration keys and defaults:

- `config/agent-memory.json` is optional; absent means the baseline host-token set only.
- `config/preimplementation-gate.json` `bookkeeping_roots` (existing); absent means `[".claude/agent-memory/"]`, invalid means an empty declared-root list.
- `additive_index_paths` in `config/blast-radius.json` (existing); default glob `**/MEMORY.md`.

#### Backward-compatibility expectations:

- Every staging command the exemption does not admit keeps today's decision and deny text.
- Checkpoints, validators, and checkpoint schemas are unchanged.
- Repositories in ignored mode see no behavior change beyond recorded no-op lines.
- Without the installed additive index tool, fan-in runs today's procedure.

#### Performance constraints (latency/throughput/memory):

- The stop hook runs one bounded `git status` call per stop; the commit check reads only the memory files that would be staged.

## Assumptions, Constraints, Dependencies

- Assumptions: the runtime writes memory under the session project root, so isolated agents write into their own worktree and non-isolated agents into the coordinator checkout (observed, not verified from runtime source). Codex agents do not write agent memory.
- Constraints: no new Python; PowerShell or bash for hooks and libraries; TypeScript only for MCP and extension surfaces; enforcement hooks do not invoke Python; the Claude gate file is near its 500-line cap; the Codex `hook-epic-fan-in.ps1` is at its 500-line limit.
- External dependencies: installed extension release for `resolve_additive_index_conflicts`; issue #1272 for the privacy files.

## Data / API / Config Impact

- User-facing changes: new stop-hook block code, new commit-check exit codes, new cleanup verdict `AGENT_MEMORY` and aggregate `MEMORY_ONLY`.
- Data or migration: destinations with already-uncommitted memory follow the destination statement in the release note.
- Logging: new reason codes listed under error handling.
- Compatibility: new optional destination config `config/agent-memory.json` (schema version 1).

## Test Strategy

- Pester (run through the parallel test-execution launcher; targeted selections at tasks and phase gates, full suite only at the Phase 0 baseline and in the final QA loop):
  - Gate classification and refusal cases in `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Tests.ps1`, `enforce-orchestration-preimplementation-gate.Classification.Cases.ps1`, `enforce-orchestration-preimplementation-gate.EpicFanIn.Tests.ps1`, and their Codex twins under `tests/scripts/codex-hooks/`.
  - Parity in `enforce-orchestration-preimplementation-gate-bookkeeping.Parity.Tests.ps1` and `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`.
  - Review head currency in `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1`; records-only in `tests/scripts/claude-lib/review-verdict/ReviewVerdictEligibility.PullRequest.Tests.ps1`; docs-only in `tests/scripts/claude-hooks/hook-docs-only-diff.Tests.ps1` and `hook-docs-only-diff.MergeExemption.Tests.ps1`.
  - New `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1`, `tests/scripts/claude-lib/agent-memory/Invoke-AgentMemoryCommitCheck.Tests.ps1`, and `tests/scripts/claude-hooks/validate-agent-memory-committed.Tests.ps1`, with injected git and file seams.
  - Contract suites: `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1`, `concurrent-review-skill-contract.Tests.ps1`, `hook-dependency-guard-completeness.Tests.ps1`, `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.
- Bats: new `tests/shell/test_cleanup_worktrees_dirt_agent_memory.bats` plus cases in `test_cleanup_worktrees_dirt_classify.bats`, `test_cleanup_worktrees_dirt_clear.bats`, and `test_cleanup_worktrees_preserve.bats`.
- Jest: one case in `extensions/drm-copilot/test/lib/additive-index/additive-index-union.test.ts` using the in-memory git fake of `additive-index-fakes.ts`.
- Python contract tests (existing, not new Python): `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, the pack-manifest completeness tests, `test_push_down_pack_manifest_dependency_closure.py`, `test_claude_rules_frontmatter.py`, `test_parallel_orchestrator_surface_contracts.py`.
- Edge and negative cases: pathless commit, `-a`, `--amend`, `-F`, operand outside the trees, backslash, glob, `..`, rooted path, interpolation, the memory root itself as an operand, invalid pointer, unknown pattern kind, extra config key, git failure in the stop hook, `stop_hook_active`, preserve record missing or unverified, same-note edit/edit conflict.
- Test data: synthetic values only; no temporary files; no real repository; no read of `.claude/agent-memory/` in any test; forward-slash synthetic roots and `Join-Path` for the Linux hook-suite job.
- Coverage: line coverage of at least 85% on the new module, entry point, and stop hook; no reduction on changed lines.
- Toolchain: format, lint, type check where applicable, architecture checks, unit tests, contract checks, integration in CI, per the mandatory toolchain loop.

## Acceptance Criteria

Group A, enforcement:

- [x] AC-01: `Test-ExemptOrchestrationStagingCommand` accepts an optional `-AdditionalTree` parameter and, with `-AdditionalTree (Get-OrchestrationBookkeepingDeclaredRoot)`, classifies `git add -- .claude/agent-memory/example-agent/MEMORY.md`, `git -C /synthetic-worktrees/session add -- <memory path>`, and `git commit -m '<msg>' -- <memory path>` as exempt. Verified by new cases in `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-bookkeeping.Tests.ps1` and the Codex twin suite.
- [x] AC-02: The same exemption keeps today's decision for a pathless `git commit`, `git commit -a`, `git commit --amend`, `git commit -F <file>`, any operand outside the issue #539 trees and the declared roots, and operands carrying a backslash, glob character, `..` segment, rooted path, or interpolation. Verified by refusal cases in the same suites.
- [x] AC-03: `Get-OrchestrationBookkeepingDeclaredRoot` returns the configured `bookkeeping_roots` for a valid `config/preimplementation-gate.json`, `[".claude/agent-memory/"]` when the file is absent, and an empty list for an invalid file. Verified by cases in `enforce-orchestration-preimplementation-gate-bookkeeping.Tests.ps1` with an injected config-text seam.
- [x] AC-04: Staging of a memory path is allowed in epic scope with readiness failure `merge-in-progress` (the reported repro), in the single-feature branch without a checkpoint, and in a ready item worktree. Verified by cases in `enforce-orchestration-preimplementation-gate.EpicFanIn.Tests.ps1`, `enforce-orchestration-preimplementation-gate.Classification.Cases.ps1`, and their Codex twins.
- [x] AC-05: In `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` and `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` the only change is the existing index-0 line of `Test-ImplementationCommand`, and neither file gains a line. Mechanical check: `git diff --numstat main...HEAD` on each file reports equal added and removed counts, and the changed line is the index-0 line.
- [x] AC-06: The helpers, bookkeeping, review-guard, and docs-only hook files stay byte-identical across `.claude/hooks/`, `.codex/hooks/`, and both bundle copies. Verified by `enforce-orchestration-preimplementation-gate-bookkeeping.Parity.Tests.ps1` and `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1`.
- [x] AC-07: `Get-EpicMergeGateReviewHeadState` keeps the head `Current` when the only paths changed after the reviewed head lie under `.claude/agent-memory/`, and still returns `Stale` for any other non-records path. Verified by cases in `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1`.
- [x] AC-08: `Test-ReviewVerdictRecordsOnlyPath` returns true for a `.claude/agent-memory/` path and false for a production path. Verified by cases in `tests/scripts/claude-lib/review-verdict/ReviewVerdictEligibility.PullRequest.Tests.ps1`.
- [x] AC-09: `Get-DocsOnlyPathViolation` reports no violation for `.claude/agent-memory/` paths, so a records pull request carrying memory keeps exemptions E7 and M9, and still reports a violation for other non-docs paths. Verified by cases in `tests/scripts/claude-hooks/hook-docs-only-diff.Tests.ps1` and `hook-docs-only-diff.MergeExemption.Tests.ps1`.
- [x] AC-10: `.claude/lib/agent-memory/AgentMemoryCommit.psm1` and `.claude/lib/agent-memory/Invoke-AgentMemoryCommitCheck.ps1` exist with injectable git and file seams, and neither imports `scripts/ci/PushDownPrivacyScan.psm1`. Verified by `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1` and a mechanical check that `Select-String -Pattern 'PushDownPrivacyScan'` finds no match in `.claude/lib/agent-memory/`.
- [x] AC-11: In ignored mode (injected `git check-ignore` exit 0) the check exits 0 with JSON `mode: ignored` and empty `paths`; in tracked mode it exits 0 with JSON `mode: tracked`, the changed and untracked memory paths in `paths`, and a `scan` object with `pattern_source` and `result`. Verified by `Invoke-AgentMemoryCommitCheck.Tests.ps1`.
- [x] AC-12: The scan always applies the built-in baseline equal to the host-token set `cleanup-wt-host-tokens-v1` and, when `config/agent-memory.json` points at a valid pattern file, also applies that file (kinds `regex` and `git-user-name`, `noreply` allow rule). Verified by `AgentMemoryCommit.Tests.ps1` cases with and without a pointer, and by a parity case comparing the baseline ids with the ids of `preserve_scan_host_tokens`.
- [x] AC-13: On a finding the check exits 3, prints `AGENT_MEMORY_PRIVACY_FINDING: <relative path> <pattern id>` per finding, never prints the matched text, and invokes no git staging seam. Verified by `Invoke-AgentMemoryCommitCheck.Tests.ps1` asserting the output lines, the absence of the synthetic matched value (for example `user@example.invalid`) from all output, and zero calls to the staging seam.
- [x] AC-14: An invalid `config/agent-memory.json` (extra key, other schema version, leading `/`, `..` segment, backslash) or an invalid pattern file (unknown kind or key, other schema version) makes the check exit 2 with `AGENT_MEMORY_PRIVACY_CONFIG_INVALID:`. Verified by `AgentMemoryCommit.Tests.ps1` negative cases.
- [x] AC-15: A parity test parses this repository's `config/push-down-privacy-patterns.json` read-only with the new parser and its pattern ids equal those returned by `ConvertFrom-PushDownPrivacyPatternText`. Verified by a case in `AgentMemoryCommit.Tests.ps1`; mechanical check that `git diff main...HEAD --name-only` lists none of `scripts/ci/PushDownPrivacyScan.psm1`, `config/push-down-privacy-patterns.json`, `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts`, `.gitignore`.
- [x] AC-16: `.claude/hooks/validate-agent-memory-committed.ps1` is registered in `.claude/settings.json` and its bundle copy as a SubagentStop hook with matcher `orchestrator|epic-orchestrator|parallel-orchestrator|epic-planner|parallel-planner`. Verified by a registration case in `tests/scripts/claude-hooks/validate-agent-memory-committed.Tests.ps1` and by `test_push_down_pack_manifest_dependency_closure.py`.
- [x] AC-17: The stop hook resolves the worktree with `Resolve-SubagentStopTargetWorktree` (falling back to the payload `cwd`) and blocks with `AGENT_MEMORY_UNCOMMITTED: <n> file(s): <first paths>` when `.claude/agent-memory/` changes remain uncommitted. Verified by `validate-agent-memory-committed.Tests.ps1` with an injected git seam.
- [x] AC-18: The stop hook produces no output in ignored mode, reports `AGENT_MEMORY_CHECK_UNAVAILABLE:` on stderr and allows when git fails, and reports and allows when `stop_hook_active` is true. Verified by `validate-agent-memory-committed.Tests.ps1`.
- [x] AC-19: `classify_dirt_entry` returns `AGENT_MEMORY` for an entry under `.claude/agent-memory/`, and `classify_worktree_dirt` emits `DIRTSUM|<path>|MEMORY_ONLY|<detail>` when every entry has that verdict, while mixed dirt keeps its prior aggregate. Verified by `tests/shell/test_cleanup_worktrees_dirt_agent_memory.bats` and `test_cleanup_worktrees_dirt_classify.bats`.
- [x] AC-20: For `MEMORY_ONLY` dirt, preserve mode relocates the notes and their `MEMORY.md` index lines to the memory home (the integration worktree for an epic preparation child, the `documentationandmemories` consolidation worktree otherwise), and apply mode clears the entries and retries the non-forced removal only after a verified preserve record shows the content at the target. Verified by bats cases in `test_cleanup_worktrees_dirt_agent_memory.bats` and `test_cleanup_worktrees_preserve.bats`.
- [x] AC-21: Apply mode refuses to clear `AGENT_MEMORY` entries when no verified preserve record exists, with the existing refusal action line. Verified by a bats case in `test_cleanup_worktrees_dirt_clear.bats`.
- [x] AC-22: When every status entry of a planner worktree is a memory path, the `PLANNER_WORKTREE_DIRTY` detail names those paths. Verified by a Pester case for `Get-PlannerWorktreeRemovalDecision`.
- [x] AC-23: The cleanup changes are bash only; no new Python file is added by the change. Mechanical check: `git diff main...HEAD --name-only --diff-filter=A` lists no `.py` file.

Group B, procedure and documentation:

- [x] AC-24: `.claude/skills/orchestrate/SKILL.md` and `.agents/skills/orchestrate/SKILL.md` define a memory commit point, using `Invoke-AgentMemoryCommitCheck.ps1` and an orchestrator-issued `git add -- <paths>`, in each committing stage: research, spec, plan, and preflight fixes (preparation commit in preparation mode; runtime-tier evidence commit in execution mode), task execution (Pre-Feature-Review Commit), review records, pre-R4 remediation, the stage-timing commit, and every halt. Verified by new assertions in an orchestrate skill-text contract test.
- [x] AC-25: The orchestrate skills state that a pre-R4 change set holding only `.claude/agent-memory/` paths is not a remediation candidate. Verified by the same skill-text contract test.
- [x] AC-26: `.agents/skills/epic-plan/SKILL.md` (regenerated to `.claude/skills/epic-plan/SKILL.md`) and `.claude/skills/epic-orchestrate/SKILL.md` define coordinator commit points on the integration branch with each fan-in commit and at each halt or completion, and forbid a direct commit to the trunk. Verified by skill-text contract assertions and `HarnessGeneration.RepoGate.Tests.ps1`.
- [x] AC-27: `.claude/skills/parallel-plan/SKILL.md` and `.claude/skills/parallel-orchestrate/SKILL.md` define coordinator commit points on `parallel/<slug>-plan` (manifest commit, each halt, Run Closing substep 3), and the Run Closing path check and the `## Parallel Manifest Consumption` invariant name `.claude/agent-memory/` as the other permitted tree. Verified by `test_parallel_orchestrator_surface_contracts.py` and skill-text assertions.
- [x] AC-28: A standalone trunk main session commits memory through the `documentationandmemories` consolidation branch, stated in the orchestrate and cleanup-merged-worktrees skills. Verified by `tests/scripts/claude-hooks/cleanup-merged-worktrees.SkillText.Tests.ps1` and the orchestrate skill-text assertions.
- [x] AC-29: Every commit point states that ignored mode records "ignored, nothing to commit" and continues, and that a privacy finding or invalid configuration stages nothing and halts. Verified by skill-text assertions in the orchestrate, epic, and parallel contract tests.
- [x] AC-30: epic-plan `## Preparation Fan-In` step 1 and epic-orchestrate `## Merge-Conflict Handling (Fan-In)` include the additive index pass through `mcp__drm-copilot__resolve_additive_index_conflicts` for `MEMORY.md` index files, state that note files are not passed to it and that a same-note conflict follows the existing conflict procedure, and state that today's procedure runs unchanged until the installed extension carries the tool. Verified by skill-text assertions.
- [x] AC-31: `PINNED_FROZEN_SURFACE_HASHES` in `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` is updated in the same change for `.claude/skills/epic-orchestrate/SKILL.md` and `.claude/agents/epic-orchestrator.md`, and `.claude/agents/epic-orchestrator.md` does not contain the token `owner-directives`. Verified by `test_parallel_orchestrator_surface_contracts.py` and `owner-directives-skill-contract.Tests.ps1` (test S12).
- [x] AC-32: `extensions/drm-copilot/test/lib/additive-index/additive-index-union.test.ts` contains a case with two memory index branches, built with the in-memory git fake of `additive-index-fakes.ts`, that asserts both new entries survive and the duplicate link target is dropped; `resolve_additive_index_conflicts` source is unchanged. Verified by the Jest run and a mechanical check that `git diff main...HEAD --name-only` lists no file under `extensions/drm-copilot/src/lib/additive-index/`.
- [x] AC-33: No `.gitattributes` `merge=union` entry is added. Mechanical check: `git diff main...HEAD -- .gitattributes` is empty.
- [x] AC-34: The agent bodies of `orchestrator`, `epic-planner`, and `epic-orchestrator` (through their sources under `scripts/harness-generation/sources/agents/`) and the native `.claude/agents/parallel-planner.md` and `.claude/agents/parallel-orchestrator.md` state the agent's memory commit duty and its commit target. Verified by agent-text assertions and `HarnessGeneration.RepoGate.Tests.ps1`.
- [x] AC-35: `.agents/skills/owner-directives/SKILL.md` (regenerated to `.claude/skills/owner-directives/SKILL.md`) contains the section `## Standing Repository Rules` with the text of research section 3.7, placed after `## Framing (normative)`, the class set is unchanged, and every token required by `tests/scripts/claude-runtime/owner-directives-skill-contract.Tests.ps1` is present. Verified by that suite with a new assertion for the section.
- [x] AC-36: The new rule source `scripts/harness-generation/sources/rules/agent-memory.md` and its `agent-memory.json` descriptor, with `paths:` scope `.claude/agent-memory/**`, state the owner rule and render to `.claude/rules/agent-memory.md`, `.agents/skills/agent-memory/SKILL.md`, and `.github/instructions/agent-memory.instructions.md`. Verified by `test_claude_rules_frontmatter.py` and `HarnessGeneration.RepoGate.Tests.ps1`.
- [x] AC-37: `scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` reports no drift, and `scripts/dev_tools/generate_codex_agent_variants.py --check` passes. Mechanical check: both commands exit 0 on the final head.
- [x] AC-38: The execution-environment brief source `.agents/skills/execution-environment/SKILL.md` carries bullets for the classification-time memory exemption, the stop hook, the commit check, and the Codex gap (no Codex stop-hook twin), and its copies `.claude/skills/execution-environment/SKILL.md`, `extensions/drm-copilot/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`, and `extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` are byte-identical to it. Verified by the mirror contract tests named in `## Contract Tests That Pin Mirrored Files`.
- [x] AC-39: Every changed or new `.claude/` and `.codex/` file has its bundle copy, `config/harness-parity-matrix.json` lists the new hook, library, and rule files, and the pack manifests list the new files. Verified by `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, the pack-manifest completeness tests, and `test_push_down_pack_manifest_dependency_closure.py`.
- [x] AC-40: `extensions/drm-copilot/CHANGELOG.md` carries a push-down release note for issue #1273 that includes the destination statement: run the commit check once in each checkout; commit tracked-mode notes on the checkout's own non-trunk branch, or through the `documentationandmemories` consolidation branch on the trunk checkout; resolve any privacy finding before committing; ignored-mode destinations need no action. It also documents the `config/agent-memory.json` schema. Verified by inspection of the changelog entry during review and a mechanical check that `config/agent-memory.json` is not added in this repository.
- [x] AC-41: No committed file, test, fixture, or example added or changed by this work contains personal data, a destination-specific name, or an absolute host path. Verified by the review checklist and a scan of the diff with the host-token baseline of the new module.
- [ ] AC-42: The full toolchain loop (format, lint, type check, architecture checks, unit tests, contract checks, integration in CI) passes on the final head, with line coverage of at least 85% on `AgentMemoryCommit.psm1`, `Invoke-AgentMemoryCommitCheck.ps1`, and `validate-agent-memory-committed.ps1`, and no coverage reduction on changed lines. Verified by the final QA evidence under `.dev/active/1273-agent-memory-commit-points/evidence/` and the green `CI Required Gate`.

## Risks & Mitigations

- Review re-entry: without the records-only extension every review pass that writes memory stales its own head. Mitigation: AC-07 and AC-08.
- Cycle accounting: a memory-only pre-R4 change set would consume a remediation attempt. Mitigation: AC-25.
- Four-copy byte identity and file-size limits: the Codex `hook-epic-fan-in.ps1` is at 500 lines, the Codex epic-scope file and the Claude gate are near the cap. Mitigation: neither fan-in nor epic-scope file is edited; the Claude gate changes one existing line (AC-05); new logic goes into the helpers, bookkeeping, and new modules; parity suites (AC-06).
- Reviewer reads the exemption as a general bypass. Mitigation: the exemption reuses every issue #539 lexical rule and refusal cases cover each excluded shape (AC-02).
- Hooks for isolated subagents run the default branch's copies, so branch behavior is proven by Pester and bats, not by a live run.
- The installed `resolve_additive_index_conflicts` applies only after an extension release; until then the fan-in procedure is unchanged.
- Concurrent edits by issue #1272 to the privacy files. Mitigation: those files are not edited; only pattern ids are pinned (AC-15).
- Notes in a child worktree of an ignored-mode repository are deleted with the worktree on removal; this is pre-existing and is stated as a known limitation in the cleanup skill.
- Coverage shortfall on new modules if git or file I/O is not behind seams. Mitigation: injectable scriptblocks; entry point holds only wiring.
- Pre-existing local-only failures can be misread as regressions: the bundle-parity test that reads gitignored state (issue #510), PoshQC MCP results that carry no output, tests that read gitignored `artifacts/`, and Linux-only failures from drive-letter fixtures. Mitigation: confirm against CI before acting.

## Rollout & Follow-up

- Implementation outline (one pull request on the `large` route):
  - Group A, enforcement:
    1. Gate classification exemption (helpers, bookkeeping, both gates; four-copy parity) with Pester cases for each admitted and refused shape in epic scope, single-feature scope without a checkpoint, and a ready item worktree.
    2. Diff-scope classifiers (review head currency, verdict records-only, docs-only diff) with parity where applicable.
    3. Memory commit check (module and entry point, privacy scan, ignore-mode detection); `config/agent-memory.json` schema documented, not committed.
    4. Completion stop hook, `settings.json` registration, bundle copy, `core.json` listing.
    5. Cleanup disposition (`AGENT_MEMORY`, `MEMORY_ONLY`, preserve-then-clear) with bats tests.
  - Group B, procedure and documentation:
    6. Procedure text in the orchestrate, epic-plan, epic-orchestrate (with digest update), parallel-plan, parallel-orchestrate, and cleanup skills, and in the agent bodies.
    7. Standing rule `agent-memory` and the owner-directives `## Standing Repository Rules` section; execution-environment brief bullets.
    8. Release note in `extensions/drm-copilot/CHANGELOG.md` with the destination statement.
- Post-fix: destinations receive the change through a push-down refresh after the extension release; the additive index pass at epic fan-in becomes active once the installed extension carries the tool.
- Links: issue #1273; research `.dev/active/1273-agent-memory-commit-points/research/research.2026-12-04T12-40.md`; related issues #539, #1160, #1248, #1272, #1026, #1136.
