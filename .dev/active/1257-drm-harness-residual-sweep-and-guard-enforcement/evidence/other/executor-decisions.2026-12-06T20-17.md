# Executor Decisions - Issue #1257

Timestamp: 2026-12-06T20-17
Command: none (decision record; append-only)
EXIT_CODE: 0
Output Summary: Plan-to-delivery deviations and autonomous decisions recorded during S5 execution of plan.2026-11-28T21-25.md.

## Decisions

- D-EX-1 (P0-T1, branch): the plan states execution on the integration branch. Execution runs on the child branch `feature/drm-harness-residual-sweep-and-guard-enforcement-1257`, created from the integration tip (HEAD equals the merge base with `origin/epic/drm-harness-rename-integration` at start). The orchestrator merges the child into the integration branch in fast mode. Scope diffs use that merge base.
- D-EX-2 (P0-T1, tool parameters): the delivered tool adds `-Repository`; it is not used (the default `gh` repository resolution applies to the read-only `gh issue view` lookups).
- D-EX-3 (P0-T1, extension folder): the extension folder is `extensions/drm-harness/` as delivered by #1256; every plan path under `extensions/drm-copilot/` is read at `extensions/drm-harness/`.
- D-EX-4 (environment): the worktree had no Poetry environment and no `node_modules`; `env -u VIRTUAL_ENV poetry install` was run once from the worktree root (environment confirmed inside the worktree), and `npm ci` was run for the root, `extensions/drm-harness`, and `packages/mcp-server` manifests. Neither changes a tracked file.
- D-EX-5 (process): no push, no PR, no CI dispatch (fast mode, `child_ci: integration_only`); the orchestrator pushes.

## Appended 2026-12-06T20-49

- D-EX-6 (P1-T1, report fields): the two dry-run reports are the tool's unmodified output and carry no `Timestamp:`/`Command:`/`EXIT_CODE:` fields; the commands and exit codes of both runs are recorded in `evidence/other/halt-check.2026-12-06T20-49.md`.
- D-EX-7 (P1-T2, condition 3): the helper first reported a count mismatch on one file. Investigation with the tool's own `Find-ProductRenameOccurrence` showed a report-count defect (case-insensitive `[ordered]@{}` counts in `Invoke-ProductRenameRewrite`), not an X-1 rewrite. The helper was extended to (a) verify that each X-1 value count is unchanged by the tool rewrite and (b) explain a mismatch by the case-variant key collapse. Decision (recommended option, autonomous mode): condition 3 PASS, outcome PASS, finding F-1257-1 reported to the orchestrator for the tool child; no tool change and no hand edit.

## Appended 2026-12-06T20-56

- D-EX-8 (P2-T1, staging): the apply output was staged with a pathspec-limited `git add -A -- <top-level paths>` instead of an explicit `git add -- <paths>` list. `git status --porcelain` before it listed only the 116 tool-changed paths and no untracked path, so the staged set equals the tool output (verified: 116 rows, 112 M and 4 R, each in the dry-run report). Later commits use explicit `git add -- <paths>`.
- D-EX-9 (P2-T1, ledger chain): ProcessReductionChain.Ledger.Tests.ps1 PRC-LEDGER-CHAIN-HOLDS and PRC-LEDGER-SUBCHAIN-HOLDS still fail after the apply (they also failed at the Phase 0 baseline). The remaining error is the pinned-hash text of tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py quoted by ledger entries 0017, 0015, and patch 0010, which #1252 re-baselined (`RE-BASELINED by issue #1252`) without a ledger later-landing record. Decision (plan Test Plan rule): not hand-fixed; reported as finding F-1257-2 for the remediation loop and recorded as pending integration.

## Appended 2026-12-06T21-18

- D-EX-10 (P3-T1, zero-change run): the whole-tree dry run reports one file, `extensions/drm-harness/CHANGELOG.md` (release surface, 10 occurrences), which keeps the old names as release history and is excluded from enforcement by the release marker's `exclude` glob, not by tool data. Decision (recommended option, autonomous mode): treat the zero-change condition as met for every path outside the marker-excluded changelog, proceed to the markers, and report finding F-1257-3 (tool-data exclusion gap) to the orchestrator. Execution is past preflight, so the run does not block.

## Appended 2026-12-06T21-49

- D-EX-11 (P4-T2, final Pester gate): the gate ran and its artifact is written; its acceptance "zero failures" is not met because the two ProcessReductionChain.Ledger.Tests.ps1 cases (F-1257-2) still fail. They also failed at the Phase 0 baseline, so there is no new failure and no coverage drop. The plan's own Test Plan routes a ledger replay failure to reporting, not to a hand fix, so the executor cannot clear it inside this plan. Decision: the task is checked off as executed with its failure recorded; the final QC aggregate `EXIT_CODE` is 1 and the outcome is not PASS, so the orchestrator's remediation loop decides F-1257-2 before merge.
- D-EX-12 (coverage): `scripts/dev-tools/Enter-DrmHarnessShell.ps1` (renamed by the tool from Enter-DrmCopilotShell.ps1) has 0/6 lines covered, below the 85% line threshold, unchanged from the baseline (0/6). The only change to it is the tool's name-token rewrite; covering it needs a test seam in production code, which this plan does not include. Recorded as finding F-1257-4 (pre-existing, no regression).
