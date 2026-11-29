# `2026-11-28-epic-fast-mode-direct-child-merge` — User Story

- Issue: #1246
- Owner: drmoisan
- Status: Draft
- Last Updated: 2026-11-28T17-43
- Work Mode: full-feature (this file and `spec.md` are both acceptance-criteria sources)
- Spec: `.dev/active/1246-epic-fast-mode-direct-child-merge/spec.md`

## Story Statement

- As the repository owner running an epic, I want a fast-mode toggle that merges reviewed and locally verified child branches straight into the integration branch without child pull requests or child CI, so that an epic completes sooner while the final merge into `main` still requires green CI.
- As the epic orchestrator, I want one verified merge command whose operand is the recorded child head, so that the merge gate can prove the merged commit is the reviewed and locally verified commit.
- As a child orchestrator in a fast-mode epic, I want my checkpoint to validate as complete without a pull request, so that I can finish at S9 after pushing my branch.
- As a reviewer of the harness, I want every other child merge into an integration branch to be denied with a specific stage code, so that fast mode cannot be reached by accident or by a malformed record.

## Problem / Why

Owner instruction, 2026-11-28: "For epics specifically, there should be a toggle for fast mode. In fast mode, CI should not be required into the integration branch. only the final merge into main should require CI."

Owner decision 2026-11-28: fast mode skips child pull requests entirely. The child pushes its branch after final QC and feature review, and the epic orchestrator merges it into the integration branch directly, as was done once for #1220 under the 2026-11-24 waiver. `child_ci: integration_only` (#1233, reduction 0015) still opens a child PR, and the `CI` workflow runs on every pull request into `epic/**`.

Today no hook reads a `git merge` in the integration worktree, so a direct merge is admitted unconditionally. Fast mode replaces that unconditional allow with a verified allow under fast mode and a denial otherwise.

## Personas & Scenarios

- Persona: Repository owner.
  - Runs multi-item epics autonomously and merges the integration pull request after CI.
  - Cares about elapsed time per epic and about keeping `main` protected by CI.
  - Constraint: the server ruleset protects only `main`; integration branches rely on hooks.
  - Goal: turn on fast mode per epic with one manifest key or one argument; frustration: a child CI run per child that duplicates the integration CI run.
- Persona: Epic orchestrator agent.
  - Owns child fan-out, fan-in, and the integration pull request.
  - Cares about a deterministic merge procedure and a clear denial when a precondition is missing.
  - Constraint: hooks deny anything outside the documented command form.
- Persona: Child orchestrator agent.
  - Runs one feature through review and local QC.
  - Cares about completing its checkpoint without a pull request when the epic is in fast mode.
- Scenario: Fast-mode epic, clean child.
  - The owner runs `/epic-run <epic-slug> --fast`. The epic checkpoint records `fast_mode: true`, `fast_mode_source: "argument"`, and `child_ci: "integration_only"`.
  - A child runs with a concurrent review, records `local_qc_gate` at its reviewed head, pushes its branch, and returns with `merge_status: "worktree_created"` and no pull request.
  - The epic orchestrator fetches the child branch, records `direct_merge.head_sha`, and runs `git -C <integration worktree> merge --no-ff --no-edit <head_sha>`. The merge gate verifies the target, fast mode, shape, operand, pushed head, child checkpoint, review head state, and local QC evidence, and allows the merge.
  - The orchestrator confirms the second parent, pushes the integration branch, and records the feature as merged with `pr_number: null`.
  - After all waves, the integration pull request runs the full CI and is merged only on green CI.
- Scenario: Child head changed after review.
  - A child pushes a code change after its review. The merge gate denies with stage R. The child is resumed to re-review and re-record local QC at the new head.
- Scenario: Non-fast epic.
  - An orchestrator in an epic without fast mode attempts `git merge --no-ff <child head>` in the integration worktree. The merge gate denies with stage F, and the child goes through its pull request as before.
- Scenario: Conflict.
  - The direct merge conflicts. The orchestrator runs `git merge --abort`, records `merge_status: "merge_conflict"`, and resumes the child to sync and re-verify; no conflict text is resolved on the integration branch.

## Acceptance Criteria

- [ ] US-1: An owner can turn fast mode on with the manifest key `fast_mode: true`, with `/epic-plan --fast`, or with `/epic-run --fast`; fast mode is off when none is given, and the epic checkpoint records the effective value and its source.
- [ ] US-2: A malformed `fast_mode` value, or `fast_mode: true` combined with a `child_ci` value other than `integration_only`, stops the epic before kickoff with a synthetic Blocking finding.
- [ ] US-3: A fast-mode child completes without opening a pull request: it records a concurrent review and `local_qc_gate`, pushes its branch, and its checkpoint passes the Python, TypeScript, and PowerShell validators and both completion-consistency hooks without `pr_gate` or a `pr-author` receipt.
- [ ] US-4: The epic orchestrator merges a fast-mode child only with `git merge --no-ff` of the recorded child head, and the merge gate allows it only when every verification stage passes.
- [ ] US-5: Every other child merge into an integration branch is denied with `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED:` and a stage code, including a merge in a non-fast epic, a stale or missing review, a missing or stale local QC record, a branch-name operand, and a non-canonical command form.
- [ ] US-6: Main-sync merges, cross-epic integration merges, merge abort and continue, child-side syncs, and merges outside an epic keep the decision they had before this item.
- [ ] US-7: The integration pull request to `main` still requires a green CI run, and a fast-mode epic cannot push its integration tip to `main` directly.
- [ ] US-8: A fast-mode merged child qualifies for the #1141 follow-up allowance, so its CI-dependent criteria can be checked off after the integration pull request CI succeeds.
- [ ] US-9: The change is recorded in `.dev/engineering/process-reductions/0017-epic-fast-mode.md` with prior text, revert steps, and revert signals, so the owner can revert fast mode without `git revert`.
- [ ] US-10: The skills, rule, brief, and template describe fast mode in labeled units on every runtime surface, produced from their sources by one generator run, and the documented limitations state that the control is policy-level.

## Non-Goals

- Changing the integration pull request gate, the `main` ruleset, or CI triggers.
- Protecting `epic/**` branches against direct pushes of arbitrary commits.
- Reading merges performed inside script files, through non-Bash tools, or with variable-composed command text from a non-epic session root.
- Early dependent starts under fast mode; dependents wait for their dependency to merge.
- A `--no-fast` argument or a mid-run toggle change.
- Resolving merge conflicts on the integration branch.
- Codex completion of a fast-mode child before an extension release carries the TypeScript validator change.
