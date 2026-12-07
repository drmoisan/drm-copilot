# 0017: Epic fast mode

## Summary

reduction: 0017
Date: 2026-11-28
Issue: #1246
Merge commit: pending (PR #1246)

Adds an opt-in fast mode for epics. Under fast mode an epic child records its final-QC evidence and a concurrent review, pushes its branch, and opens no pull request; the epic orchestrator merges the pushed child head into the integration branch directly with `git merge --no-ff`, after the direct-merge leg of the epic merge gate verifies the #1233 `local_qc_gate` record and the review at that head. The reduction removes the child pull request, the child `pr_gate`, and the child pr-author receipt for fast-mode children. The integration pull request to `main` is unchanged and still requires a green `CI` run. Fast mode is off by default.

## Reason and Evidence

The owner instruction, verbatim (2026-11-28): "For epics specifically, there should be a toggle for fast mode. In fast mode, CI should not be required into the integration branch. only the final merge into main should require CI."

Owner decision 2026-11-28 (binding): fast mode means no child pull requests. The child records final-QC evidence and a concurrent review, pushes its branch, and opens no pull request; the epic orchestrator merges the pushed child head directly after the epic merge gate verifies the #1233 `local_qc_gate` record and the review at that head.

The reduction builds on entry 0015, whose `child_ci: integration_only` opt-out already moves the child CI evidence to committed local final-QC evidence; fast mode removes the remaining per-child pull-request step. Ruleset 15241672 protects only the default branch, so the direct-merge leg (`enforce-epic-merge-gate-direct.ps1`) is the control on merges into an integration branch, and its decision table is asserted by `tests/fixtures/epic_merge_gate_direct/decision-table.json` in both runtimes.

## Files Changed

Every path the #1246 units change, with mirrors, bundle copies, the pinned hash file, and contract tests. Each path carries one kind marker: `source`, `generated`, or `byte-identical copy`; a path this item creates is also marked `created`.

- `.claude/skills/orchestrate/SKILL.md`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/orchestrate/SKILL.md`, byte-identical copy
- `.agents/skills/orchestrate/SKILL.md`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/orchestrate/SKILL.md`, byte-identical copy
- `.agents/skills/execution-environment/SKILL.md`, source
- `.claude/skills/execution-environment/SKILL.md`, generated
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md`, generated
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`, byte-identical copy
- `.claude/hooks/enforce-epic-merge-gate-direct.ps1`, source (created)
- `.codex/hooks/enforce-epic-merge-gate-direct.ps1`, byte-identical copy (created)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate-direct.ps1`, byte-identical copy (created)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate-direct.ps1`, byte-identical copy (created)
- `.claude/hooks/enforce-epic-merge-gate.ps1`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-epic-merge-gate.ps1`, byte-identical copy
- `.codex/hooks/enforce-epic-merge-gate.ps1`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-epic-merge-gate.ps1`, byte-identical copy
- `.claude/hooks/enforce-completion-helpers.ps1`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-completion-helpers.ps1`, byte-identical copy
- `.codex/hooks/enforce-completion-helpers.ps1`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-completion-helpers.ps1`, byte-identical copy
- `.claude/hooks/enforce-completion-consistency.ps1`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-completion-consistency.ps1`, byte-identical copy
- `.codex/hooks/enforce-completion-consistency.ps1`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-completion-consistency.ps1`, byte-identical copy
- `.claude/hooks/hook-epic-fan-in.ps1`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-epic-fan-in.ps1`, byte-identical copy
- `.codex/hooks/hook-epic-fan-in.ps1`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-epic-fan-in.ps1`, byte-identical copy
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json`, source
- `scripts/dev_tools/_orchestrator_state_route_gates.py`, source
- `scripts/dev_tools/_orchestrator_state_routing.py`, source
- `scripts/dev_tools/validate_orchestrator_state.py`, source
- `extensions/drm-harness/src/lib/validate/orchestrator-state-fast-mode.ts`, source (created)
- `extensions/drm-harness/src/lib/validate/orchestrator-state-completion.ts`, source
- `extensions/drm-harness/src/lib/validate/orchestrator-state-routing.ts`, source
- `extensions/drm-harness/src/lib/validate/orchestrator-state-core.ts`, source
- `extensions/drm-harness/jest.config.cjs`, source
- `.claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1`, source (created)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1`, byte-identical copy (created)
- `.claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1`, byte-identical copy
- `.claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1`, byte-identical copy
- `.claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1`, byte-identical copy
- `.claude/skills/epic-run/SKILL.md`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/epic-run/SKILL.md`, byte-identical copy
- `.agents/skills/epic-run/SKILL.md`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/epic-run/SKILL.md`, byte-identical copy
- `.claude/skills/epic-orchestrate/SKILL.md`, source
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/epic-orchestrate/SKILL.md`, byte-identical copy
- `.agents/skills/epic-orchestrate/SKILL.md`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/epic-orchestrate/SKILL.md`, byte-identical copy
- `.dev/templates/epic/epic.md`, source
- `extensions/drm-harness/resources/feature-templates/epic/epic.md`, byte-identical copy
- `.agents/skills/epic-plan/SKILL.md`, source
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/epic-plan/SKILL.md`, byte-identical copy
- `scripts/harness-generation/sources/skills/epic-plan.substitutions.json`, source
- `.claude/skills/epic-plan/SKILL.md`, generated
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/epic-plan/SKILL.md`, generated
- `scripts/harness-generation/sources/rules/orchestrator-state.md`, source
- `scripts/harness-generation/sources/rules/orchestrator-state.json`, source
- `.claude/rules/orchestrator-state.md`, generated
- `extensions/drm-harness/resources/claude-customizations/.claude/rules/orchestrator-state.md`, generated
- `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`, source (pinned hash)
- `tests/fixtures/epic_merge_gate_direct/decision-table.json`, source (created)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1`, source (created)
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1`, source (created)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1`, source (created, contract test)
- `tests/fixtures/orchestrator_state_fast_mode/fast-child-without-pr-gate.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/fast-child-missing-feature-review-receipt.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/fast-child-malformed-pr-gate.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/non-fast-child-without-pr-gate.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/fast-mode-child-ci-absent.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/fast-mode-child-ci-per-child.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/fast-mode-child-ci-case-variant.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/fast-mode-string-true.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/fast-mode-integer-one.json`, source (created)
- `tests/fixtures/orchestrator_state_fast_mode/fast-child-epic-mode-false.json`, source (created)
- `tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py`, source
- `extensions/drm-harness/test/lib/validate/orchestrator-state-fast-mode.test.ts`, source (created)
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateFastMode.Tests.ps1`, source (created)
- `tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1`, source
- `tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1`, source
- `tests/scripts/codex-hooks/codex-completion-consistency-hook.Tests.ps1`, source
- `tests/scripts/codex-hooks/enforce-completion-helpers.Tests.ps1`, source
- `tests/scripts/claude-hooks/hook-epic-fan-in.Tests.ps1`, source
- `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1`, source (created, contract test)
- `.dev/engineering/process-reductions/README.md`, source
- `.dev/engineering/process-reductions/0017-epic-fast-mode.md`, source (created)

## Prior Text

### Revert Block: .claude/skills/orchestrate/SKILL.md

````Current
Child CI opt-out (issue #1233): a child records `child_ci: "integration_only"` at its first checkpoint write when its delegation prompt carries the separate line `Child CI: integration_only.`. Under `epic_mode: true` and that key, S9 resolves the live head and base with `gh pr view --json headRefOid,baseRefName`. When the base is not exactly `epic_context.integration_branch`, or is `main`, the opt-out does not apply and steps 1 to 6 run unchanged. Otherwise S9 does not query checks as a gate and never dispatches `CI` for the child head: it writes `<feature-folder>/evidence/qa-gates/local-qc-gate.<timestamp>.md` from the final QA artifacts (a `Timestamp:` line, the line `Head: <reviewed head>`, and an `EXIT_CODE:` line whose first occurrence is `0`), commits and pushes it on the PR branch, records `local_qc_gate` and `step9_status: "passed"` with `ci_gate` absent, and step 6 merges; the merge gate verifies the record and the file at the live head and denies a failure with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED`. The opt-out requires `review_mode: "concurrent"`; a resumed sequential run stays `per_child`. Under the opt-out, `local_qc_gate` meets the CI conditions of item 5 of `## Concurrent Review and CI (review_mode)`, and item 11 compares the cross-check rows with the local final-QC evidence instead of `gh pr checks`. CI-dependent acceptance criteria are listed as pending integration CI and do not block the child's DONE.

Fast mode (issue #1246): an epic child whose delegation prompt carries the line `Fast mode: true.` after `Child CI: integration_only.` records `fast_mode: true` and `child_ci: "integration_only"` at its first checkpoint write and runs with `review_mode: "concurrent"` although its route opens no pull request; the review runs at the pushed head. S8 opens no pull request: there is no pr-author delegation, the checkpoint records `step8_status: "not-applicable"`, no `pr_gate` is written, and `collect_pr_context` runs against the integration base for the review. S9 writes and commits the `local-qc-gate.<timestamp>.md` evidence file exactly as the child CI opt-out does, pushes the branch with `git push -u origin <branch>`, records `local_qc_gate` and `step9_status: "passed"`, and does not merge: the S9 merge step is a no-op, and the epic orchestrator merges the pushed head into the integration branch. The bounded return reports `merge_status: "worktree_created"`, `pr_number: null`, and `merge_commit_sha: null`, and the parent reads the final pushed head from `refs/remotes/origin/<branch>`.

## Checkpoint Schema — CI Gate Fields
````

````Prior
Child CI opt-out (issue #1233): a child records `child_ci: "integration_only"` at its first checkpoint write when its delegation prompt carries the separate line `Child CI: integration_only.`. Under `epic_mode: true` and that key, S9 resolves the live head and base with `gh pr view --json headRefOid,baseRefName`. When the base is not exactly `epic_context.integration_branch`, or is `main`, the opt-out does not apply and steps 1 to 6 run unchanged. Otherwise S9 does not query checks as a gate and never dispatches `CI` for the child head: it writes `<feature-folder>/evidence/qa-gates/local-qc-gate.<timestamp>.md` from the final QA artifacts (a `Timestamp:` line, the line `Head: <reviewed head>`, and an `EXIT_CODE:` line whose first occurrence is `0`), commits and pushes it on the PR branch, records `local_qc_gate` and `step9_status: "passed"` with `ci_gate` absent, and step 6 merges; the merge gate verifies the record and the file at the live head and denies a failure with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED`. The opt-out requires `review_mode: "concurrent"`; a resumed sequential run stays `per_child`. Under the opt-out, `local_qc_gate` meets the CI conditions of item 5 of `## Concurrent Review and CI (review_mode)`, and item 11 compares the cross-check rows with the local final-QC evidence instead of `gh pr checks`. CI-dependent acceptance criteria are listed as pending integration CI and do not block the child's DONE.

## Checkpoint Schema — CI Gate Fields
````

### Revert Block: .claude/skills/orchestrate/SKILL.md

````Current
7. `epic_mode` is `false`, OR (`epic_mode` is `true` AND the integration-branch merge (`gh pr merge --merge`) has completed and `epic_merge.merge_commit_sha` is recorded in the checkpoint). `epic_merge.merge_commit_sha` is recorded only after the merge is confirmed by polling and ancestry check (S9 step 6). In a standalone run whose route requires S9 (issue #997), DONE additionally requires `pr_merge.merge_commit_sha`, recorded only after the S9 step 7 merge is confirmed; the `preparation` route never merges.

Fast mode (issue #1246): a fast-mode epic child opens no pull request, so conditions 5 and 7 do not apply: no pr-author receipt is written, and the child does not merge. The child records `review_mode: "concurrent"`, `step8_status: "not-applicable"`, and `local_qc_gate`, pushes with `git push -u origin <branch>`, and returns `merge_status: "worktree_created"`, `pr_number: null`, and `merge_commit_sha: null`; the epic orchestrator reads the pushed head from `refs/remotes/origin/<branch>`.

This gate is non-negotiable. Each condition is independently verified before PR creation proceeds. Conditions 1-4 are unchanged from the prior contract; conditions 5-7 (receipt handoff, CI-green gate, and epic-mode merge-on-green gate, with the standalone merge of S9 step 7 for a standalone run) are additive.
````

````Prior
7. `epic_mode` is `false`, OR (`epic_mode` is `true` AND the integration-branch merge (`gh pr merge --merge`) has completed and `epic_merge.merge_commit_sha` is recorded in the checkpoint). `epic_merge.merge_commit_sha` is recorded only after the merge is confirmed by polling and ancestry check (S9 step 6). In a standalone run whose route requires S9 (issue #997), DONE additionally requires `pr_merge.merge_commit_sha`, recorded only after the S9 step 7 merge is confirmed; the `preparation` route never merges.

This gate is non-negotiable. Each condition is independently verified before PR creation proceeds. Conditions 1-4 are unchanged from the prior contract; conditions 5-7 (receipt handoff, CI-green gate, and epic-mode merge-on-green gate, with the standalone merge of S9 step 7 for a standalone run) are additive.
````

### Revert Block: .agents/skills/orchestrate/SKILL.md

````Current
Child CI opt-out (issue #1233): a child records `child_ci: "integration_only"` at its first checkpoint write when its delegation prompt carries the separate line `Child CI: integration_only.`. Under `epic_mode: true` and that key, the gate resolves the live head and base with `gh pr view --json headRefOid,baseRefName`. When the base is not exactly `epic_context.integration_branch`, or is `main`, the opt-out does not apply and the gate procedure runs unchanged. Otherwise the gate does not query checks as a gate and never dispatches `CI` for the child head: it writes `<feature-folder>/evidence/qa-gates/local-qc-gate.<timestamp>.md` from the final QA artifacts (a `Timestamp:` line, the line `Head: <reviewed head>`, and an `EXIT_CODE:` line whose first occurrence is `0`), commits and pushes it on the PR branch, records `local_qc_gate` and `step9_status: "passed"` with `ci_gate` absent, and the child merges; `.codex/hooks/enforce-epic-merge-gate-child-ci.ps1` verifies the record and the file at the live head and denies a failure with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED`. The opt-out requires `review_mode: "concurrent"`; a resumed sequential run stays `per_child`. Under the opt-out, `local_qc_gate` meets the CI conditions of item 5 of `## Concurrent Review and CI (review_mode)`, and item 11 compares the cross-check rows with the local final-QC evidence instead of `gh pr checks`. CI-dependent acceptance criteria are listed as pending integration CI and do not block the child's DONE.

Fast mode (issue #1246): an epic child whose delegation prompt carries the line `Fast mode: true.` after `Child CI: integration_only.` records `fast_mode: true` and `child_ci: "integration_only"` at its first checkpoint write and runs with `review_mode: "concurrent"` although its route opens no pull request; the review runs at the pushed head. S8 opens no pull request: there is no pr-author delegation, the checkpoint records `step8_status: "not-applicable"`, no `pr_gate` is written, and `collect_pr_context` runs against the integration base for the review. S9 writes and commits the `local-qc-gate.<timestamp>.md` evidence file exactly as the child CI opt-out does, pushes the branch with `git push -u origin <branch>`, records `local_qc_gate` and `step9_status: "passed"`, and does not merge: the S9 merge step is a no-op, and the epic orchestrator merges the pushed head into the integration branch. The bounded return reports `merge_status: "worktree_created"`, `pr_number: null`, and `merge_commit_sha: null`, and the parent reads the final pushed head from `refs/remotes/origin/<branch>`.

## Concurrent Review and CI (review_mode)
````

````Prior
Child CI opt-out (issue #1233): a child records `child_ci: "integration_only"` at its first checkpoint write when its delegation prompt carries the separate line `Child CI: integration_only.`. Under `epic_mode: true` and that key, the gate resolves the live head and base with `gh pr view --json headRefOid,baseRefName`. When the base is not exactly `epic_context.integration_branch`, or is `main`, the opt-out does not apply and the gate procedure runs unchanged. Otherwise the gate does not query checks as a gate and never dispatches `CI` for the child head: it writes `<feature-folder>/evidence/qa-gates/local-qc-gate.<timestamp>.md` from the final QA artifacts (a `Timestamp:` line, the line `Head: <reviewed head>`, and an `EXIT_CODE:` line whose first occurrence is `0`), commits and pushes it on the PR branch, records `local_qc_gate` and `step9_status: "passed"` with `ci_gate` absent, and the child merges; `.codex/hooks/enforce-epic-merge-gate-child-ci.ps1` verifies the record and the file at the live head and denies a failure with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED`. The opt-out requires `review_mode: "concurrent"`; a resumed sequential run stays `per_child`. Under the opt-out, `local_qc_gate` meets the CI conditions of item 5 of `## Concurrent Review and CI (review_mode)`, and item 11 compares the cross-check rows with the local final-QC evidence instead of `gh pr checks`. CI-dependent acceptance criteria are listed as pending integration CI and do not block the child's DONE.

## Concurrent Review and CI (review_mode)
````

### Revert Block: .agents/skills/orchestrate/SKILL.md

````Current
   Child CI opt-out (issue #1233): under `child_ci` `integration_only`, the condition is met by `local_qc_gate` with `conclusion` `success` and `head_sha` equal to the reviewed head of the last `review_outcomes[]` entry, which the merge gate proves current, in place of `ci_gate`.

Fast mode (issue #1246): a fast-mode epic child opens no pull request and does not merge; condition 5 is met by `local_qc_gate` as under the child CI opt-out. The child records `review_mode: "concurrent"`, `step8_status: "not-applicable"`, and `local_qc_gate`, pushes with `git push -u origin <branch>`, and returns `merge_status: "worktree_created"`, `pr_number: null`, and `merge_commit_sha: null`; the epic orchestrator reads the pushed head from `refs/remotes/origin/<branch>`.

This gate is non-negotiable. Each condition is independently verified before PR creation proceeds.
````

````Prior
   Child CI opt-out (issue #1233): under `child_ci` `integration_only`, the condition is met by `local_qc_gate` with `conclusion` `success` and `head_sha` equal to the reviewed head of the last `review_outcomes[]` entry, which the merge gate proves current, in place of `ci_gate`.

This gate is non-negotiable. Each condition is independently verified before PR creation proceeds.
````

### Revert Block: .claude/skills/epic-orchestrate/SKILL.md

````Current
  malformed manifest and is rejected before epic kickoff as a synthetic Blocking finding.

Fast mode (issue #1246): the optional manifest key `fast_mode` is off when absent and takes a YAML
boolean `true` or `false` as written; any other present value (`"true"`, `1`, `yes`, `null`, a
list, or a map) is a malformed manifest and a synthetic Blocking finding before kickoff, as for
`child_ci`. `fast_mode: true` implies the child CI opt-out: with `child_ci` absent the epic
checkpoint records `child_ci: "integration_only"` at kickoff, and `fast_mode: true` with
`child_ci: per_child` or any other value is a malformed manifest.

## Wave Assignment
````

````Prior
  malformed manifest and is rejected before epic kickoff as a synthetic Blocking finding.

## Wave Assignment
````

### Revert Block: .claude/skills/epic-orchestrate/SKILL.md

````Current
The run gates `enforce-orchestration-preimplementation-gate.ps1` and `enforce-epic-wave-barrier.ps1` locate the epic checkpoint by the `integration_branch:` value of this line. They select the live worktree whose `artifacts/orchestration/epic-orchestrator-state.json` records `route_id` `epic` and that integration branch, prefer the worktree that has the branch checked out when more than one records it, and deny the delegation with `TARGET_WORKTREE_NOT_DERIVABLE` or `TARGET_WORKTREE_AMBIGUOUS` when none or more than one remains. A stale copy of the epic checkpoint is moved to `artifacts/orchestration/handoff/` rather than left at a worktree root. The child run's own delegations to implementation agents carry the canonical issue-number line and `branch:` label defined in `.claude/skills/orchestrate/SKILL.md` `## Issue Number Consistency`.

Fast mode (issue #1246): a fast-mode child opens no pull request, so after it returns with
`step9_status: "passed"` and a pushed head the epic orchestrator merges it directly into the
integration branch in seven steps. (1) Fetch the child branch and write `direct_merge: { head_sha,
requested_at }` to the child's `features[]` entry, where `head_sha` equals
`refs/remotes/origin/<branch_name>`. (2) Run `git -C <integration worktree> merge --no-ff --no-edit
<head_sha>` as its own Bash call; the direct-merge leg of the merge gate verifies it and denies
every other form with `EPIC_FAST_MERGE_NOT_VERIFIED`. (3) Confirm the merge commit with
`git rev-parse HEAD` and that its second parent equals `direct_merge.head_sha`. (4) Push the
integration branch, then record `merge_status: "merged"`, `merge_confirmed_at`, `merge_commit_sha`,
`direct_merge.merged_at`, and `pr_number`, `pr_url`, and `pr_opened_at` as JSON `null`; worktree
removal is unchanged. (5) Write `none (fast mode direct merge)` in the PR column of
`epic-status.md`. (6) On a conflict, follow the fast-mode conflict unit; dependents follow the
fast-mode unit of `## Early Dependent Starts (early_start)`. (7) Integration-tip regeneration is
unchanged. The integration pull request into `main` still requires a green `CI` run.

## Bounded Child Return Contract
````

````Prior
The run gates `enforce-orchestration-preimplementation-gate.ps1` and `enforce-epic-wave-barrier.ps1` locate the epic checkpoint by the `integration_branch:` value of this line. They select the live worktree whose `artifacts/orchestration/epic-orchestrator-state.json` records `route_id` `epic` and that integration branch, prefer the worktree that has the branch checked out when more than one records it, and deny the delegation with `TARGET_WORKTREE_NOT_DERIVABLE` or `TARGET_WORKTREE_AMBIGUOUS` when none or more than one remains. A stale copy of the epic checkpoint is moved to `artifacts/orchestration/handoff/` rather than left at a worktree root. The child run's own delegations to implementation agents carry the canonical issue-number line and `branch:` label defined in `.claude/skills/orchestrate/SKILL.md` `## Issue Number Consistency`.

## Bounded Child Return Contract
````

### Revert Block: .claude/skills/epic-orchestrate/SKILL.md

````Current
   merge is accepted only with a green `CI` run on that new head (issue #1130).

Additive index pass (issue #1273): when the conflicted file list names
`.claude/agent-memory/**/MEMORY.md` index files, those files are resolved through
`mcp__drm-harness__resolve_additive_index_conflicts` before the conflict halts or enters the
remediation loop. Note files are never passed to it, and a same-note conflict follows the
existing conflict procedure. Until the installed extension carries the tool, today's procedure
runs unchanged.

Fast mode (issue #1246): a conflicting direct merge is never resolved on the integration branch.
The epic orchestrator runs `git merge --abort` in the integration worktree, records
`merge_status: "merge_conflict"` for the child, and resumes the child at S9 with the conflict as a
synthetic Blocking finding; after the child syncs, its concurrent review and `local_qc_gate` are
re-established at the new head before the direct merge is retried.

## Wave Barrier (Two-Layer Design)
````

````Prior
   merge is accepted only with a green `CI` run on that new head (issue #1130).

Additive index pass (issue #1273): when the conflicted file list names
`.claude/agent-memory/**/MEMORY.md` index files, those files are resolved through
`mcp__drm-harness__resolve_additive_index_conflicts` before the conflict halts or enters the
remediation loop. Note files are never passed to it, and a same-note conflict follows the
existing conflict procedure. Until the installed extension carries the tool, today's procedure
runs unchanged.

## Wave Barrier (Two-Layer Design)
````

### Revert Block: .claude/skills/epic-orchestrate/SKILL.md

````Current
checks of `## Wave Barrier (Two-Layer Design)`.

Fast mode (issue #1246): under fast mode the early-start procedure of this section does not run,
because its wait step reads a merged child pull request that does not exist. A dependent feature
launches only after the `features[]` entry of its dependency records `merge_status` `merged` or
`worktree_removed`.

## Cross-Epic Dependencies (cross_epic_depends_on)
````

````Prior
checks of `## Wave Barrier (Two-Layer Design)`.

## Cross-Epic Dependencies (cross_epic_depends_on)
````

### Revert Block: .claude/skills/epic-orchestrate/SKILL.md

````Current
**Merged-feature follow-up allowance (issue #1141).** Before fan-in is complete, a follow-up on a child feature that has already merged into the integration branch, such as an evidence or documentation correction, is made in the integration worktree on the integration branch. The preimplementation gate admits it for the same exact `'merge-in-progress'` readiness failure, on the integration branch only, when the matching `features[]` entry of the epic checkpoint qualifies: `merge_status` is `merged` or `worktree_removed`, the `feature_folder` basename (after an optional `docs/features/active/` or `docs/features/completed/` prefix) is one plain path segment, `merge_commit_sha` is 40 or 64 lowercase hex characters, and `pr_number` is an integer greater than 0. The allowed roots are `docs/features/active/<basename>/` and `docs/features/completed/<basename>/` of each qualifying feature, plus the epic status document. The gate admits a Write or Edit whose path lies under an allowed root, a `git add [--] <paths>` whose every operand does, and a `git commit` carrying only `-m`, `--message`, `-F`, `--file`, or `--trailer`, followed by `-- <paths>` under the allowed roots or by no pathspec when the staged index is non-empty and every entry lies under an allowed root. `-a`, `--all`, `--amend`, `-A`, any other flag, globs, `..` segments, backslashes, chained non-git commands, and sibling folders such as `<basename>-x/` keep their unchanged deny. The epic checkpoint entry is the only evidence: the allowance reads no per-item checkpoint. Code corrections are not follow-ups; they go through a new orchestrated child. Agents never hand-author a readiness checkpoint to pass the gate. The allowance (`Get-EpicMergedFeatureFollowUpAllowance` in `hook-epic-fan-in.ps1`) is a policy-level control, not a security control.

Fast mode (issue #1246): at kickoff the epic checkpoint always records the top-level keys
`fast_mode` (JSON boolean) and `fast_mode_source` (`"manifest"`, `"argument"`, or `"default"`); an
epic checkpoint without the key is off. Under fast mode a child's `features[]` entry carries the
tolerated object `direct_merge` with `head_sha`, `requested_at`, and, after the merge, `merged_at`;
no new `merge_status` value is used. A child checkpoint records `fast_mode: true` only when fast
mode is on.

## Completion Requirements
````

````Prior
**Merged-feature follow-up allowance (issue #1141).** Before fan-in is complete, a follow-up on a child feature that has already merged into the integration branch, such as an evidence or documentation correction, is made in the integration worktree on the integration branch. The preimplementation gate admits it for the same exact `'merge-in-progress'` readiness failure, on the integration branch only, when the matching `features[]` entry of the epic checkpoint qualifies: `merge_status` is `merged` or `worktree_removed`, the `feature_folder` basename (after an optional `docs/features/active/` or `docs/features/completed/` prefix) is one plain path segment, `merge_commit_sha` is 40 or 64 lowercase hex characters, and `pr_number` is an integer greater than 0. The allowed roots are `docs/features/active/<basename>/` and `docs/features/completed/<basename>/` of each qualifying feature, plus the epic status document. The gate admits a Write or Edit whose path lies under an allowed root, a `git add [--] <paths>` whose every operand does, and a `git commit` carrying only `-m`, `--message`, `-F`, `--file`, or `--trailer`, followed by `-- <paths>` under the allowed roots or by no pathspec when the staged index is non-empty and every entry lies under an allowed root. `-a`, `--all`, `--amend`, `-A`, any other flag, globs, `..` segments, backslashes, chained non-git commands, and sibling folders such as `<basename>-x/` keep their unchanged deny. The epic checkpoint entry is the only evidence: the allowance reads no per-item checkpoint. Code corrections are not follow-ups; they go through a new orchestrated child. Agents never hand-author a readiness checkpoint to pass the gate. The allowance (`Get-EpicMergedFeatureFollowUpAllowance` in `hook-epic-fan-in.ps1`) is a policy-level control, not a security control.

## Completion Requirements
````

### Revert Block: .agents/skills/epic-orchestrate/SKILL.md

````Current
malformed manifest and is rejected before kickoff as a synthetic Blocking finding.

Fast mode (issue #1246): the optional manifest key `fast_mode` is off when absent and takes a YAML
boolean `true` or `false` as written; any other present value (`"true"`, `1`, `yes`, `null`, a
list, or a map) is a malformed manifest and a synthetic Blocking finding before kickoff, as for
`child_ci`. `fast_mode: true` implies the child CI opt-out: with `child_ci` absent the epic
checkpoint records `child_ci: "integration_only"` at kickoff, and `fast_mode: true` with
`child_ci: per_child` or any other value is a malformed manifest.

## Wave Computation
````

````Prior
malformed manifest and is rejected before kickoff as a synthetic Blocking finding.

## Wave Computation
````

### Revert Block: .agents/skills/epic-orchestrate/SKILL.md

````Current
  `issue_num`.

Fast mode (issue #1246): under fast mode the early-start procedure of this section does not run,
because its wait step reads a merged child pull request that does not exist. A dependent feature
launches only after the `features[]` entry of its dependency records `merge_status` `merged` or
`worktree_removed`.

## Cross-Epic Dependencies (cross_epic_depends_on)
````

````Prior
  `issue_num`.

## Cross-Epic Dependencies (cross_epic_depends_on)
````

### Revert Block: .agents/skills/epic-orchestrate/SKILL.md

````Current
`CI` run that the repository workflow triggers on `epic/**`; that run is not a merge condition.

Fast mode (issue #1246): a fast-mode child opens no pull request, so after it returns with
`step9_status: "passed"` and a pushed head the epic orchestrator merges it directly into the
integration branch in seven steps. (1) Fetch the child branch and write `direct_merge: { head_sha,
requested_at }` to the child's `features[]` entry, where `head_sha` equals
`refs/remotes/origin/<branch_name>`. (2) Run `git -C <integration worktree> merge --no-ff --no-edit
<head_sha>` as its own Bash call; the direct-merge leg of the merge gate verifies it and denies
every other form with `EPIC_FAST_MERGE_NOT_VERIFIED`. (3) Confirm the merge commit with
`git rev-parse HEAD` and that its second parent equals `direct_merge.head_sha`. (4) Push the
integration branch, then record `merge_status: "merged"`, `merge_confirmed_at`, `merge_commit_sha`,
`direct_merge.merged_at`, and `pr_number`, `pr_url`, and `pr_opened_at` as JSON `null`; worktree
removal is unchanged. (5) Write `none (fast mode direct merge)` in the PR column of
`epic-status.md`. (6) On a conflict, follow the fast-mode conflict unit; dependents follow the
fast-mode unit of `## Early Dependent Starts (early_start)`. (7) Integration-tip regeneration is
unchanged. The integration pull request into `main` still requires a green `CI` run.

Fast mode (issue #1246): a conflicting direct merge is never resolved on the integration branch.
The epic orchestrator runs `git merge --abort` in the integration worktree, records
`merge_status: "merge_conflict"` for the child, and resumes the child at S9 with the conflict as a
synthetic Blocking finding; after the child syncs, its concurrent review and `local_qc_gate` are
re-established at the new head before the direct merge is retried.

Additive index pass (issue #1273): when the conflicted file list names
`.claude/agent-memory/**/MEMORY.md` index files, those files are resolved through
`mcp__drm-harness__resolve_additive_index_conflicts` before the conflict halts or enters the
remediation loop. Note files are never passed to it, and a same-note conflict follows the
existing conflict procedure. Until the installed extension carries the tool, today's procedure
runs unchanged.

Agent memory (issue #1273): `epic-orchestrator` commits its own `.claude/agent-memory/` notes on
`epic/<epic-slug>-integration` in the integration worktree with each status-document or sync
commit, after each child merge (each fan-in commit), and at halt or completion, using the
commit point sequence of `## Agent Memory Commit Points` in the `orchestrate` skill
(`Invoke-AgentMemoryCommitCheck.ps1`, then `git add -- <paths>`). Ignored mode records
"ignored, nothing to commit" and continues; a privacy finding or invalid configuration stages
nothing and halts. It never commits memory directly to the trunk (`main`).

## Worktree Cleanup
````

````Prior
`CI` run that the repository workflow triggers on `epic/**`; that run is not a merge condition.

Additive index pass (issue #1273): when the conflicted file list names
`.claude/agent-memory/**/MEMORY.md` index files, those files are resolved through
`mcp__drm-harness__resolve_additive_index_conflicts` before the conflict halts or enters the
remediation loop. Note files are never passed to it, and a same-note conflict follows the
existing conflict procedure. Until the installed extension carries the tool, today's procedure
runs unchanged.

Agent memory (issue #1273): `epic-orchestrator` commits its own `.claude/agent-memory/` notes on
`epic/<epic-slug>-integration` in the integration worktree with each status-document or sync
commit, after each child merge (each fan-in commit), and at halt or completion, using the
commit point sequence of `## Agent Memory Commit Points` in the `orchestrate` skill
(`Invoke-AgentMemoryCommitCheck.ps1`, then `git add -- <paths>`). Ignored mode records
"ignored, nothing to commit" and continues; a privacy finding or invalid configuration stages
nothing and halts. It never commits memory directly to the trunk (`main`).

## Worktree Cleanup
````

### Revert Block: .agents/skills/epic-orchestrate/SKILL.md

````Current
`gh pr view --json state,mergedAt,headRefOid` before continuing.

Fast mode (issue #1246): at kickoff the epic checkpoint always records the top-level keys
`fast_mode` (JSON boolean) and `fast_mode_source` (`"manifest"`, `"argument"`, or `"default"`); an
epic checkpoint without the key is off. Under fast mode a child's `features[]` entry carries the
tolerated object `direct_merge` with `head_sha`, `requested_at`, and, after the merge, `merged_at`;
no new `merge_status` value is used. A child checkpoint records `fast_mode: true` only when fast
mode is on.

## Final Integration PR
````

````Prior
`gh pr view --json state,mergedAt,headRefOid` before continuing.

## Final Integration PR
````

### Revert Block: .claude/skills/epic-run/SKILL.md

````Current
description: Execute a previously planned epic by replaying the committed epic-kickoff artifact through the epic-orchestrator agent. Use after /epic-plan has prepared the epic (issues, folders, research, specs, atomic plans, preflight clearance) and the user is ready to execute end-to-end.
argument-hint: "[epic-slug] [--fast]"
context: fork
````

````Prior
description: Execute a previously planned epic by replaying the committed epic-kickoff artifact through the epic-orchestrator agent. Use after /epic-plan has prepared the epic (issues, folders, research, specs, atomic plans, preflight clearance) and the user is ready to execute end-to-end.
argument-hint: "[epic-slug]"
context: fork
````

### Revert Block: .claude/skills/epic-run/SKILL.md

````Current
   of restarting.

Fast mode (issue #1246): the arguments are exactly `<epic-slug>` and an optional `--fast`, in
either order; any other token that begins with `--` is a usage stop before delegation. The
effective fast-mode value is on when the manifest records `fast_mode: true` or the invocation
carries `--fast`; `--fast` on a manifest that records `fast_mode: false` turns it on, and the epic
checkpoint then records `fast_mode_source: "argument"` (otherwise `"manifest"` or `"default"`).
There is no `--no-fast`. On a resume, an effective value that differs from the value the epic
checkpoint records after any child has launched stops with a synthetic Blocking finding, so the
toggle never changes mid-run. Under fast mode each child delegation carries the kickoff line
`Fast mode: true.` directly after `Child CI: integration_only.`, and the `Fast mode (issue #1246)`
units of the `epic-orchestrate` skill govern the direct child merge.

## Scope
````

````Prior
   of restarting.

## Scope
````

### Revert Block: .agents/skills/epic-run/SKILL.md

````Current
`CI` run.

Fast mode (issue #1246): the invoking request supplies exactly `<epic-slug>` and an optional
`--fast`, in either order; any other token that begins with `--` is a usage stop before
delegation. The effective fast-mode value is on when the manifest records `fast_mode: true` or the
request carries `--fast`; `--fast` on a manifest that records `fast_mode: false` turns it on, and
the epic checkpoint then records `fast_mode_source: "argument"` (otherwise `"manifest"` or
`"default"`). There is no `--no-fast`. On a resume, an effective value that differs from the value
the epic checkpoint records after any child has launched stops with a synthetic Blocking finding,
so the toggle never changes mid-run. Under fast mode each child delegation carries the kickoff
line `Fast mode: true.` directly after `Child CI: integration_only.`, and the `Fast mode (issue
#1246)` units of the `epic-orchestrate` skill govern the direct child merge.
````

````Prior
`CI` run.
````

### Revert Block: .agents/skills/epic-plan/SKILL.md

````Current
  mark each such criterion pending integration CI.
- Fast mode (issue #1246): `--fast` is recognised only as the first or the last
  whitespace-delimited token of the invocation (on Codex, of the invoking request text), so prose
  inside an objective is never read as a flag. With `--fast`, write `fast_mode: true` and
  `child_ci: integration_only` in the manifest frontmatter so the committed kickoff replays them;
  without it, omit `fast_mode`. Fast-mode children open no pull request and merge directly into
  the integration branch, so mark each child acceptance criterion that depends on CI pending
  integration CI.

## Epic-Level Issue Promotion
````

````Prior
  mark each such criterion pending integration CI.

## Epic-Level Issue Promotion
````

### Revert Block: .claude/skills/epic-plan/SKILL.md

````Current
description: Scope and prepare a multi-feature epic end-to-end before execution for the epic-planner agent - epic-worthiness gate, decomposition, dependency-wave design, complexity assessment, preparation-mode child orchestrator delegations, integration-branch fan-in, and the epic-orchestrator kickoff prompt artifact.
argument-hint: "[--fast] [epic objective or epic-manifest-path]"
context: fork
````

````Prior
description: Scope and prepare a multi-feature epic end-to-end before execution for the epic-planner agent - epic-worthiness gate, decomposition, dependency-wave design, complexity assessment, preparation-mode child orchestrator delegations, integration-branch fan-in, and the epic-orchestrator kickoff prompt artifact.
argument-hint: "[epic objective or epic-manifest-path]"
context: fork
````

### Revert Block: .claude/skills/epic-plan/SKILL.md

````Current
  mark each such criterion pending integration CI.
- Fast mode (issue #1246): `--fast` is recognised only as the first or the last
  whitespace-delimited token of the invocation (on Codex, of the invoking request text), so prose
  inside an objective is never read as a flag. With `--fast`, write `fast_mode: true` and
  `child_ci: integration_only` in the manifest frontmatter so the committed kickoff replays them;
  without it, omit `fast_mode`. Fast-mode children open no pull request and merge directly into
  the integration branch, so mark each child acceptance criterion that depends on CI pending
  integration CI.

## Epic-Level Issue Promotion
````

````Prior
  mark each such criterion pending integration CI.

## Epic-Level Issue Promotion
````

### Revert Block: scripts/harness-generation/sources/skills/epic-plan.substitutions.json

````Current
      "find": "description: Scope and prepare a multi-feature epic end-to-end before execution through the Codex epic-planner agent.\n",
      "replace": "description: Scope and prepare a multi-feature epic end-to-end before execution for the epic-planner agent - epic-worthiness gate, decomposition, dependency-wave design, complexity assessment, preparation-mode child orchestrator delegations, integration-branch fan-in, and the epic-orchestrator kickoff prompt artifact.\nargument-hint: \"[--fast] [epic objective or epic-manifest-path]\"\ncontext: fork\nagent: epic-planner\n"
    },
````

````Prior
      "find": "description: Scope and prepare a multi-feature epic end-to-end before execution through the Codex epic-planner agent.\n",
      "replace": "description: Scope and prepare a multi-feature epic end-to-end before execution for the epic-planner agent - epic-worthiness gate, decomposition, dependency-wave design, complexity assessment, preparation-mode child orchestrator delegations, integration-branch fan-in, and the epic-orchestrator kickoff prompt artifact.\nargument-hint: \"[epic objective or epic-manifest-path]\"\ncontext: fork\nagent: epic-planner\n"
    },
````

### Revert Block: scripts/harness-generation/sources/rules/orchestrator-state.md

````Current
Honest disclosure: the release pull-request legs are a policy-level control, not a security control. Whoever can commit the allowance file decides which paths may reach a pull request without an orchestration checkpoint. The legs compare local tracking refs and never fetch, so a push from another clone after the local push can leave `refs/remotes/origin/<branch>` stale; run `git push` immediately before `gh pr create`.

<!-- harness-section: epic-fast-mode-issue-1246 -->
## Epic fast mode (issue #1246)

These rules apply only when an epic checkpoint records `fast_mode` as the JSON boolean `true` (issue #1246). An epic checkpoint without the key, or with any other value, is off, and every gate decides as before.

- **Recording.** At kickoff the epic checkpoint records `fast_mode` and `fast_mode_source` (`manifest`, `argument`, or `default`). `fast_mode: true` implies `child_ci: integration_only`. A child records `fast_mode: true` and `child_ci: "integration_only"` at its first checkpoint write, opens no pull request, records `step8_status: "not-applicable"`, `review_mode: "concurrent"`, and `local_qc_gate`, and pushes its branch without merging. A merged child's `features[]` entry records `pr_number`, `pr_url`, and `pr_opened_at` as JSON `null` and a tolerated `direct_merge` object (`head_sha`, `requested_at`, `merged_at`); no new `merge_status` value is used.
- **Merge gate.** `Get-EpicMergeGateDirectMergeDecision` in `enforce-epic-merge-gate-direct.ps1`, byte-identical in `.claude/hooks/` and `.codex/hooks/`, runs in both merge gates before the `gh`-based scope filter for a command that holds a `git merge` or `git pull` invocation or a `git push` to `main`. In the integration worktree of a fast-mode epic it admits only `git [-C <path>] merge --no-ff [--no-edit] [-m <message> | -F <file>] <head_sha>` of a recorded, pushed, reviewed child head with valid local final-QC evidence, and it denies every other child merge and every push to `main` with `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage <id> (<name>): <detail>`. Main-sync merges, cross-epic merges, merge abort and continue, and commands outside an epic keep their decision. The leg makes no `gh` call.
- **Validators.** Under the child fast predicate (JSON `epic_mode` and `fast_mode` true and `child_ci` exactly `integration_only`), `require_complete` in the Python, TypeScript, and PowerShell validators waives an absent `pr_gate` and the `pr-author` agent receipt only. A checkpoint with JSON `epic_mode` and `fast_mode` true and any other `child_ci` reports `Checkpoint completion validation failed: fast_mode requires child_ci integration_only.`, pinned by the corpus `tests/fixtures/orchestrator_state_fast_mode/`. Both completion-consistency hooks skip the `pr_gate` requirement under `Test-CompletionFastMode`, and `Get-EpicMergedFeatureRoots` accepts the PR-less merged form with a recorded `direct_merge.head_sha`.
- **Integration pull request.** The integration pull request into `main` still requires a green `CI` run; fast mode adds no path to `main`. The reduction is recorded in process-reduction ledger entry 0017.

Honest disclosure: fast mode is a policy-level control, not a security control. `fast_mode` is self-declared by the epic and child checkpoints, and a writer in the same session can set it. A merge whose `-C` value is a variable or a substitution, issued from a session root outside the epic, is not resolved and keeps its prior decision, and a failed worktree listing leaves the command unchanged. A child merged under fast mode is verified by local final-QC evidence and a concurrent review, not by a child CI run.

<!-- harness-section: enforcement -->
````

````Prior
Honest disclosure: the release pull-request legs are a policy-level control, not a security control. Whoever can commit the allowance file decides which paths may reach a pull request without an orchestration checkpoint. The legs compare local tracking refs and never fetch, so a push from another clone after the local push can leave `refs/remotes/origin/<branch>` stale; run `git push` immediately before `gh pr create`.

<!-- harness-section: enforcement -->
````

### Revert Block: scripts/harness-generation/sources/rules/orchestrator-state.md

````Current
- Child CI opt-out (issue #1233): both merge gates enforce the `child_ci` `integration_only` stages through the byte-identical helper `enforce-epic-merge-gate-child-ci.ps1` and deny with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED`; the Python, TypeScript, and PowerShell checkpoint validators select the `local_qc_gate` check under the same key, and both completion-consistency hooks accept `local_qc_gate` in place of `ci_gate`.
- Fast mode (issue #1246): both merge gates enforce the direct child merge through the byte-identical leg `enforce-epic-merge-gate-direct.ps1` and deny with `EPIC_FAST_MERGE_NOT_VERIFIED`; the Python, TypeScript, and PowerShell checkpoint validators apply the fast-mode waivers and error under the child fast predicate, and both completion-consistency hooks skip the `pr_gate` requirement under `Test-CompletionFastMode`.
<!-- harness-section: head-2 -->
````

````Prior
- Child CI opt-out (issue #1233): both merge gates enforce the `child_ci` `integration_only` stages through the byte-identical helper `enforce-epic-merge-gate-child-ci.ps1` and deny with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED`; the Python, TypeScript, and PowerShell checkpoint validators select the `local_qc_gate` check under the same key, and both completion-consistency hooks accept `local_qc_gate` in place of `ci_gate`.
<!-- harness-section: head-2 -->
````

### Revert Block: scripts/harness-generation/sources/rules/orchestrator-state.json

````Current
        "release-commit-allowance-scope",
        "epic-fast-mode-issue-1246",
        "enforcement"
````

````Prior
        "release-commit-allowance-scope",
        "enforcement"
````

### Revert Block: .claude/rules/orchestrator-state.md

````Current
Honest disclosure: the release pull-request legs are a policy-level control, not a security control. Whoever can commit the allowance file decides which paths may reach a pull request without an orchestration checkpoint. The legs compare local tracking refs and never fetch, so a push from another clone after the local push can leave `refs/remotes/origin/<branch>` stale; run `git push` immediately before `gh pr create`.

## Epic fast mode (issue #1246)

These rules apply only when an epic checkpoint records `fast_mode` as the JSON boolean `true` (issue #1246). An epic checkpoint without the key, or with any other value, is off, and every gate decides as before.

- **Recording.** At kickoff the epic checkpoint records `fast_mode` and `fast_mode_source` (`manifest`, `argument`, or `default`). `fast_mode: true` implies `child_ci: integration_only`. A child records `fast_mode: true` and `child_ci: "integration_only"` at its first checkpoint write, opens no pull request, records `step8_status: "not-applicable"`, `review_mode: "concurrent"`, and `local_qc_gate`, and pushes its branch without merging. A merged child's `features[]` entry records `pr_number`, `pr_url`, and `pr_opened_at` as JSON `null` and a tolerated `direct_merge` object (`head_sha`, `requested_at`, `merged_at`); no new `merge_status` value is used.
- **Merge gate.** `Get-EpicMergeGateDirectMergeDecision` in `enforce-epic-merge-gate-direct.ps1`, byte-identical in `.claude/hooks/` and `.codex/hooks/`, runs in both merge gates before the `gh`-based scope filter for a command that holds a `git merge` or `git pull` invocation or a `git push` to `main`. In the integration worktree of a fast-mode epic it admits only `git [-C <path>] merge --no-ff [--no-edit] [-m <message> | -F <file>] <head_sha>` of a recorded, pushed, reviewed child head with valid local final-QC evidence, and it denies every other child merge and every push to `main` with `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage <id> (<name>): <detail>`. Main-sync merges, cross-epic merges, merge abort and continue, and commands outside an epic keep their decision. The leg makes no `gh` call.
- **Validators.** Under the child fast predicate (JSON `epic_mode` and `fast_mode` true and `child_ci` exactly `integration_only`), `require_complete` in the Python, TypeScript, and PowerShell validators waives an absent `pr_gate` and the `pr-author` agent receipt only. A checkpoint with JSON `epic_mode` and `fast_mode` true and any other `child_ci` reports `Checkpoint completion validation failed: fast_mode requires child_ci integration_only.`, pinned by the corpus `tests/fixtures/orchestrator_state_fast_mode/`. Both completion-consistency hooks skip the `pr_gate` requirement under `Test-CompletionFastMode`, and `Get-EpicMergedFeatureRoots` accepts the PR-less merged form with a recorded `direct_merge.head_sha`.
- **Integration pull request.** The integration pull request into `main` still requires a green `CI` run; fast mode adds no path to `main`. The reduction is recorded in process-reduction ledger entry 0017.

Honest disclosure: fast mode is a policy-level control, not a security control. `fast_mode` is self-declared by the epic and child checkpoints, and a writer in the same session can set it. A merge whose `-C` value is a variable or a substitution, issued from a session root outside the epic, is not resolved and keeps its prior decision, and a failed worktree listing leaves the command unchanged. A child merged under fast mode is verified by local final-QC evidence and a concurrent review, not by a child CI run.

## Enforcement
````

````Prior
Honest disclosure: the release pull-request legs are a policy-level control, not a security control. Whoever can commit the allowance file decides which paths may reach a pull request without an orchestration checkpoint. The legs compare local tracking refs and never fetch, so a push from another clone after the local push can leave `refs/remotes/origin/<branch>` stale; run `git push` immediately before `gh pr create`.

## Enforcement
````

### Revert Block: .claude/rules/orchestrator-state.md

````Current
- Child CI opt-out (issue #1233): both merge gates enforce the `child_ci` `integration_only` stages through the byte-identical helper `enforce-epic-merge-gate-child-ci.ps1` and deny with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED`; the Python, TypeScript, and PowerShell checkpoint validators select the `local_qc_gate` check under the same key, and both completion-consistency hooks accept `local_qc_gate` in place of `ci_gate`.
- Fast mode (issue #1246): both merge gates enforce the direct child merge through the byte-identical leg `enforce-epic-merge-gate-direct.ps1` and deny with `EPIC_FAST_MERGE_NOT_VERIFIED`; the Python, TypeScript, and PowerShell checkpoint validators apply the fast-mode waivers and error under the child fast predicate, and both completion-consistency hooks skip the `pr_gate` requirement under `Test-CompletionFastMode`.
````

````Prior
- Child CI opt-out (issue #1233): both merge gates enforce the `child_ci` `integration_only` stages through the byte-identical helper `enforce-epic-merge-gate-child-ci.ps1` and deny with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED`; the Python, TypeScript, and PowerShell checkpoint validators select the `local_qc_gate` check under the same key, and both completion-consistency hooks accept `local_qc_gate` in place of `ci_gate`.
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- Child-CI opt-out (#1233): when the child checkpoint records JSON `epic_mode` true, `child_ci` exactly `integration_only`, and an `epic_context.integration_branch` matching `^epic/[A-Za-z0-9][A-Za-z0-9._-]*-integration$`, the same helper runs stages B, R, L1, L2, and L3 in place of stages 2 to 6: one bounded `gh pr view <PR> --json headRefOid,baseRefName` (a live base other than the integration branch, or `main`, falls back to stages 2 to 6), `review_mode: "concurrent"`, a valid `local_qc_gate` bound to the last reviewed head, and one bounded `git cat-file -p <live head>:<evidence_path>` in the directory that `-GitRoot` names (the item worktree on Claude; omitted, it defaults to `-GhRoot`). Every failure denies with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED` after the token `EPIC_MERGE_GATE_BLOCKED`, without falling through. Both completion-consistency hooks accept `local_qc_gate` in place of `ci_gate` under the same key. It is a policy-level control, not a security control.
- Fast mode (#1246): `.claude/hooks/enforce-epic-merge-gate-direct.ps1`, byte-identical to its `.codex/hooks/` twin, is dot-sourced (guarded) by both `enforce-epic-merge-gate.ps1` gates and runs after the command read and before their command-scope check. `Get-EpicMergeGateDirectMergeDecision` applies only to a `git merge`, `git pull`, or `git push` that lands an epic child branch in its integration branch, and allows it only when the epic checkpoint records `fast_mode` true and `child_ci` `integration_only`, the child checkpoint records the fast-mode child state, the pushed head is the reviewed head, and the committed local final-QC evidence holds at that head; every failure denies with `EPIC_FAST_MERGE_NOT_VERIFIED` after the token `EPIC_MERGE_GATE_BLOCKED`. It makes no `gh` call and is a policy-level control, not a security control.
- Regeneration merge-gate check (#1156): `.claude/hooks/enforce-epic-merge-gate-regeneration.ps1`, byte-identical to its `.codex/hooks/` twin, is dot-sourced by both `enforce-epic-merge-gate.ps1` gates and runs after the review guard returns no denial. When the last `remediation_loop.review_outcomes` entry carries `review_kind` `regeneration_delta` (ordinal), `Get-EpicMergeGateRegenerationDecision` requires a top-level `regeneration_events` entry with the same `head_sha` that records outcome `regenerated`, `idempotent` and `confined` true, `unit_gate` `pass`, and `delta_check` `pass`; otherwise it denies with `REVIEW_GATE_REGENERATION_UNVERIFIED` after the token `EPIC_MERGE_GATE_BLOCKED`, naming the first failing field. A checkpoint without `review_kind` on its last outcome is never denied. It is a policy-level control, not a security control.
````

````Prior
- Child-CI opt-out (#1233): when the child checkpoint records JSON `epic_mode` true, `child_ci` exactly `integration_only`, and an `epic_context.integration_branch` matching `^epic/[A-Za-z0-9][A-Za-z0-9._-]*-integration$`, the same helper runs stages B, R, L1, L2, and L3 in place of stages 2 to 6: one bounded `gh pr view <PR> --json headRefOid,baseRefName` (a live base other than the integration branch, or `main`, falls back to stages 2 to 6), `review_mode: "concurrent"`, a valid `local_qc_gate` bound to the last reviewed head, and one bounded `git cat-file -p <live head>:<evidence_path>` in the directory that `-GitRoot` names (the item worktree on Claude; omitted, it defaults to `-GhRoot`). Every failure denies with `EPIC_CHILD_LOCAL_QC_NOT_VERIFIED` after the token `EPIC_MERGE_GATE_BLOCKED`, without falling through. Both completion-consistency hooks accept `local_qc_gate` in place of `ci_gate` under the same key. It is a policy-level control, not a security control.
- Regeneration merge-gate check (#1156): `.claude/hooks/enforce-epic-merge-gate-regeneration.ps1`, byte-identical to its `.codex/hooks/` twin, is dot-sourced by both `enforce-epic-merge-gate.ps1` gates and runs after the review guard returns no denial. When the last `remediation_loop.review_outcomes` entry carries `review_kind` `regeneration_delta` (ordinal), `Get-EpicMergeGateRegenerationDecision` requires a top-level `regeneration_events` entry with the same `head_sha` that records outcome `regenerated`, `idempotent` and `confined` true, `unit_gate` `pass`, and `delta_check` `pass`; otherwise it denies with `REVIEW_GATE_REGENERATION_UNVERIFIED` after the token `EPIC_MERGE_GATE_BLOCKED`, naming the first failing field. A checkpoint without `review_kind` on its last outcome is never denied. It is a policy-level control, not a security control.
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- Additive index resolver (#1248): `resolve_additive_index_conflicts` runs in the installed extension, so the orchestrate, parallel-orchestrate, and cleanup-merged-worktrees skills reach it through `mcp__drm-harness__resolve_additive_index_conflicts` only after an extension and MCP package release that carries it is installed. Until then the tool is unavailable and today's procedure runs unchanged; Codex enables the tool through `enabled_tools` with prompt approval.
- Fast mode (#1246): installed MCP applies the fast-mode completion rules (no `pr_gate` and no pr-author receipt for a fast-mode child, and the error `Checkpoint completion validation failed: fast_mode requires child_ci integration_only.`) only after the extension release that carries the TypeScript port is installed. Until then a Claude run validates a fast-mode child checkpoint through `scripts/dev_tools/validate_orchestration_artifacts.py` in its `orchestrator-state` subcommand with `--require-complete`, and on Codex, whose orchestrator requires the installed MCP validator, fast mode is unavailable.
````

````Prior
- Additive index resolver (#1248): `resolve_additive_index_conflicts` runs in the installed extension, so the orchestrate, parallel-orchestrate, and cleanup-merged-worktrees skills reach it through `mcp__drm-harness__resolve_additive_index_conflicts` only after an extension and MCP package release that carries it is installed. Until then the tool is unavailable and today's procedure runs unchanged; Codex enables the tool through `enabled_tools` with prompt approval.
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- Child-CI opt-out (#1233): under `child_ci: integration_only` S9 does not dispatch `CI` for an epic child head and does not query checks as a gate; the child merges on committed local final-QC evidence, and the integration pull request into `main` still requires a green `CI` run. A child pull request into `epic/**` still starts the automatic `CI` run, which is not a merge condition.
- Fast mode (#1246): under an epic `fast_mode: true` a child opens no pull request, so no `CI` run starts for its head; the epic orchestrator merges the pushed child head into the integration branch directly, `enforce-epic-merge-gate-direct.ps1` verifies that merge against the committed local final-QC evidence, and the integration pull request into `main` still requires a green `CI` run.
- Integration-tip CI (#1156): when the integration worktree holds a valid `config/orchestration-regeneration.json`, the epic orchestrator dispatches CI on the integration branch after each child merge with `gh workflow run CI --ref <integration branch>`, even when no regeneration commit was made, polls the run every 30 seconds for at most 90 minutes, and merges no further child and launches no further wave until the tip has a successful completed `CI` run (`## Integration-Tip Regeneration` of `.claude/skills/epic-orchestrate/SKILL.md`). Without a valid config nothing is dispatched.
````

````Prior
- Child-CI opt-out (#1233): under `child_ci: integration_only` S9 does not dispatch `CI` for an epic child head and does not query checks as a gate; the child merges on committed local final-QC evidence, and the integration pull request into `main` still requires a green `CI` run. A child pull request into `epic/**` still starts the automatic `CI` run, which is not a merge condition.
- Integration-tip CI (#1156): when the integration worktree holds a valid `config/orchestration-regeneration.json`, the epic orchestrator dispatches CI on the integration branch after each child merge with `gh workflow run CI --ref <integration branch>`, even when no regeneration commit was made, polls the run every 30 seconds for at most 90 minutes, and merges no further child and launches no further wave until the tip has a successful completed `CI` run (`## Integration-Tip Regeneration` of `.claude/skills/epic-orchestrate/SKILL.md`). Without a valid config nothing is dispatched.
````

### Revert Block: .claude/skills/execution-environment/SKILL.md

````Current
- Child-CI opt-out (#1233): `tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1`: the labeled child CI opt-out units of issue #1233 in the orchestrate, epic-orchestrate, epic-run, and epic-plan skills, the orchestrator-state rule, and this brief, and the `child_ci` key of the epic manifest template, in every copy.
- Fast mode (#1246): `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1`: the labeled fast-mode units of issue #1246 in the orchestrate, epic-orchestrate, epic-run, and epic-plan skills, the orchestrator-state rule, this brief, and the epic manifest template, in every copy; `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1`: byte identity of the four copies of `enforce-epic-merge-gate-direct.ps1`, its `core.json` listings, its guarded dot-source in both merge gates, and its 700-line bound.
- `tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1`: the agent memory commit-point text of issue #1273 in the orchestrate, epic, parallel, and cleanup skills, the five coordinator agents, the `agent-memory` rule, and this brief, with their mirror and bundle copies.
- `test_quality_checks_workflow_contracts.py`: workflow step conditions.
````

````Prior
- Child-CI opt-out (#1233): `tests/scripts/claude-runtime/child-ci-opt-out-skill-contract.Tests.ps1`: the labeled child CI opt-out units of issue #1233 in the orchestrate, epic-orchestrate, epic-run, and epic-plan skills, the orchestrator-state rule, and this brief, and the `child_ci` key of the epic manifest template, in every copy.
- `tests/scripts/claude-runtime/agent-memory-skill-contract.Tests.ps1`: the agent memory commit-point text of issue #1273 in the orchestrate, epic, parallel, and cleanup skills, the five coordinator agents, the `agent-memory` rule, and this brief, with their mirror and bundle copies.
- `test_quality_checks_workflow_contracts.py`: workflow step conditions.
````

### Revert Block: .dev/templates/epic/epic.md

````Current
# child_ci: <per_child | integration_only>

# Optional epic fast mode (issue #1246): `true` merges each child directly into the
# integration branch without a child pull request and implies child_ci integration_only.
# fast_mode: true

# Optional additive SAFe-style intent block. Omit the whole `intent` block when
````

````Prior
# child_ci: <per_child | integration_only>

# Optional additive SAFe-style intent block. Omit the whole `intent` block when
````

### Revert Block: .claude/hooks/enforce-epic-merge-gate.ps1

````Current
try { Import-Module (Join-Path $PSScriptRoot '../lib/hook-payload/HookPayload.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'HookPayload.psm1' -ErrorRecord $_ }
# Shared command-line parser (issue #545), read by the scope filter, the PR-number reader, and the direct-merge leg.
try { . (Join-Path $PSScriptRoot 'hook-command-scanner.ps1') } catch { Add-HookDependencyFailure -Name 'hook-command-scanner.ps1' -ErrorRecord $_ }
````

````Prior
try { Import-Module (Join-Path $PSScriptRoot '../lib/hook-payload/HookPayload.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'HookPayload.psm1' -ErrorRecord $_ }
# Shared command-line parser (issue #545), consumed by the scope filter in
# Invoke-EpicMergeGateDecision and by Get-EpicMergeGateCommandPrNumber.
try { . (Join-Path $PSScriptRoot 'hook-command-scanner.ps1') } catch { Add-HookDependencyFailure -Name 'hook-command-scanner.ps1' -ErrorRecord $_ }
````

### Revert Block: .claude/hooks/enforce-epic-merge-gate.ps1

````Current
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-release.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-release.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-direct.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-direct.ps1' -ErrorRecord $_ }

function ConvertFrom-EpicMergeGateJson {
````

````Prior
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-release.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-release.ps1' -ErrorRecord $_ }

function ConvertFrom-EpicMergeGateJson {
````

### Revert Block: .claude/hooks/enforce-epic-merge-gate.ps1

````Current
    $commandText = Get-ClaudeHookToolInputString -ToolInput $payload.Value -Name 'command'
    if (-not $commandText) { return Get-EpicMergeGateAllowDecision }
    $direct = Get-EpicMergeGateDirectMergeDecision -CommandText $commandText -GetSessionRoot { Get-EpicMergeGateSessionWorktreeRoot } -ReadEpicCheckpointText { param($Root) Get-EpicOrchestratorCheckpointContent -Path (Get-WorktreeRunCheckpointPath -Kind epic -WorktreeRoot $Root) } -ReadChildCheckpointText { param($Root) Get-ChildOrchestratorCheckpointContent -Path (Get-WorktreeRunCheckpointPath -Kind item -WorktreeRoot $Root) }
    if ($direct.Applies) { if ($direct.Allowed) { return Get-EpicMergeGateAllowDecision } else { return Get-EpicMergeGateBlockDecision -Reason $direct.Reason } }

    # Scope (issue #952): every gh pr merge invocation except a pure --disable-auto, and every gh api
````

````Prior
    $commandText = Get-ClaudeHookToolInputString -ToolInput $payload.Value -Name 'command'
    if (-not $commandText) {
        return Get-EpicMergeGateAllowDecision
    }

    # Scope (issue #952): every gh pr merge invocation except a pure --disable-auto, and every gh api
````

### Revert Block: .codex/hooks/enforce-epic-merge-gate.ps1

````Current
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-release.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-release.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-direct.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-direct.ps1' -ErrorRecord $_ }

# Reason codes for the standalone-merge authorization branch (issue #670), spelled
````

````Prior
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-release.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-release.ps1' -ErrorRecord $_ }

# Reason codes for the standalone-merge authorization branch (issue #670), spelled
````

### Revert Block: .codex/hooks/enforce-epic-merge-gate.ps1

````Current
        [AllowNull()][AllowEmptyString()][string] $EpicCheckpointRaw,
        [AllowNull()][AllowEmptyString()][string] $RepositoryRoot,
        [AllowNull()][scriptblock] $ReadEpicCheckpointText,
        [AllowNull()][scriptblock] $ReadChildCheckpointText
    )
````

````Prior
        [AllowNull()][AllowEmptyString()][string] $EpicCheckpointRaw,
        [AllowNull()][AllowEmptyString()][string] $RepositoryRoot
    )
````

### Revert Block: .codex/hooks/enforce-epic-merge-gate.ps1

````Current
    $command = [string]$payload.tool_input.command
    # Direct-merge leg (issue #1246): runs before the scope filter when the readers are supplied; it decides only when Applies holds.
    if ($null -ne $ReadEpicCheckpointText -and $null -ne $ReadChildCheckpointText) {
        $sessionRoot = $RepositoryRoot
        $direct = Get-EpicMergeGateDirectMergeDecision -CommandText $command -GetSessionRoot ({ $sessionRoot }.GetNewClosure())-ReadEpicCheckpointText $ReadEpicCheckpointText -ReadChildCheckpointText $ReadChildCheckpointText
        if ($direct.Applies) { if ($direct.Allowed) { return $null } else { return [ordered]@{ hookSpecificOutput = [ordered]@{ hookEventName = 'PreToolUse'; permissionDecision = 'deny'; permissionDecisionReason = $direct.Reason } } } }
    }
    # Scope (issue #952): every gh pr merge invocation except a pure --disable-auto, and every gh api
````

````Prior
    $command = [string]$payload.tool_input.command
    # Scope (issue #952): every gh pr merge invocation except a pure --disable-auto, and every gh api
````

### Revert Block: .codex/hooks/enforce-epic-merge-gate.ps1

````Current
    $epicRaw = if (Test-Path -LiteralPath $epicPath -PathType Leaf) { Get-Content -Raw -LiteralPath $epicPath } else { '' }
    $readEpic = { param($Root) $p = Join-Path $Root 'artifacts/orchestration/epic-orchestrator-state.json'; if (Test-Path -LiteralPath $p -PathType Leaf) { Get-Content -Raw -LiteralPath $p } else { $null } }
    $readChild = { param($Root) $p = Join-Path $Root 'artifacts/orchestration/orchestrator-state.json'; if (Test-Path -LiteralPath $p -PathType Leaf) { Get-Content -Raw -LiteralPath $p } else { $null } }
    $decision = Invoke-CodexEpicMergeDecision -PayloadRaw $payloadRaw -ChildCheckpointRaw $childRaw -EpicCheckpointRaw $epicRaw -RepositoryRoot $repositoryRoot -ReadEpicCheckpointText $readEpic -ReadChildCheckpointText $readChild
    if ($null -ne $decision) {
````

````Prior
    $epicRaw = if (Test-Path -LiteralPath $epicPath -PathType Leaf) { Get-Content -Raw -LiteralPath $epicPath } else { '' }
    $decision = Invoke-CodexEpicMergeDecision -PayloadRaw $payloadRaw -ChildCheckpointRaw $childRaw -EpicCheckpointRaw $epicRaw -RepositoryRoot $repositoryRoot
    if ($null -ne $decision) {
````

### Revert Block: .claude/hooks/enforce-completion-helpers.ps1

````Current
}

function Test-CompletionFastMode {
    <#
    .SYNOPSIS
        Returns $true when a checkpoint is a fast-mode epic child (issue #1246).
    .DESCRIPTION
        Pure predicate: Test-CompletionChildCiIntegrationOnly holds and fast_mode is the JSON
        boolean true (ordinal key). A fast-mode child merges into its integration branch without a
        pull request, so the completion-consistency hook does not require its pr_gate evidence.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [AllowNull()]
        $Payload
    )

    if (-not (Test-CompletionChildCiIntegrationOnly -Payload $Payload)) {
        return $false
    }
    if (@($Payload.PSObject.Properties.Name) -cnotcontains 'fast_mode') {
        return $false
    }
    $fastMode = $Payload.fast_mode
    return ($fastMode -is [bool] -and $fastMode)
}
````

````Prior
}
````

### Revert Block: .codex/hooks/enforce-completion-helpers.ps1

````Current
}

function Test-CompletionFastMode {
    <#
    .SYNOPSIS
        Returns $true when a checkpoint is a fast-mode epic child (issue #1246).
    .DESCRIPTION
        Pure predicate: Test-CompletionChildCiIntegrationOnly holds and fast_mode is the JSON
        boolean true (ordinal key). A fast-mode child merges into its integration branch without a
        pull request, so the completion-consistency hook does not require its pr_gate evidence.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [AllowNull()]
        $Payload
    )

    if (-not (Test-CompletionChildCiIntegrationOnly -Payload $Payload)) {
        return $false
    }
    if (@($Payload.PSObject.Properties.Name) -cnotcontains 'fast_mode') {
        return $false
    }
    $fastMode = $Payload.fast_mode
    return ($fastMode -is [bool] -and $fastMode)
}
````

````Prior
}
````

### Revert Block: .claude/hooks/enforce-completion-consistency.ps1

````Current
    }
    if ((Test-RouteRequiresPrGate @prGateArgs) -and -not (Test-CompletionFastMode -Payload $Payload)) {
        $prGate = $null
````

````Prior
    }
    if (Test-RouteRequiresPrGate @prGateArgs) {
        $prGate = $null
````

### Revert Block: .codex/hooks/enforce-completion-consistency.ps1

````Current
    }
    if ((Test-RouteRequiresPrGate @prGateArgs) -and -not (Test-CompletionFastMode -Payload $Payload)) {
        $prGate = $null
````

````Prior
    }
    if (Test-RouteRequiresPrGate @prGateArgs) {
        $prGate = $null
````

### Revert Block: .claude/hooks/hook-epic-fan-in.ps1

````Current
        after one optional docs/features/active/ or docs/features/completed/ prefix, a
        merge_commit_sha of 40 or 64 lowercase hex characters, and an integer pr_number above 0 or
        a null pr_number with such a direct_merge.head_sha (#1246): docs/features/active/<basename>/
        and docs/features/completed/<basename>/. The status document is added when one qualifies.
    .OUTPUTS
````

````Prior
        after one optional docs/features/active/ or docs/features/completed/ prefix, a
        merge_commit_sha of 40 or 64 lowercase hex characters, and an integer pr_number above
        0: docs/features/active/<basename>/ and docs/features/completed/<basename>/. The status
        document is added when at least one feature qualifies.
    .OUTPUTS
````

### Revert Block: .claude/hooks/hook-epic-fan-in.ps1

````Current
        if ($null -eq $sha -or $sha.Value -isnot [string] -or $sha.Value -cnotmatch '^([0-9a-f]{40}|[0-9a-f]{64})\z') { continue }
        if (-not (($null -ne $pr -and ($pr.Value -is [int] -or $pr.Value -is [long]) -and $pr.Value -gt 0) -or ($null -ne $pr -and $null -eq $pr.Value -and $null -ne $feature.PSObject.Properties['direct_merge'] -and $null -ne $feature.direct_merge -and $null -ne $feature.direct_merge.PSObject.Properties['head_sha'] -and $feature.direct_merge.head_sha -is [string] -and $feature.direct_merge.head_sha -cmatch '^([0-9a-f]{40}|[0-9a-f]{64})\z'))) { continue }
        $roots.Add("docs/features/active/$basename/")
````

````Prior
        if ($null -eq $sha -or $sha.Value -isnot [string] -or $sha.Value -cnotmatch '^([0-9a-f]{40}|[0-9a-f]{64})\z') { continue }
        if ($null -eq $pr -or -not ($pr.Value -is [int] -or $pr.Value -is [long]) -or $pr.Value -le 0) { continue }
        $roots.Add("docs/features/active/$basename/")
````

### Revert Block: .codex/hooks/hook-epic-fan-in.ps1

````Current
        after one optional docs/features/active/ or docs/features/completed/ prefix, a
        merge_commit_sha of 40 or 64 lowercase hex characters, and an integer pr_number above 0 or
        a null pr_number with such a direct_merge.head_sha (#1246): docs/features/active/<basename>/
        and docs/features/completed/<basename>/. The status document is added when one qualifies.
    .OUTPUTS
````

````Prior
        after one optional docs/features/active/ or docs/features/completed/ prefix, a
        merge_commit_sha of 40 or 64 lowercase hex characters, and an integer pr_number above
        0: docs/features/active/<basename>/ and docs/features/completed/<basename>/. The status
        document is added when at least one feature qualifies.
    .OUTPUTS
````

### Revert Block: .codex/hooks/hook-epic-fan-in.ps1

````Current
        if ($null -eq $sha -or $sha.Value -isnot [string] -or $sha.Value -cnotmatch '^([0-9a-f]{40}|[0-9a-f]{64})\z') { continue }
        if (-not (($null -ne $pr -and ($pr.Value -is [int] -or $pr.Value -is [long]) -and $pr.Value -gt 0) -or ($null -ne $pr -and $null -eq $pr.Value -and $null -ne $feature.PSObject.Properties['direct_merge'] -and $null -ne $feature.direct_merge -and $null -ne $feature.direct_merge.PSObject.Properties['head_sha'] -and $feature.direct_merge.head_sha -is [string] -and $feature.direct_merge.head_sha -cmatch '^([0-9a-f]{40}|[0-9a-f]{64})\z'))) { continue }
        $roots.Add("docs/features/active/$basename/")
````

````Prior
        if ($null -eq $sha -or $sha.Value -isnot [string] -or $sha.Value -cnotmatch '^([0-9a-f]{40}|[0-9a-f]{64})\z') { continue }
        if ($null -eq $pr -or -not ($pr.Value -is [int] -or $pr.Value -is [long]) -or $pr.Value -le 0) { continue }
        $roots.Add("docs/features/active/$basename/")
````

### Revert Block: .claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1

````Current
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateRoutingContract.psm1') -Force -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateFastMode.psm1') -Force -ErrorAction Stop

# The two optional keys the M3 leg re-validates, guarded on key presence so an
````

````Prior
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateRoutingContract.psm1') -Force -ErrorAction Stop

# The two optional keys the M3 leg re-validates, guarded on key presence so an
````

### Revert Block: .claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1

````Current
    $errors.AddRange([string[]]@(Get-OrchestratorStateCompletionCiGateError -State $state))
    # Epic fast mode (issue #1246) requires the child CI opt-out.
    $errors.AddRange([string[]]@(Get-OrchestratorStateFastModeChildCiError -State $state))
    $errors.AddRange([string[]]@(Get-OrchestratorStatePhaseCompletenessError -State $state))
````

````Prior
    $errors.AddRange([string[]]@(Get-OrchestratorStateCompletionCiGateError -State $state))
    $errors.AddRange([string[]]@(Get-OrchestratorStatePhaseCompletenessError -State $state))
````

### Revert Block: .claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1

````Current
}

function Get-OrchestratorStateFastModeCompletionError {
    <#
    .SYNOPSIS
        Return the completion errors the fast-mode corpus pins (issue #1246).
    .DESCRIPTION
        Mirrors Python collect_fast_mode_completion_errors: the pr_gate errors, then
        the agent-receipt errors of the routing contract, then the fast-mode child_ci
        error, in that order, byte-identical to the corpus
        tests/fixtures/orchestrator_state_fast_mode/.
    .PARAMETER State
        The parsed checkpoint object.
    .OUTPUTS
        System.String[] - the ordered fast-mode completion errors.
    #>
    [CmdletBinding()]
    [OutputType([string[]])]
    param([Parameter(Mandatory = $true)][psobject] $State)

    $errors = [System.Collections.Generic.List[string]]::new()
    $errors.AddRange([string[]]@(Get-OrchestratorStateCompletionPrGateError -State $State))
    # Keep only the agent-receipt errors of the routing contract: the corpus pins the
    # pr-author waiver, not the skill, MCP, or list-field requirements.
    foreach ($routingError in @(Get-OrchestratorStateRoutingContractError -State $State)) {
        if ($routingError.StartsWith('Checkpoint missing required agent receipt: ', [System.StringComparison]::Ordinal)) { $errors.Add($routingError) }
    }
    $errors.AddRange([string[]]@(Get-OrchestratorStateFastModeChildCiError -State $State))
    return $errors.ToArray()
}

Export-ModuleMember -Function Test-OrchestratorStateCompletionReadiness, Get-OrchestratorStateFastModeCompletionError
````

````Prior
}

Export-ModuleMember -Function Test-OrchestratorStateCompletionReadiness
````

### Revert Block: .claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1

````Current
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateRoutingMatrix.psm1') -Force -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateFastMode.psm1') -Force -ErrorAction Stop

# The six step-status keys, in report order.
````

````Prior
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateRoutingMatrix.psm1') -Force -ErrorAction Stop

# The six step-status keys, in report order.
````

### Revert Block: .claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1

````Current
    $prGate = (Get-CheckpointObjectMember -Owner $State -Name 'pr_gate').Value
    # A fast-mode epic child opens no pull request (issue #1246), so an absent pr_gate
    # is not an error for it; a present pr_gate is still shape-checked.
    if ($null -eq $prGate -and (Test-OrchestratorStateChildFastMode -State $State)) { return $errors.ToArray() }
    $missing = @(Get-MissingGateKey -Value $prGate -GateKey $script:PR_GATE_KEYS)
````

````Prior
    $prGate = (Get-CheckpointObjectMember -Owner $State -Name 'pr_gate').Value
    $missing = @(Get-MissingGateKey -Value $prGate -GateKey $script:PR_GATE_KEYS)
````

### Revert Block: .claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1

````Current
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateIssueAdoption.psm1') -Force -ErrorAction Stop
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateFastMode.psm1') -Force -ErrorAction Stop

# The promotion-entry MCP tools and the promotion type that triggers substitution.
````

````Prior
Import-Module (Join-Path -Path $PSScriptRoot -ChildPath 'OrchestratorStateIssueAdoption.psm1') -Force -ErrorAction Stop

# The promotion-entry MCP tools and the promotion type that triggers substitution.
````

### Revert Block: .claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1

````Current
    $actualAgents = @(Get-CheckpointReceiptAgentName -State $State)
    # A fast-mode epic child opens no pull request (issue #1246), so only its
    # pr-author receipt is waived; every other agent receipt is still required.
    $fastChild = Test-OrchestratorStateChildFastMode -State $State
    foreach ($agent in $requiredAgents) {
````

````Prior
    $actualAgents = @(Get-CheckpointReceiptAgentName -State $State)
    foreach ($agent in $requiredAgents) {
````

### Revert Block: .claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1

````Current
        if ($fastChild -and $agent -ceq 'pr-author') { continue }
        if ($actualAgents -cnotcontains $agent) {
````

````Prior
        if ($actualAgents -cnotcontains $agent) {
````

### Revert Block: extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json

````Current
    ".claude/hooks/enforce-epic-merge-gate-release.ps1",
    ".claude/hooks/enforce-epic-merge-gate-direct.ps1",
    ".claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1",
````

````Prior
    ".claude/hooks/enforce-epic-merge-gate-release.ps1",
    ".claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1",
````

### Revert Block: extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json

````Current
    ".claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1",
    ".claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1",
    ".claude/lib/orchestrator-state/OrchestratorStateCheckpointValue.psm1",
````

````Prior
    ".claude/lib/orchestrator-state/OrchestratorStateCompletion.psm1",
    ".claude/lib/orchestrator-state/OrchestratorStateCheckpointValue.psm1",
````

### Revert Block: extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json

````Current
    ".codex/hooks/enforce-epic-merge-gate-release.ps1",
    ".codex/hooks/enforce-epic-merge-gate-direct.ps1",
    ".codex/hooks/enforce-epic-planning-only.ps1",
````

````Prior
    ".codex/hooks/enforce-epic-merge-gate-release.ps1",
    ".codex/hooks/enforce-epic-planning-only.ps1",
````

### Revert Block: scripts/dev_tools/_orchestrator_state_route_gates.py

````Current
    "_string_list",
    "FAST_MODE_CHILD_CI_ERROR",
    "is_child_fast_mode",
    "validate_fast_mode_child_ci",
]
````

````Prior
    "_string_list",
]
````

### Revert Block: scripts/dev_tools/_orchestrator_state_route_gates.py

````Current
PR_GATE_KEYS = ("pr_number", "pr_url", "head_branch", "head_sha")
# Epic fast mode (issue #1246): the child_ci value the fast predicate requires and
# the completion error for a fast-mode checkpoint that records any other value.
FAST_MODE_CHILD_CI_VALUE = "integration_only"
FAST_MODE_CHILD_CI_ERROR = (
    "Checkpoint completion validation failed: fast_mode requires child_ci "
    "integration_only."
)
# Mandatory canonical phases that must appear in `completed_steps` for a given
````

````Prior
PR_GATE_KEYS = ("pr_number", "pr_url", "head_branch", "head_sha")
# Mandatory canonical phases that must appear in `completed_steps` for a given
````

### Revert Block: scripts/dev_tools/_orchestrator_state_route_gates.py

````Current
    pr_gate: object = state.get("pr_gate")
    # A fast-mode epic child opens no pull request (issue #1246), so an absent
    # pr_gate is not an error for it; a present pr_gate is still shape-checked.
    if pr_gate is None and is_child_fast_mode(state):
        return []
    missing = _missing_pr_gate_keys(pr_gate)
````

````Prior
    pr_gate: object = state.get("pr_gate")
    missing = _missing_pr_gate_keys(pr_gate)
````

### Revert Block: scripts/dev_tools/_orchestrator_state_route_gates.py

````Current
    return []


def is_child_fast_mode(state: dict[str, Any]) -> bool:
    """Report whether a checkpoint is a fast-mode epic child (issue #1246).

    Purpose:
        Restate the #1233 child CI opt-out predicate inline (importing it from
        the validator module would form an import cycle) and add the fast-mode
        key, so the PR-gate and pr-author receipt waivers apply only to a child
        that merges into its integration branch without a pull request.

    Args:
        state (dict[str, Any]): Parsed checkpoint state.

    Returns:
        bool: True only when `epic_mode` and `fast_mode` are the JSON boolean
        true and `child_ci` is exactly the string `integration_only`.

    Raises:
        None.
    """
    child_ci = state.get("child_ci")
    return (
        state.get("epic_mode") is True
        and isinstance(child_ci, str)
        and child_ci == FAST_MODE_CHILD_CI_VALUE
        and state.get("fast_mode") is True
    )


def validate_fast_mode_child_ci(state: dict[str, Any]) -> list[str]:
    """Reject a fast-mode epic child that does not opt out of per-child CI.

    Args:
        state (dict[str, Any]): Parsed checkpoint state.

    Returns:
        list[str]: The single fast-mode error when `epic_mode` and `fast_mode`
        are the JSON boolean true and `child_ci` is not exactly
        `integration_only`; otherwise an empty list.

    Raises:
        None.
    """
    child_ci = state.get("child_ci")
    # Fast mode implies the #1233 opt-out; any other child_ci value, including a
    # case variant or an absent key, is a malformed fast-mode child.
    if (
        state.get("epic_mode") is True
        and state.get("fast_mode") is True
        and not (isinstance(child_ci, str) and child_ci == FAST_MODE_CHILD_CI_VALUE)
    ):
        return [FAST_MODE_CHILD_CI_ERROR]
    return []


def _string_list(value: object) -> list[str] | None:
````

````Prior
    return []


def _string_list(value: object) -> list[str] | None:
````

### Revert Block: scripts/dev_tools/_orchestrator_state_routing.py

````Current
from scripts.dev_tools._orchestrator_state_route_gates import (
    FAST_MODE_CHILD_CI_ERROR,
    MANDATORY_ROUTE_PHASES,
````

````Prior
from scripts.dev_tools._orchestrator_state_route_gates import (
    MANDATORY_ROUTE_PHASES,
````

### Revert Block: scripts/dev_tools/_orchestrator_state_routing.py

````Current
    _string_list,
    is_child_fast_mode,
    load_routing_matrix,
````

````Prior
    _string_list,
    load_routing_matrix,
````

### Revert Block: scripts/dev_tools/_orchestrator_state_routing.py

````Current
    validate_completion_pr_gate,
    validate_fast_mode_child_ci,
    validate_phase_completeness,
````

````Prior
    validate_completion_pr_gate,
    validate_phase_completeness,
````

### Revert Block: scripts/dev_tools/_orchestrator_state_routing.py

````Current
)

# Epic fast mode (issue #1246): the only agent receipt a fast-mode child may omit,
# and the error prefix the fast-mode corpus reader keeps from the routing errors.
FAST_MODE_WAIVED_AGENT = "pr-author"
AGENT_RECEIPT_ERROR_PREFIX = "Checkpoint missing required agent receipt: "

# Declare the module's exported surface. The route-gate and promotion-tool names
````

````Prior
)

# Declare the module's exported surface. The route-gate and promotion-tool names
````

### Revert Block: scripts/dev_tools/_orchestrator_state_routing.py

````Current
    "validate_routing_contract",
    "FAST_MODE_CHILD_CI_ERROR",
    "is_child_fast_mode",
    "validate_fast_mode_child_ci",
    "collect_fast_mode_completion_errors",
]
````

````Prior
    "validate_routing_contract",
]
````

### Revert Block: scripts/dev_tools/_orchestrator_state_routing.py

````Current
    actual_agents = _receipt_agents(state)
    fast_child = is_child_fast_mode(state)
    # A fast-mode epic child opens no pull request (issue #1246), so only its
    # pr-author receipt is waived; every other agent receipt is still required.
    for agent in required_agents:
````

````Prior
    actual_agents = _receipt_agents(state)
    for agent in required_agents:
````

### Revert Block: scripts/dev_tools/_orchestrator_state_routing.py

````Current
        if fast_child and agent == FAST_MODE_WAIVED_AGENT:
            continue
        if agent not in actual_agents:
````

````Prior
        if agent not in actual_agents:
````

### Revert Block: scripts/dev_tools/_orchestrator_state_routing.py

````Current
    return errors


def collect_fast_mode_completion_errors(
    state: dict[str, Any], *, routing_matrix: dict[str, Any] | None = None
) -> list[str]:
    """Return the completion errors the fast-mode corpus pins (issue #1246).

    Purpose:
        Give the shared corpus `tests/fixtures/orchestrator_state_fast_mode/` one
        entry point whose output the TypeScript and PowerShell readers reproduce
        byte for byte.

    Args:
        state (dict[str, Any]): Parsed checkpoint state.
        routing_matrix (dict[str, Any] | None): Optional pre-loaded routing
            matrix forwarded to the PR-gate and routing checks.

    Returns:
        list[str]: The `pr_gate` errors, then the agent-receipt errors of the
        routing contract, then the fast-mode `child_ci` error, in that order.

    Raises:
        None.

    Side Effects:
        Reads the routing matrix from disk when `routing_matrix` is None.
    """
    errors = validate_completion_pr_gate(state, routing_matrix=routing_matrix)
    # Keep only the agent-receipt errors of the routing contract: the corpus pins
    # the pr-author waiver, not the skill, MCP, or list-field requirements.
    errors.extend(
        error
        for error in validate_routing_contract(state, routing_matrix=routing_matrix)
        if error.startswith(AGENT_RECEIPT_ERROR_PREFIX)
    )
    errors.extend(validate_fast_mode_child_ci(state))
    return errors
````

````Prior
    return errors
````

### Revert Block: scripts/dev_tools/validate_orchestrator_state.py

````Current
    validate_completion_pr_gate,
    validate_fast_mode_child_ci,
    validate_phase_completeness,
````

````Prior
    validate_completion_pr_gate,
    validate_phase_completeness,
````

### Revert Block: scripts/dev_tools/validate_orchestrator_state.py

````Current
            errors.extend(validate_completion_gate_evidence(state_map))
        # Epic fast mode (issue #1246) requires the child CI opt-out.
        errors.extend(validate_fast_mode_child_ci(state_map))
        errors.extend(validate_phase_completeness(state_map))
````

````Prior
            errors.extend(validate_completion_gate_evidence(state_map))
        errors.extend(validate_phase_completeness(state_map))
````

### Revert Block: extensions/drm-harness/src/lib/validate/orchestrator-state-completion.ts

````Current
} from "./orchestrator-state-routing";
import { isChildFastMode } from "./orchestrator-state-fast-mode";

/** Keys required on the completion PR gate. */
````

````Prior
} from "./orchestrator-state-routing";

/** Keys required on the completion PR gate. */
````

### Revert Block: extensions/drm-harness/src/lib/validate/orchestrator-state-completion.ts

````Current
  const prGate = state["pr_gate"];
  // A fast-mode epic child opens no pull request (issue #1246), so an absent
  // pr_gate is not an error for it; a present pr_gate is still shape-checked.
  if ((prGate === undefined || prGate === null) && isChildFastMode(state)) {
    return [];
  }
  const missing = missingObjectKeys(prGate, PR_GATE_KEYS);
````

````Prior
  const prGate = state["pr_gate"];
  const missing = missingObjectKeys(prGate, PR_GATE_KEYS);
````

### Revert Block: extensions/drm-harness/src/lib/validate/orchestrator-state-routing.ts

````Current
import { resolveIssueAdoption } from "./orchestrator-state-issue-adoption";
import { isChildFastMode } from "./orchestrator-state-fast-mode";

/** The only agent receipt a fast-mode epic child may omit (issue #1246). */
const FAST_MODE_WAIVED_AGENT = "pr-author";

/**
````

````Prior
import { resolveIssueAdoption } from "./orchestrator-state-issue-adoption";

/**
````

### Revert Block: extensions/drm-harness/src/lib/validate/orchestrator-state-routing.ts

````Current
  const actualAgents = receiptAgents(state);
  const fastChild = isChildFastMode(state);
  // A fast-mode epic child opens no pull request (issue #1246), so only its
  // pr-author receipt is waived; every other agent receipt is still required.
  for (const agent of requiredAgents) {
````

````Prior
  const actualAgents = receiptAgents(state);
  for (const agent of requiredAgents) {
````

### Revert Block: extensions/drm-harness/src/lib/validate/orchestrator-state-routing.ts

````Current
    if (fastChild && agent === FAST_MODE_WAIVED_AGENT) {
      continue;
    }
    if (!actualAgents.has(agent)) {
````

````Prior
    if (!actualAgents.has(agent)) {
````

### Revert Block: extensions/drm-harness/src/lib/validate/orchestrator-state-core.ts

````Current
import { validateCompletionGateEvidence } from "./orchestrator-state-child-ci";
import { validateFastModeChildCi } from "./orchestrator-state-fast-mode";

// Re-export the completion-gate constants the core ports historically carried so
````

````Prior
import { validateCompletionGateEvidence } from "./orchestrator-state-child-ci";

// Re-export the completion-gate constants the core ports historically carried so
````

### Revert Block: extensions/drm-harness/src/lib/validate/orchestrator-state-core.ts

````Current
export { VALID_BLOCKED_REASONS };

/** Error prefix of the routing contract's agent-receipt errors. */
const AGENT_RECEIPT_ERROR_PREFIX =
  "Checkpoint missing required agent receipt: ";

/**
 * Return the completion errors the fast-mode corpus pins (issue #1246).
 *
 * Mirrors Python `collect_fast_mode_completion_errors`: the `pr_gate` errors,
 * then the agent-receipt errors of the routing contract, then the fast-mode
 * `child_ci` error, in that order, byte-identical to the corpus
 * `tests/fixtures/orchestrator_state_fast_mode/`.
 *
 * @param state Checkpoint state object.
 * @param routingMatrix The routing matrix, as {@link loadRoutingMatrix} returns it.
 * @returns The ordered fast-mode completion errors.
 */
export function collectFastModeCompletionErrors(
  state: Record<string, unknown>,
  routingMatrix: unknown,
): string[] {
  return [
    ...validateCompletionPrGate(state, { routingMatrix }),
    ...validateRoutingContract(state, { routingMatrix }).filter((error) =>
      error.startsWith(AGENT_RECEIPT_ERROR_PREFIX),
    ),
    ...validateFastModeChildCi(state),
  ];
}

/**
````

````Prior
export { VALID_BLOCKED_REASONS };

/**
````

### Revert Block: extensions/drm-harness/src/lib/validate/orchestrator-state-core.ts

````Current
    }
    // Epic fast mode (issue #1246) requires the child CI opt-out.
    errors.push(...validateFastModeChildCi(stateMap));
    errors.push(...validatePhaseCompleteness(stateMap));
````

````Prior
    }
    errors.push(...validatePhaseCompleteness(stateMap));
````

### Revert Block: extensions/drm-harness/jest.config.cjs

````Current
    },
    // Issue #1246: the epic fast-mode predicates of the completion validators.
    "./src/lib/validate/orchestrator-state-fast-mode.ts": {
      lines: 85,
      branches: 75,
    },
    "./src/lib/validate/orchestration-artifacts.ts": {
````

````Prior
    },
    "./src/lib/validate/orchestration-artifacts.ts": {
````

### Revert Block: tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py

````Current
import pytest

import scripts.dev_tools._orchestrator_state_routing as routing
import scripts.dev_tools.validate_orchestrator_state as state_validator
````

````Prior
import pytest

import scripts.dev_tools.validate_orchestrator_state as state_validator
````

### Revert Block: tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py

````Current
)

FAST_MODE_CORPUS_DIR = CHILD_CI_CORPUS_DIR.parent / "orchestrator_state_fast_mode"
# The committed fast-mode corpus size (issue #1246); the TypeScript and PowerShell
# readers pin the same count, so a missing or extra case fails in every runtime.
FAST_MODE_CORPUS_COUNT = 10
FAST_MODE_CORPUS_PATHS = tuple(sorted(FAST_MODE_CORPUS_DIR.glob("*.json")))


def test_require_complete_rejects_missing_ci_gate() -> None:
````

````Prior
)


def test_require_complete_rejects_missing_ci_gate() -> None:
````

### Revert Block: tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py

````Current
    assert _child_ci_gate_errors(errors) == [CI_GATE_SHAPE_ERROR]


@pytest.mark.parametrize(
    "path", FAST_MODE_CORPUS_PATHS, ids=[path.stem for path in FAST_MODE_CORPUS_PATHS]
)
def test_fast_mode_corpus_matches_expected_errors(path: Path) -> None:
    """Assert the fast-mode completion errors equal the ordered corpus errors.

    Args:
        path (Path): One fast-mode corpus file (issue #1246).
    """
    # Arrange
    fixture = _load_child_ci_fixture(path)

    # Act
    observed = routing.collect_fast_mode_completion_errors(fixture["checkpoint"])

    # Assert
    assert fixture["name"] == path.stem
    assert observed == fixture["expected_errors"]


def test_fast_mode_corpus_count_equals_committed_count() -> None:
    """Pin the fast-mode corpus to its committed case count."""

    # Arrange and act
    discovered = len(FAST_MODE_CORPUS_PATHS)

    # Assert
    assert discovered == FAST_MODE_CORPUS_COUNT


def test_require_complete_reports_fast_mode_child_ci_error() -> None:
    """Report the fast-mode error after the gate evidence in full validation."""

    # Arrange
    state = _build_opted_out_complete_state()
    state["fast_mode"] = True
    state["child_ci"] = "per_child"

    # Act
    errors = state_validator.validate_orchestrator_state_text(
        json.dumps(state), require_complete=True
    )

    # Assert
    assert routing.FAST_MODE_CHILD_CI_ERROR in errors
    assert errors.index(routing.FAST_MODE_CHILD_CI_ERROR) > errors.index(
        CI_GATE_SHAPE_ERROR
    )


def test_require_complete_waives_pr_gate_for_fast_child() -> None:
    """Report no pr_gate error for a fast-mode child that has no pr_gate."""

    # Arrange
    state = _build_opted_out_complete_state()
    state["route_id"] = "large"
    state["fast_mode"] = True
    state.pop("pr_gate", None)

    # Act
    errors = state_validator.validate_orchestrator_state_text(
        json.dumps(state), require_complete=True
    )

    # Assert
    assert not [error for error in errors if "pr_gate" in error]
    assert routing.FAST_MODE_CHILD_CI_ERROR not in errors
````

````Prior
    assert _child_ci_gate_errors(errors) == [CI_GATE_SHAPE_ERROR]
````

### Revert Block: tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1

````Current
    }

    Context 'epic fast mode (issue #1246)' {
        BeforeAll {
            $script:fastPrGateMatrix = {
                [pscustomobject]@{ routes = [pscustomobject]@{ large = [pscustomobject]@{ requires_pr_gate = $true } } }
            }

            # Builds a fast-mode large-route child completion payload with no pr_gate; RemoveGate drops local_qc_gate.
            function ConvertTo-FastModeCompletionPayload {
                param([switch] $RemoveGate)

                $payload = @{
                    next_step        = 'complete'
                    'issue-num'      = '1246'
                    'feature-folder' = 'docs/features/active/feature-1246'
                    path_selected    = 'large'
                    epic_mode        = $true
                    child_ci         = 'integration_only'
                    fast_mode        = $true
                    local_qc_gate    = @{ conclusion = 'success'; head_sha = '3f2a9c1e5b7d4a6f8e0c2b4d6a8f0e1c3b5d7a9f'; evidence_path = 'docs/features/active/feature-1246/evidence/qa-gates/local-qc-gate.2026-11-28T10-00.md'; verified_at = '2026-11-28T10:00:00Z' }
                }
                if ($RemoveGate) { $payload.Remove('local_qc_gate') }
                return $payload
            }
        }

        It 'allows DONE for a fast-mode large-route child without pr_gate' {
            # Arrange
            $json = ConvertTo-CheckpointToolInput -Payload (ConvertTo-FastModeCompletionPayload)

            # Act
            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw $json -FolderExistsCheck { param($p) $true } -RoutingMatrixReader $script:fastPrGateMatrix

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because ([string]$decision.hookSpecificOutput.permissionDecisionReason)
        }

        It 'denies DONE for a fast-mode child that lacks local_qc_gate' {
            # Arrange
            $json = ConvertTo-CheckpointToolInput -Payload (ConvertTo-FastModeCompletionPayload -RemoveGate)

            # Act
            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw $json -FolderExistsCheck { param($p) $true } -RoutingMatrixReader $script:fastPrGateMatrix

            # Assert
            $reason = [string]$decision.hookSpecificOutput.permissionDecisionReason
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $reason.Contains('local_qc_gate (object with') | Should -BeTrue -Because $reason
            $reason.Contains('pr_gate (object with') | Should -BeFalse -Because 'the fast-mode child needs no pr_gate'
        }

        It 'still requires pr_gate when fast_mode is not the JSON boolean true' {
            # Arrange
            $payload = ConvertTo-FastModeCompletionPayload
            $payload['fast_mode'] = 'true'
            $json = ConvertTo-CheckpointToolInput -Payload $payload

            # Act
            $reason = [string](Invoke-CompletionConsistencyDecision -ToolInputRaw $json -FolderExistsCheck { param($p) $true } -RoutingMatrixReader $script:fastPrGateMatrix).hookSpecificOutput.permissionDecisionReason

            # Assert
            $reason.Contains('pr_gate (object with') | Should -BeTrue -Because $reason
        }
    }
}
````

````Prior
    }
}
````

### Revert Block: tests/scripts/codex-hooks/codex-completion-consistency-hook.Tests.ps1

````Current
    }

    Context 'epic fast mode (issue #1246)' {
        BeforeAll {
            function ConvertTo-FastModeContent {
                <#
                    Builds the JSON content of a fast-mode child completion checkpoint on a route that
                    requires pr_gate, with no pr_gate; RemoveGate drops local_qc_gate.
                #>
                param([switch] $RemoveGate)

                $base = [ordered]@{
                    next_step        = 'complete'
                    route_id         = 'full-bug'
                    'issue-num'      = '1246'
                    'feature-folder' = '.dev/active/sample'
                    epic_mode        = $true
                    child_ci         = 'integration_only'
                    fast_mode        = $true
                    local_qc_gate    = [ordered]@{ conclusion = 'success'; head_sha = '3f2a9c1e5b7d4a6f8e0c2b4d6a8f0e1c3b5d7a9f'; evidence_path = '.dev/active/sample/evidence/qa-gates/local-qc-gate.2026-11-28T10-00.md'; verified_at = '2026-11-28T10:00:00Z' }
                }
                if ($RemoveGate) { $base.Remove('local_qc_gate') }
                return ($base | ConvertTo-Json -Compress -Depth 10)
            }
        }

        It 'allows DONE for a fast-mode child without pr_gate' {
            # Arrange
            $raw = @{ file_path = $script:CheckpointPath; content = (ConvertTo-FastModeContent) } | ConvertTo-Json -Compress

            # Act
            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw $raw -FolderExistsCheck $script:FolderPresent -RoutingMatrixReader $script:PrGateRoute

            # Assert
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'allow' -Because ([string]$decision.hookSpecificOutput.permissionDecisionReason)
        }

        It 'denies DONE for a fast-mode child that lacks local_qc_gate' {
            # Arrange
            $raw = @{ file_path = $script:CheckpointPath; content = (ConvertTo-FastModeContent -RemoveGate) } | ConvertTo-Json -Compress

            # Act
            $decision = Invoke-CompletionConsistencyDecision -ToolInputRaw $raw -FolderExistsCheck $script:FolderPresent -RoutingMatrixReader $script:PrGateRoute

            # Assert
            $reason = [string]$decision.hookSpecificOutput.permissionDecisionReason
            $decision.hookSpecificOutput.permissionDecision | Should -Be 'deny'
            $reason.Contains('local_qc_gate (object with') | Should -BeTrue -Because $reason
            $reason.Contains('pr_gate (object with') | Should -BeFalse -Because 'the fast-mode child needs no pr_gate'
        }
    }
}
````

````Prior
    }
}
````

### Revert Block: tests/scripts/codex-hooks/enforce-completion-helpers.Tests.ps1

````Current
}

Describe 'Test-CompletionFastMode (Codex helpers, issue #1246)' {
    It 'returns true for a fast-mode epic child' {
        $payload = '{"epic_mode":true,"child_ci":"integration_only","fast_mode":true}' | ConvertFrom-Json
        Test-CompletionFastMode -Payload $payload | Should -BeTrue
    }

    It 'returns false for <Label>' -ForEach @(
        @{ Label = 'an absent fast_mode'; Json = '{"epic_mode":true,"child_ci":"integration_only"}' }
        @{ Label = 'a string fast_mode'; Json = '{"epic_mode":true,"child_ci":"integration_only","fast_mode":"true"}' }
        @{ Label = 'a case-variant fast_mode key'; Json = '{"epic_mode":true,"child_ci":"integration_only","Fast_Mode":true}' }
        @{ Label = 'a fast_mode false'; Json = '{"epic_mode":true,"child_ci":"integration_only","fast_mode":false}' }
        @{ Label = 'a child_ci per_child'; Json = '{"epic_mode":true,"child_ci":"per_child","fast_mode":true}' }
    ) {
        Test-CompletionFastMode -Payload ($Json | ConvertFrom-Json) | Should -BeFalse
    }

    It 'returns false for a null payload' {
        Test-CompletionFastMode -Payload $null | Should -BeFalse
    }
}
````

````Prior
}
````

### Revert Block: tests/scripts/claude-hooks/hook-epic-fan-in.Tests.ps1

````Current
        }

        It 'qualifies the PR-less fast-mode form with a <Length>-character direct_merge.head_sha (issue #1246)' -ForEach @(
            @{ Length = 40; Head = ('ab12' * 10) }
            @{ Length = 64; Head = ('cd34' * 16) }
        ) {
            $json = '{"route_id":"epic","epic_feature_folder":"sample-epic","features":[{"feature_folder":"child-d","merge_status":"merged","merge_commit_sha":"' + ('ef56' * 10) + '","pr_number":null,"direct_merge":{"head_sha":"' + $Head + '"}}]}'
            @(Get-EpicMergedFeatureRoots -Checkpoint ($json | ConvertFrom-Json)) | Should -Be @('docs/features/active/child-d/', 'docs/features/completed/child-d/', 'docs/features/epics/sample-epic/epic-status.md')
        }

        It 'rejects the PR-less form when <Case> (issue #1246)' -ForEach @(
            @{ Case = 'direct_merge is absent'; Tail = '' }
            @{ Case = 'direct_merge is null'; Tail = ',"direct_merge":null' }
            @{ Case = 'direct_merge.head_sha is absent'; Tail = ',"direct_merge":{}' }
            @{ Case = 'direct_merge.head_sha is uppercase hex'; Tail = (',"direct_merge":{"head_sha":"' + ('AB12' * 10) + '"}') }
            @{ Case = 'direct_merge.head_sha has 39 characters'; Tail = (',"direct_merge":{"head_sha":"' + ('a' * 39) + '"}') }
            @{ Case = 'direct_merge.head_sha is not a string'; Tail = ',"direct_merge":{"head_sha":12345}' }
            @{ Case = 'direct_merge is a string'; Tail = (',"direct_merge":"' + ('ab12' * 10) + '"') }
        ) {
            $json = '{"route_id":"epic","epic_feature_folder":"sample-epic","features":[{"feature_folder":"child-d","merge_status":"merged","merge_commit_sha":"' + ('ef56' * 10) + '","pr_number":null' + $Tail + '}]}'
            @(Get-EpicMergedFeatureRoots -Checkpoint ($json | ConvertFrom-Json)).Count | Should -Be 0 -Because $Case
        }

        It 'rejects a PR-less fast-mode feature whose merge_commit_sha is invalid (issue #1246)' {
            $json = '{"route_id":"epic","epic_feature_folder":"sample-epic","features":[{"feature_folder":"child-d","merge_status":"merged","merge_commit_sha":"not-a-sha","pr_number":null,"direct_merge":{"head_sha":"' + ('ab12' * 10) + '"}}]}'
            @(Get-EpicMergedFeatureRoots -Checkpoint ($json | ConvertFrom-Json)).Count | Should -Be 0
        }

        It 'returns no root for a null checkpoint, absent features, or a null feature entry' {
````

````Prior
        }

        It 'returns no root for a null checkpoint, absent features, or a null feature entry' {
````

### Revert Block: tests/scripts/claude-lib/orchestrator-state/OrchestratorState.Manifest.Tests.ps1

````Current
        '.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.psm1',
        '.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.psm1',
        '.claude/lib/orchestrator-state/OrchestratorStateFastMode.psm1'
    )
````

````Prior
        '.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.psm1',
        '.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveDecision.psm1'
    )
````

### Revert Block: tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py

````Current
# pin stays live for both entries.
#
# RE-BASELINED by issue #1233. That change added the child CI opt-out
# (`child_ci: integration_only`) paragraphs to the epic skill: a list item of
# `## Epic Dependency Manifest`, a paragraph after item 6 of
# `## Epic Integration Branch Lifecycle`, a kickoff paragraph and a paragraph
# after `Epic-child CI verification (issue #1130)` in
# `## Merge-on-Green Kickoff Parameter`, and a paragraph of
# `## Epic-Level Checkpoint`. Only the skill digest moved; the agent digest is
# unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #1246. That change added one `Fast mode (issue #1246):`
# paragraph to each of `## Epic Dependency Manifest`,
# `## Merge-on-Green Kickoff Parameter`, `## Merge-Conflict Handling (Fan-In)`,
# `## Early Dependent Starts (early_start)`, and `## Epic-Level Checkpoint` of the
# epic skill. Only the skill digest moved; the agent digest is unchanged and the
# pin stays live for both entries.
#
# RE-BASELINED by issue #1270. That change made `model_budget.fable_policy` in
# `config/orchestration-routing.json` the single authority for the default: the
# `## Model Selection` sentence of the epic skill and a new paragraph of the epic
# agent's `## Delegation Model` section state that every child delegation prompt
# carries the resolved marker line. Both digests moved, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #1273. That change added the agent memory commit points:
# an additive index paragraph to `## Merge-Conflict Handling (Fan-In)` and an
# agent memory paragraph to `## Epic Integration Branch Lifecycle` of the epic
# skill. Only the skill digest moved; the agent digest is unchanged and the pin
# stays live for both entries.
#
# RE-BASELINED again by issue #1273 for the agent: the epic agent's
# `## Checkpoint Persistence` section gained the agent memory commit duty
# paragraph. Only the agent digest moved in this step, and the pin stays live for
# both entries.
PINNED_FROZEN_SURFACE_HASHES: tuple[tuple[str, str], ...] = (
    (
        ".claude/agents/epic-orchestrator.md",
        "af9df0f2e92d2cfaa35003bbd731d3131e373d2dba74f5b04f70f9034033a9c2",
    ),
    (
        ".claude/skills/epic-orchestrate/SKILL.md",
        "465003ac0867c3d7681065d84c9d31ae849a37bbac75b8697e78d0b32bba709e",
````

````Prior
# pin stays live for both entries.
#
# RE-BASELINED by issue #1233. That change added the child CI opt-out
# (`child_ci: integration_only`) paragraphs to the epic skill: a list item of
# `## Epic Dependency Manifest`, a paragraph after item 6 of
# `## Epic Integration Branch Lifecycle`, a kickoff paragraph and a paragraph
# after `Epic-child CI verification (issue #1130)` in
# `## Merge-on-Green Kickoff Parameter`, and a paragraph of
# `## Epic-Level Checkpoint`. Only the skill digest moved; the agent digest is
# unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #1270. That change made `model_budget.fable_policy` in
# `config/orchestration-routing.json` the single authority for the default: the
# `## Model Selection` sentence of the epic skill and a new paragraph of the epic
# agent's `## Delegation Model` section state that every child delegation prompt
# carries the resolved marker line. Both digests moved, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #1273. That change added the agent memory commit points:
# an additive index paragraph to `## Merge-Conflict Handling (Fan-In)` and an
# agent memory paragraph to `## Epic Integration Branch Lifecycle` of the epic
# skill. Only the skill digest moved; the agent digest is unchanged and the pin
# stays live for both entries.
#
# RE-BASELINED again by issue #1273 for the agent: the epic agent's
# `## Checkpoint Persistence` section gained the agent memory commit duty
# paragraph. Only the agent digest moved in this step, and the pin stays live for
# both entries.
PINNED_FROZEN_SURFACE_HASHES: tuple[tuple[str, str], ...] = (
    (
        ".claude/agents/epic-orchestrator.md",
        "af9df0f2e92d2cfaa35003bbd731d3131e373d2dba74f5b04f70f9034033a9c2",
    ),
    (
        ".claude/skills/epic-orchestrate/SKILL.md",
        "6fa8f3d30ede95af7431741d434212d66beeefb83ab70185a8e31c3ff29b44ce",
````

### Later Landing: #1252

### Revert Block: tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py

````Current
# pin stays live for both entries.
#
# RE-BASELINED by issue #1233. That change added the child CI opt-out
# (`child_ci: integration_only`) paragraphs to the epic skill: a list item of
# `## Epic Dependency Manifest`, a paragraph after item 6 of
# `## Epic Integration Branch Lifecycle`, a kickoff paragraph and a paragraph
# after `Epic-child CI verification (issue #1130)` in
# `## Merge-on-Green Kickoff Parameter`, and a paragraph of
# `## Epic-Level Checkpoint`. Only the skill digest moved; the agent digest is
# unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #1246. That change added one `Fast mode (issue #1246):`
# paragraph to each of `## Epic Dependency Manifest`,
# `## Merge-on-Green Kickoff Parameter`, `## Merge-Conflict Handling (Fan-In)`,
# `## Early Dependent Starts (early_start)`, and `## Epic-Level Checkpoint` of the
# epic skill. Only the skill digest moved; the agent digest is unchanged and the
# pin stays live for both entries.
#
# RE-BASELINED by issue #1270. That change made `model_budget.fable_policy` in
# `config/orchestration-routing.json` the single authority for the default: the
# `## Model Selection` sentence of the epic skill and a new paragraph of the epic
# agent's `## Delegation Model` section state that every child delegation prompt
# carries the resolved marker line. Both digests moved, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #1273. That change added the agent memory commit points:
# an additive index paragraph to `## Merge-Conflict Handling (Fan-In)` and an
# agent memory paragraph to `## Epic Integration Branch Lifecycle` of the epic
# skill. Only the skill digest moved; the agent digest is unchanged and the pin
# stays live for both entries.
#
# RE-BASELINED again by issue #1273 for the agent: the epic agent's
# `## Checkpoint Persistence` section gained the agent memory commit duty
# paragraph. Only the agent digest moved in this step, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #1252. The harness surface sweep of the drm-harness rename
# (epic #1249) replaced the old product's MCP tool-name prefix with
# `mcp__drm-harness__` in both files. Only that token rename moved both digests;
# no other byte changed, and the pin stays live for both entries.
PINNED_FROZEN_SURFACE_HASHES: tuple[tuple[str, str], ...] = (
    (
        ".claude/agents/epic-orchestrator.md",
        "af67b4070bdfed9065e98c3a85c904e4eb5e385b7ba4f1aae1eeff3ccf0f3350",
    ),
    (
        ".claude/skills/epic-orchestrate/SKILL.md",
        "2a6d56329fc8c8a30f4d5399cec2f899afc1d75b8fa76ecbf8c19ae9c895875d",
````

````Prior
# pin stays live for both entries.
#
# RE-BASELINED by issue #1233. That change added the child CI opt-out
# (`child_ci: integration_only`) paragraphs to the epic skill: a list item of
# `## Epic Dependency Manifest`, a paragraph after item 6 of
# `## Epic Integration Branch Lifecycle`, a kickoff paragraph and a paragraph
# after `Epic-child CI verification (issue #1130)` in
# `## Merge-on-Green Kickoff Parameter`, and a paragraph of
# `## Epic-Level Checkpoint`. Only the skill digest moved; the agent digest is
# unchanged and the pin stays live for both entries.
#
# RE-BASELINED by issue #1246. That change added one `Fast mode (issue #1246):`
# paragraph to each of `## Epic Dependency Manifest`,
# `## Merge-on-Green Kickoff Parameter`, `## Merge-Conflict Handling (Fan-In)`,
# `## Early Dependent Starts (early_start)`, and `## Epic-Level Checkpoint` of the
# epic skill. Only the skill digest moved; the agent digest is unchanged and the
# pin stays live for both entries.
#
# RE-BASELINED by issue #1270. That change made `model_budget.fable_policy` in
# `config/orchestration-routing.json` the single authority for the default: the
# `## Model Selection` sentence of the epic skill and a new paragraph of the epic
# agent's `## Delegation Model` section state that every child delegation prompt
# carries the resolved marker line. Both digests moved, and the pin stays live for
# both entries.
#
# RE-BASELINED by issue #1273. That change added the agent memory commit points:
# an additive index paragraph to `## Merge-Conflict Handling (Fan-In)` and an
# agent memory paragraph to `## Epic Integration Branch Lifecycle` of the epic
# skill. Only the skill digest moved; the agent digest is unchanged and the pin
# stays live for both entries.
#
# RE-BASELINED again by issue #1273 for the agent: the epic agent's
# `## Checkpoint Persistence` section gained the agent memory commit duty
# paragraph. Only the agent digest moved in this step, and the pin stays live for
# both entries.
PINNED_FROZEN_SURFACE_HASHES: tuple[tuple[str, str], ...] = (
    (
        ".claude/agents/epic-orchestrator.md",
        "af9df0f2e92d2cfaa35003bbd731d3131e373d2dba74f5b04f70f9034033a9c2",
    ),
    (
        ".claude/skills/epic-orchestrate/SKILL.md",
        "465003ac0867c3d7681065d84c9d31ae849a37bbac75b8697e78d0b32bba709e",
````

## Revert Steps

1. Apply the blocks: replace each `Current` fence with its `Prior` fence in the named file. Then delete each file marked `created` in `## Files Changed` together with its pack-manifest entry, and remove the 0017 row from `README.md`.
2. Re-copy mirrors and bundles: copy each source listed in `## Files Changed` to every byte-identical copy listed with it, including the hook, library, and skill bundle copies and `extensions/drm-harness/resources/feature-templates/epic/epic.md`.
3. Regenerate Codex variants: run `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (write), which regenerates `.claude/skills/epic-plan/SKILL.md`, `.claude/rules/orchestrator-state.md`, `.claude/skills/execution-environment/SKILL.md`, and their bundle copies, then `Invoke-HarnessGeneration.ps1 -Check` and the Codex generator `--check`; no Codex agent variant changes.
4. Restore pinned hashes: the block for `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py` restores the `.claude/skills/epic-orchestrate/SKILL.md` digest of `PINNED_FROZEN_SURFACE_HASHES` and removes the `RE-BASELINED by issue #1246` paragraph.
5. Restore contract-test literals: remove `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1` and `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Parity.Tests.ps1`; the blocks restore the rows added to the existing completion-consistency, fan-in, and manifest suites.
6. Run the contract tests: run `test_parallel_orchestrator_surface_contracts.py`, `child-ci-opt-out-skill-contract.Tests.ps1`, `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`, the five ledger tests under `tests/scripts/dev-tools/`, and the push-down resource contract and pack-manifest tests.

## Revert Signals

- Integration pull request CI failures attributable to a fast-mode child.
- Repeated merge-conflict loops on the integration branch.
- A fast-mode child merged without a matching review at its head.
