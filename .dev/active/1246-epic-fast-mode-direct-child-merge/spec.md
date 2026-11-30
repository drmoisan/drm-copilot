# 2026-11-28-epic-fast-mode-direct-child-merge — Spec

- **Issue:** #1246
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-11-28T17-43
- **Status:** Draft
- **Version:** 0.3
- **Work Mode:** full-feature (this file and `user-story.md` are both acceptance-criteria sources)
- **Research:** `.dev/active/1246-epic-fast-mode-direct-child-merge/research/2026-11-28-epic-fast-mode-research.md`

## Overview

Owner instruction, 2026-11-28: "For epics specifically, there should be a toggle for fast mode. In fast mode, CI should not be required into the integration branch. only the final merge into main should require CI."

Owner decision 2026-11-28 (binding): fast mode means no child pull requests. The child records final-QC evidence and a concurrent review, pushes its branch, and opens no pull request. The epic orchestrator merges the pushed child head into the integration branch directly with `git merge --no-ff`, after the epic merge gate verifies the #1233 `local_qc_gate` record and the review at that head. The integration pull request to `main` is unchanged and still requires a green `CI` run. Fast mode is off by default.

This item builds on #1233 (reduction 0015). It reuses the #1233 `local_qc_gate` record, the #1233 child predicate `Test-EpicMergeGateChildCiOptOut`, and the leaf functions of the #1233 merge-gate helper (`enforce-epic-merge-gate-child-ci.ps1`). It adds no parallel mechanism: the epic merge gate remains the single owner of merges into an integration branch, and `EPIC_MERGE_GATE_BLOCKED` remains its deny token.

Today a direct `git merge --no-ff <child>` in the integration worktree is admitted by every PreToolUse hook on both runtimes (research `## 2. Hook Surface`). The new direct-merge leg therefore narrows an unconditional allow: it admits the fast-mode form only after verification and denies every other child merge into an integration branch.

## Verified Facts

The coordinator confirmed these facts before authoring; they are recorded here as verified.

- VF-1: Ruleset 15241672 is the only repository ruleset. It protects the default branch with the rules `deletion`, `non_fast_forward`, `pull_request`, and `required_status_checks`. Its single bypass actor uses `bypass_mode: pull_request`, so a direct push to `main` is refused server-side.
- VF-2: No ruleset protects `epic/**` branches. The hook leg specified here is the only control on merges into an integration branch.
- VF-3: `.codex/lib` has no tracked files. Revision 0.3 (DEC-20): neither gate imports `EpicScopeResolution.psm1` or another resolver for the leg, so this fact no longer shapes the wiring.
- VF-4: The #1220 waiver merge (2026-11-24) was a two-parent `--no-ff` merge whose subject is the default git branch-name message. This design binds the merge operand to a recorded commit id instead of a branch name, which removes the window between the hook read and the merge.

## Unconfirmed Assumption

- UA-1: `collect_pr_context` runs against a branch with no open pull request. The routing contract keeps that MCP receipt required under fast mode on the strength of this assumption. Decision DEC-14 states what the item does if the assumption is falsified during execution.

## Standing Constraints

- No new Python. The new hook logic and helpers are PowerShell. The existing Python, TypeScript, and PowerShell validators are extended in parity inside their existing modules; the only new non-PowerShell production file is one TypeScript module.
- Test runs are parallel only. No serial, single-process, shuffled, or reversed run is used at any gate.
- The full test suite runs only at the `Phase 0 baseline` and in the final QA loop. A task check runs its test selection; a phase gate runs the union of the task selections of its phase.
- Evidence is append-only. No evidence file is edited, back-dated, or deleted after it is written; timestamps come from a clock read.
- Hooks are never bypassed. A denied action is resolved by satisfying the hook or by changing its source through this item.
- Generated harness files change only through their sources and `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, followed by `-Check`. No generated output is edited by hand.
- No artifact encodes an absolute host path.

## Combined Scope

The issue-combination step (#1013) combined this item with #1244 and #1247 into one plan and one pull request; this spec stays normative for its own rules, and the combined-scope decisions CS-1 to CS-5 are recorded in `## Combined Scope` of `.dev/active/1244-runtime-tiered-test-cadence/spec.md`.

- CS-6 (AC-15, `## Standing Constraints`, `## Non-Goals`; 2026-11-29, autonomous mode, recommended option): the rule that no new Python file is added is evaluated over the #1246 change set, the paths that the `## Files Changed` list of ledger entry 0017 names, which adds no Python file. The combined branch adds one `.py` file, `tests/fixtures/harness-ci/python/tests/check_greeting.py`, a #1247 fixture data file consumed by `.github/workflows/harness-python.yml` (#1247 spec decision D5); it is outside the #1246 change set and is not a script, hook, or library. No criterion text changes.

## Decisions

Autonomous mode: every alternative is decided here with the recommended option unless a defect was found.

- DEC-1 Enforcement owner. Adopt research Candidate Approach 1: a new byte-identical helper `enforce-epic-merge-gate-direct.ps1` dot-sourced by both epic merge gates and evaluated before their `gh`-based scope filter. Rationale: one merge owner and one deny token; the gates already load the #1233 and #1097 helpers. Approaches 2 and 3 are rejected for the reasons in research `## Candidate Approaches`; approach 4 is rejected by the owner decision.
- DEC-2 Stage order (correction of the research). The research ordered stage S (shape) before stage F (fast mode), which made a non-canonical child merge in a non-fast epic deny at S, contradicting its own rows D8 to D10 ("child merge, any form: deny F"). The corrected order is T, X, A, F, S, O, M, P, C, R, L1, L2, L3. Rationale: the "deny otherwise" answer for a non-fast epic is F regardless of form, which is the more informative denial.
- DEC-3 Push leg (correction of the research). The research made the leg apply only to `git merge` and `git pull` but also specified a stage X for `git push` to `main`. The corrected classification applies the leg to a command that contains a `git merge`, `git pull`, or `git push` invocation. Stage X runs only when the target resolves to epic scope and the epic fast predicate holds; in every other case a push is unchanged. When a command contains both a merge and a push to `main` under the epic fast predicate, stage X is reported, because it precedes the merge stages. Rationale: closes the obvious bypass of a fast epic pushing its tip to `main` while leaving non-fast behavior unchanged; VF-1 remains the authoritative control.
- DEC-4 Unresolvable target (correction of the research). The research row D18 denied any merge or pull whose target is unresolvable, in every repository and session. That would deny `git -C "$dir" merge <x>` outside any epic. The corrected rule denies stage T for an unresolvable merge or pull target only when the session root itself resolves to epic scope or its HEAD matches the integration branch pattern; otherwise the command is unchanged. An unresolvable push target is always unchanged. Rationale: the leg must not change non-epic behavior; the residual gap (a variable `-C` issued from a non-epic session root) is disclosed in `## Limitations`.
- DEC-5 Source allowlist (completion of the research). Stage A also allowlists a bare `git merge` or `git pull` with no source operand (upstream of the own integration branch), `git pull [<options>] origin <own integration branch>`, `git pull [<options>] origin main`, and `git pull [<options>] origin epic/<other>-integration`, in addition to the research list. A command is allowlisted only when every merge or pull invocation in it is allowlisted. Rationale: the main-sync step (`git merge --no-ff origin/main`), the cross-epic D4 merge, and the post-merge fast-forward of the integration worktree must keep today's decision in fast and non-fast epics.
- DEC-6 Canonical merge command. The epic orchestrator runs `git -C <integration worktree> merge --no-ff --no-edit <head_sha>` as its own Bash call. `-m`, `--message`, `-F`, and `--file` stay admissible to stage S, but the skill text prescribes `--no-edit`. Rationale: a `-m` literal that contains `pr merge` text triggers the existing review shape rule; `--no-edit` avoids it and yields the git default subject for a commit operand.
- DEC-7 Conflict handling. On a conflicting direct merge the epic orchestrator runs `git merge --abort`, records `merge_status: "merge_conflict"`, and resumes the child at S9 with the conflict as a synthetic Blocking finding under `## Merge-Conflict Handling (Fan-In)`. Conflict text is never resolved on the integration branch. After the child syncs, its review and `local_qc_gate` must be re-established at the new head (the review head state is Stale when the sync changes code paths). Rationale: a conflict resolution on the integration branch would place unreviewed text in the merge commit.
- DEC-8 Early dependent starts. Under fast mode a dependent feature launches only after its dependency's `features[]` entry records `merged` or `worktree_removed`; the early-start procedure of reduction 0010 does not run. Rationale: its wait step reads a merged child pull request (`gh pr list --head <upstream_branch> --state merged`), which does not exist under fast mode; a git-only replacement would need the upstream merge commit in the child and is out of scope.
- DEC-9 Toggle precedence. The effective value is on when the manifest records `fast_mode: true` or the invocation carries `--fast`. `--fast` on a manifest that records `fast_mode: false` turns fast mode on and is recorded as `fast_mode_source: "argument"`. There is no `--no-fast`. Rationale: the argument is the explicit per-run owner choice; recording the source keeps the decision auditable.
- DEC-10 Recording. At kickoff the epic checkpoint always records the top-level keys `fast_mode` (JSON boolean) and `fast_mode_source` (`"manifest"`, `"argument"`, or `"default"`). A child records `fast_mode: true` only when fast mode is on; when off, the child checkpoint carries no `fast_mode` key. An epic checkpoint without the key is off. Rationale: non-fast children stay byte-identical to today, and older epic checkpoints keep their meaning.
- DEC-11 Skill argument rule. `/epic-run` accepts exactly the tokens `<epic-slug>` and an optional `--fast`, in either order; any other token that begins with `--` is a usage stop. `/epic-plan` recognises `--fast` only as the first or the last whitespace-delimited token, so prose inside an objective is never read as a flag. On Codex the same rule applies to the invoking request text. The Claude `argument-hint` values become `"[epic-slug] [--fast]"` and `"[--fast] [epic objective or epic-manifest-path]"`. Rationale: precedent in the `parallel-add` skill argument; first-or-last placement avoids reading objective prose as a flag.
- DEC-12 No new `merge_status` value. A fast-mode child moves from `worktree_created` to `merged` with `pr_number`, `pr_url`, and `pr_opened_at` set to JSON `null`, and a tolerated `direct_merge` object. Rationale: a new value would fail `VALID_MERGE_STATUS` in every epic validator runtime.
- DEC-13 `pr_gate` under fast mode. The validators waive the requirement for `pr_gate`; a `pr_gate` that is present is still shape-checked by the existing rule. Rationale: the waiver narrows one requirement without admitting malformed data.
- DEC-14 UA-1 contingency. The first plan task that exercises the fast child flow verifies UA-1. If `collect_pr_context` cannot run without an open pull request, the routing-contract waiver also covers that receipt under the child fast predicate, with corpus cases in all three runtimes, and the deviation is recorded as non-blocking in the plan. Rationale: decides the contingency now so that execution does not halt.
- DEC-15 Fan-in acceptance strictness. `Get-EpicMergedFeatureRoots` accepts the PR-less form only when `pr_number` is JSON `null`, `direct_merge.head_sha` is a lowercase 40- or 64-character object id, and `merge_commit_sha` is a lowercase 40- or 64-character object id. Rationale: the follow-up allowance widens what an integration worktree may commit, so it is bound to recorded commit ids.
- DEC-16 Epic-orchestrator agent unchanged. The fast-mode procedure lives in the `epic-orchestrate` skills, as the #1233 procedure does; the agent source and its generated outputs are not edited and the agent digest is not re-baselined. Rationale: smaller surface and fewer merge conflicts with sibling items.
- DEC-17 Ledger number. The reduction is recorded as `.dev/engineering/process-reductions/0017-epic-fast-mode.md`, a number pre-assigned by the coordinator, not the next free number at landing. The entry names no other ledger entry above 0015 as a dependency. Rationale: a concurrent sibling item holds 0016; the README rule has no contiguity check.
- DEC-18 Entry-point names. The corpus entry points are Python `collect_fast_mode_completion_errors`, TypeScript `collectFastModeCompletionErrors`, and PowerShell `Get-OrchestratorStateFastModeCompletionError`. Rationale: one name per runtime, mirroring the #1233 corpus pattern.
- DEC-19 Shared row set. The normative decision table is committed once as `tests/fixtures/epic_merge_gate_direct/decision-table.json`, and both Pester suites iterate it. Rationale: one row set prevents runtime drift.
- DEC-20 Seam-free wiring (revision 0.3, preflight finding). The leg file holds no file-read primitive, no `artifacts/` literal, and no `.ps1` or `.psm1` literal, and neither gate gains a module import or a dot-source other than the leg file. All checkpoint reads arrive as scriptblock parameters bound by each gate to readers already in that gate; worktree resolution uses one bounded `git worktree list --porcelain` call through `Invoke-DocsOnlyGitExe`, and stage M uses one bounded `git rev-parse -q --verify MERGE_HEAD` call. Rationale: importing `EpicScopeResolution.psm1` or the Codex epic-resolution file would add three read seams to the closure of every suite that names a gate and fail `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` for those suites; the seam-free form adds none.
- DEC-21 Push scope (revision 0.3). The leg starts its resolver only for a command that holds a `git merge` or `git pull` invocation or a `git push` whose destination is `main` (the stage X forms, plus `--all` and `--mirror`, which push every local branch). Every other push returns `Applies = $false` without a git call. A failed or timed-out worktree listing returns `Applies = $false` (row D36, disclosed in `## Limitations`). Rationale: a push to a non-`main` ref cannot fail any stage, and starting git for it would add a process to every push in every session.

## Behavior

### Toggle parsing and recording

- Manifest key `fast_mode` in the epic manifest frontmatter. Absent: off. YAML boolean `true` or `false`: as written. Any other present value (`"true"`, `1`, `yes`, `null`, a list, a map): a malformed manifest and a synthetic Blocking finding before kickoff, matching the `child_ci` rule.
- `fast_mode: true` implies `child_ci: integration_only`. `fast_mode: true` with `child_ci` absent records `child_ci: "integration_only"` in the epic checkpoint at kickoff. `fast_mode: true` with `child_ci: per_child` or any other value is a malformed manifest.
- `/epic-plan --fast` writes `fast_mode: true` and `child_ci: integration_only` into the manifest frontmatter, so the committed kickoff replays them.
- `/epic-run --fast` follows DEC-9 and DEC-11. A resume whose effective value differs from the recorded epic checkpoint value after any child has launched stops with a synthetic Blocking finding; the toggle never changes mid-run.
- Recording follows DEC-10. The kickoff line `Fast mode: true.` follows `Child CI: integration_only.` in the child delegation; the child records `fast_mode: true` and `child_ci: "integration_only"` at its first checkpoint write.

### Child run under fast mode (orchestrate skills)

- `review_mode: "concurrent"` is recorded although the route opens no pull request; the review runs at the pushed head.
- S8 opens no pull request: no pr-author delegation, `step8_status: "not-applicable"`, no `pr_gate`. `collect_pr_context` runs against the integration base for the review (UA-1).
- S9 writes and commits the `local-qc-gate.<timestamp>.md` evidence file exactly as #1233, pushes the branch with `git push -u origin <branch>`, records `local_qc_gate` and `step9_status: "passed"`, and does not merge. The S9 merge step is a no-op and PR Creation Gate conditions 5 and 7 do not apply.
- The bounded return reports `merge_status: "worktree_created"`, `pr_number: null`, and `merge_commit_sha: null`. The parent reads the final pushed head from `refs/remotes/origin/<branch>`.

### Epic orchestrator under fast mode (epic-orchestrate skills)

1. Fetch the child branch and write `direct_merge: { head_sha, requested_at }` to the child's `features[]` entry, where `head_sha` equals `refs/remotes/origin/<branch_name>`.
2. Run the canonical merge command of DEC-6 as its own Bash call.
3. Confirm the merge commit with `git rev-parse HEAD` and that its second parent equals `direct_merge.head_sha`.
4. Push the integration branch, then record `merge_status: "merged"`, `merge_confirmed_at`, `merge_commit_sha`, `direct_merge.merged_at`, and `pr_number`, `pr_url`, `pr_opened_at` as JSON `null`. Worktree removal is unchanged.
5. The `epic-status.md` PR column reads `none (fast mode direct merge)`.
6. On a conflict, follow DEC-7. Dependents follow DEC-8.
7. Integration-tip regeneration under `## Integration-Tip Regeneration` is unchanged by fast mode.

### Integration pull request to `main`

Unchanged. Branch 2 of both merge gates (`Test-EpicCheckpointAllowsMerge` on Claude, `Test-CodexEpicMergeReady` on Codex) requires `epic_merge_pr.ci_gate.conclusion == "success"` and a matching `epic_merge_pr.pr_number`. VF-1 requires `CI Required Gate` server-side. Fast mode adds no path to `main`.

## Direct-Merge Leg (`Get-EpicMergeGateDirectMergeDecision`)

The leg lives in a new file, byte-identical in both runtimes. It returns `{ Applies, Allowed, Reason }`. `Applies` is `$false`, and the gate continues exactly as today, unless the command contains a `git merge` or `git pull` invocation, or a `git push` invocation whose destination is `main` under DEC-21, found by `Get-CommandLineInvocation` (Structural or Indeterminate). Stages run in the order below; the first failure denies with the reason of `## Denial Strings` and does not fall through.

The leg takes three scriptblock parameters (DEC-20): `-GetSessionRoot` (returns the session worktree root), `-ReadEpicCheckpointText` (takes a worktree root, returns the epic checkpoint text beneath it or `$null`), and `-ReadChildCheckpointText` (takes a worktree root, returns the per-feature checkpoint text beneath it or `$null`). It invokes `-GetSessionRoot` only after classification finds a candidate invocation.

### Worktree listing

One bounded `Invoke-DocsOnlyGitExe -WorktreeRoot <session root> -GitArgs worktree, list, --porcelain` call yields the live entries (`worktree <path>` and `branch refs/heads/<name>`; an entry marked `prunable` is dropped). Paths compare after forward-slash normalization with the trailing slash removed. A non-zero exit yields `Applies = $false` (row D36).

### Predicates

- Epic fast predicate (FM): the epic checkpoint of the one live listed worktree whose `-ReadEpicCheckpointText` result parses as a JSON object with `route_id` exactly `epic` and `integration_branch` equal to the target HEAD branch records `fast_mode` as the JSON boolean `true` and `child_ci` exactly `integration_only` (ordinal, read through `Get-EpicMergeGateChildCiOrdinalProperty`). No such worktree, or more than one, means no resolvable epic checkpoint.
- Child fast predicate: `Test-EpicMergeGateChildCiOptOut` holds (JSON `epic_mode` true, `child_ci` exactly `integration_only`, `epic_context.integration_branch` matching `$script:EpicMergeGateChildCiIntegrationBranchPattern`) and `fast_mode` is the JSON boolean `true`. The validators use their existing #1233 predicate plus `fast_mode is True` (Python), `=== true` (TypeScript), and `-is [bool]` and true (PowerShell); the completion hooks use `Test-CompletionFastMode`.

### Stages

| Stage | Name | Rule |
| --- | --- | --- |
| T | target | The target root is a literal `-C` value (absolute, or joined to the session root when relative) or the session root, matched against the worktree listing; the matching entry's branch is the target HEAD. Unresolvable merge or pull target (variable or substitution `-C`, Indeterminate match whose selector is not readable, no listed entry for the root, detached HEAD): deny only under DEC-4, else `Applies = $false`. Unresolvable push target: `Applies = $false`. Target HEAD not equal to a recorded integration branch and not matching the integration pattern: `Applies = $false`. HEAD matching the pattern with no resolvable epic checkpoint: deny for a merge or pull, `Applies = $false` for a push. |
| X | main push | Only when FM holds: a `git push` segment whose destination ref is `main` (`main`, `HEAD:main`, `<ref>:main`, `refs/heads/main`, `<ref>:refs/heads/main`) or that carries `--all` or `--mirror` denies. A command with no merge or pull invocation then returns `Applies = $false`. |
| A | source allowlist | `git merge --abort`, `--quit`, `--continue`; a merge whose single source is `main`, `origin/main`, `origin/<own integration branch>`, or `origin/epic/<other>-integration` matching the integration pattern; and the DEC-5 forms. When every merge or pull invocation is allowlisted: `Applies = $false`. Otherwise the command is a child merge. |
| F | fast mode | FM holds; otherwise deny. |
| S | shape | The whole command is one structural segment `git [-C <path>] merge --no-ff [--no-edit] [-m <literal> \| --message <literal> \| -F <path> \| --file <path>] <operand>`, `git` as the first token, `--no-ff` exactly once, exactly one operand. |
| O | operand | The operand is a lowercase 40- or 64-character object id equal to `direct_merge.head_sha` of exactly one `features[]` entry whose `merge_status` is neither `merged` nor `worktree_removed` and whose `branch_name` is non-blank. |
| M | merge state | One bounded `git rev-parse -q --verify MERGE_HEAD` at the target root does not exit 0 (exit 0 means a merge is in progress and denies). |
| P | pushed head | One bounded `git rev-parse --verify refs/remotes/origin/<branch_name>^{commit}` at the target root equals the operand. The hook never fetches. |
| C | child checkpoint | The child worktree is the one live listed entry whose branch is `branch_name`; `-ReadChildCheckpointText` at that root parses as a JSON object; the child fast predicate holds; `epic_context.integration_branch` equals the target HEAD branch; `step9_status` is `passed`. |
| R | review | `Test-EpicMergeGateReviewModeConcurrent` holds; `Get-EpicMergeGateLastReviewOutcome` is a `PASS` whose `head_sha` passes `Test-EpicMergeGateReviewObjectId`; `Get-EpicMergeGateReviewHeadState -ReviewedHead <head_sha> -LiveHead <operand> -FeatureFolder <feature-folder> -GitRoot <target root>` returns `Current`. |
| L1 | record | The #1233 record checks through `Test-EpicMergeGateChildCiObjectId`, `Test-EpicMergeGateReviewFeatureFolder`, and `Test-EpicMergeGateChildCiEvidencePath`. |
| L2 | binding | `Get-EpicMergeGateChildLocalQcReviewedHead` equals `local_qc_gate.head_sha`. |
| L3 | evidence | `Get-EpicMergeGateChildLocalQcEvidenceDetail -LiveHead <operand> -EvidencePath <path> -RecordedHead <head_sha> -GitRoot <target root>` returns `$null`. |

All stages pass: `Allowed = $true`. The leg makes no `gh` call; its git calls, all through `Invoke-DocsOnlyGitExe`, are at most one `worktree list` for the listing, one `rev-parse` for stage M, one `rev-parse` for stage P, two for stage R, and one `cat-file` for stage L3, and a command that returns `Applies = $false` before the listing makes none. An unexpected error denies (fail closed), mirroring `Get-EpicMergeGateChildCiDecision`.

### Wiring

- Claude: `.claude/hooks/enforce-epic-merge-gate.ps1` calls the leg immediately after the payload and command read and before `Test-EpicMergeGateCommandInScope`, binding `-GetSessionRoot` to `Get-EpicMergeGateSessionWorktreeRoot`, `-ReadEpicCheckpointText` to `Get-EpicOrchestratorCheckpointContent` over `Get-WorktreeRunCheckpointPath -Kind epic`, and `-ReadChildCheckpointText` to `Get-ChildOrchestratorCheckpointContent` over `Get-WorktreeRunCheckpointPath -Kind item`, all of which the gate already loads. The file's line count does not grow.
- Codex: `.codex/hooks/enforce-epic-merge-gate.ps1` gains the optional scriptblock parameters `-ReadEpicCheckpointText` and `-ReadChildCheckpointText` on `Invoke-CodexEpicMergeDecision`, which calls the leg immediately after `$command` is read with `-GetSessionRoot` bound to its `RepositoryRoot`. The script tail, outside every function, builds the two readers over the same checkpoint paths it already reads. An absent reader reads `$null`.
- Both gates dot-source the new file with the guarded `try { . (Join-Path $PSScriptRoot ...) } catch { Add-HookDependencyFailure ... }` pattern and import nothing else for it (DEC-20). Gate edits are wiring lines only; branch order is unchanged.

## Normative Decision Table

This table is normative. It is committed as the shared row set `tests/fixtures/epic_merge_gate_direct/decision-table.json` (DEC-19) and drives one data-driven Pester test per runtime: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` (Claude) and `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1` (Codex) each run every row and assert the decision and, for a denial, the full reason string.

Abbreviations: ES = the target worktree HEAD equals the recorded integration branch of a resolvable epic checkpoint; FM = epic fast predicate; "valid" local QC = passes L1 to L3; "canonical" = the DEC-6 form or another stage-S-admissible form with the recorded operand. "Unchanged" means the leg returns `Applies = $false` and the gate decides as today. A cell marked "any" may take any value; each row records the first failing stage under the order of DEC-2. Rows D1 to D24 are the research rows, corrected where marked; rows D25 onward complete the matrix.

| Row | fast_mode (epic) | child_ci (epic / child) | fast_mode (child) | local_qc_gate | Review head | Target | Command form | Decision | Stage |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D1 | `true` | `integration_only` / `integration_only` | `true` | valid | Current | integration, ES | canonical | allow | none |
| D2 | `true` | `integration_only` / `integration_only` | `true` | valid | Stale | integration, ES | canonical | deny | R |
| D3 | `true` | `integration_only` / `integration_only` | `true` | valid | Unresolved | integration, ES | canonical | deny | R |
| D4 | `true` | `integration_only` / `integration_only` | `true` | missing, non-object, or `conclusion` not `success` | Current | integration, ES | canonical | deny | L1 |
| D5 | `true` | `integration_only` / `integration_only` | `true` | stale binding: `head_sha` differs from the last reviewed head | Current | integration, ES | canonical | deny | L2 |
| D6 | `true` | `integration_only` / `integration_only` | `true` | evidence absent at operand, first `EXIT_CODE:` not `0`, no `Timestamp:` line, or no matching `Head:` line | Current | integration, ES | canonical | deny | L3 |
| D7 (corrected) | `true` | epic absent, `per_child`, other string, or non-string / any | any | any | any | integration, ES | child merge, any form | deny | F |
| D8 (corrected) | absent | any | any | any | any | integration, ES | child merge, any form | deny | F |
| D9 (corrected) | `false` | any | any | any | any | integration, ES | child merge, any form | deny | F |
| D10 (corrected) | malformed: `"true"`, `1`, `null`, `{}`, `{"enabled": true}`, `[true]` | any | any | any | any | integration, ES | child merge, any form | deny | F |
| D11 | `true` | `integration_only` / `integration_only` | absent or malformed | valid | Current | integration, ES | canonical | deny | C |
| D12 | `true` | `integration_only` / `integration_only` | `true` | valid | Current | integration, ES | non-canonical (see `## Adversarial Enumeration`) | deny | S |
| D13 | `true` | `integration_only` / `integration_only` | `true` | valid | Current | integration, ES | operand not a recorded `direct_merge.head_sha`, recorded on more than one feature, or feature already merged | deny | O |
| D14 | `true` | `integration_only` / `integration_only` | `true` | valid | Current | integration, ES | canonical; origin tracking ref of `branch_name` absent or not equal to operand | deny | P |
| D15 | `true` | `integration_only` / `integration_only` | `true` | valid | Current | integration, ES, `MERGE_HEAD` present | canonical | deny | M |
| D16 (corrected) | any | any | any | any | any | integration, ES | allowlisted source (stage A and DEC-5) or `--abort`/`--quit`/`--continue` | unchanged (allow) | none |
| D17 | any | any | any | any | any | HEAD matches the integration pattern, no resolvable epic checkpoint | child merge or pull | deny | T |
| D18 (corrected) | any | any | any | any | any | unresolvable target; session root is epic scope or its HEAD matches the integration pattern | any merge or pull | deny | T |
| D19 | any | any | any | any | any | feature branch (child worktree), not ES | any merge (child-side sync) | unchanged (allow) | none |
| D20 | any | any | any | any | any | `main` checkout, not ES | any merge | unchanged (allow); VF-1 guards `main` | none |
| D21 (corrected) | `true` | `integration_only` / any | any | n/a | n/a | integration, ES | `git push` to `main` in any refspec form, alone or chained with a merge | deny | X |
| D22 | any | any | any | n/a | n/a | integration, ES | `git push [origin] <integration branch>` without force | unchanged (allow); forced forms stay denied by the existing forced-push rule | none |
| D23 | `true` | `integration_only` / n/a | n/a | n/a | n/a | n/a | `gh pr merge <integration PR>` with `epic_merge_pr.ci_gate.conclusion` not `success` | deny (branch 2, unchanged) | none (existing reason) |
| D24 | `true` | `integration_only` / n/a | n/a | n/a | n/a | n/a | `gh pr merge <integration PR>` with `ci_gate.conclusion` `success` and matching number | allow (branch 2, unchanged) | none |
| D25 | `true` | `integration_only` / `per_child`, absent, other string, or non-string | `true` | valid | Current | integration, ES | canonical | deny | C |
| D26 | `true` | `integration_only` / `integration_only` | `true` | valid | `review_mode` absent or not `concurrent` | integration, ES | canonical | deny | R |
| D27 | `true` | `integration_only` / `integration_only` | `true` | valid | last `review_outcomes` entry not `PASS`, absent, or `head_sha` not an object id | integration, ES | canonical | deny | R |
| D28 | `true` | `integration_only` / `integration_only` | `true` | any | any | integration, ES | canonical; no worktree resolves for `branch_name`, or its checkpoint is not a JSON object | deny | C |
| D29 | `true` | `integration_only` / `integration_only` | `true` | valid | Current | integration, ES | canonical; child `step9_status` not `passed` | deny | C |
| D30 | `true` | `integration_only` / `integration_only` | `true` | valid | Current | integration, ES | canonical; child `epic_context.integration_branch` differs from the target branch or fails the pattern | deny | C |
| D31 | any | any | any | any | any | unresolvable target; session root not epic scope and HEAD not matching the pattern | any merge, pull, or push | unchanged (allow) | none |
| D32 | absent, `false`, or malformed | any | any | n/a | n/a | integration, ES | `git push` to `main` | unchanged (allow); VF-1 refuses it server-side | none |
| D33 | any | any | any | any | any | any | command with no `git merge`, `git pull`, or `git push` invocation | unchanged | none |
| D34 | any | any | any | any | any | integration, ES | `gh pr merge <child PR>` | unchanged (branch 1 decides as today) | none |
| D35 | `true` | `integration_only` / `integration_only` | `true` | valid | Current | integration, ES | canonical; an unexpected error is raised inside a stage | deny | error |
| D36 | any | any | any | any | any | worktree listing exits non-zero | any merge, pull, or push to `main` | unchanged (DEC-21) | none |

## Adversarial Enumeration

All forms are evaluated inside epic scope under FM unless the row states otherwise. Each entry is one Pester row in both runtimes and is committed in the shared row set.

### Command forms

| Form | Expected stage |
| --- | --- |
| `git merge --no-ff <sha>` (session root is the integration worktree) | allow when D1 holds |
| `git -C <integration worktree> merge --no-ff --no-edit <sha>` | allow when D1 holds |
| `git -C <integration worktree> merge --no-ff -F <file> <sha>` | allow when D1 holds |
| `git merge <sha>` (no `--no-ff`) | S |
| `git merge --ff-only <sha>`, `--ff`, `--squash`, `--no-commit`, `-s ours`, `--strategy=ours`, `-X theirs`, `--allow-unrelated-histories`, `--no-verify`, `--autostash` | S |
| `git merge --no-ff --no-ff <sha>`, `git merge --no-ff <sha> <sha2>` | S |
| `git merge --no-ff feature/x`, `git merge --no-ff origin/feature/x` (branch name, not a commit id) | O |
| `git merge --no-ff HEAD@{1}`, `<sha>^0`, `<sha>~0`, an abbreviated id, an uppercase id | O |
| `git merge --no-ff <sha of another child, not recorded>` | O |
| `git pull origin feature/x`, `git pull --no-rebase origin <sha>` | S |
| `git -C $W merge --no-ff <sha>`, `git -C "$(pwd)" merge --no-ff <sha>` (session root is epic scope) | T |
| `git -C $W merge --no-ff <sha>` (session root is not epic scope) | unchanged (D31) |
| `git -C <child worktree> merge --no-ff origin/<integration>` (child sync) | unchanged (D19) |
| `git merge --no-ff <sha>` while checked out on `main` | unchanged (D20) |
| `git merge --no-ff <sha> && git push origin <integration>` | S (two segments) |
| `git merge --no-ff <sha>; git push origin HEAD:main` | X |
| `env GIT_DIR=<dir> git merge --no-ff <sha>`, `command git merge --no-ff <sha>`, `timeout 60 git merge --no-ff <sha>`, `sh -c 'git merge --no-ff <sha>'` | S (wrapped or prefixed) |
| `git merge --no-ff -m "pr merge <text>" <sha>` | existing review shape rule under a concurrent key; otherwise S admits it |
| `git merge --abort`, `git merge --continue` | unchanged (D16) |
| `git merge --no-ff origin/main`, `git pull origin main`, `git pull` (no operand), `git merge --no-ff origin/epic/<other>-integration` | unchanged (D16) |
| `git merge --no-ff origin/main && git merge --no-ff <sha>` | S (not every invocation allowlisted; chain) |
| `git push origin main`, `git push origin HEAD:main`, `git push origin epic/<slug>-integration:main`, `git push origin refs/heads/main` | X |
| `git push --all origin`, `git push --mirror origin` | X |
| `git push origin <integration>` (destination not `main`) | unchanged, no git call (DEC-21) |
| `git push origin main` in a non-fast epic | unchanged (D32) |
| `git push --force origin <integration>` | denied by the existing forced-push rule before the leg runs |
| `sh <scratch script>` whose file holds the merge | not readable; `## Limitations` |

### Config field values

| Field value | Expected effect |
| --- | --- |
| `fast_mode: true` (JSON boolean) in the epic checkpoint and the child checkpoint | predicates may hold |
| epic `fast_mode`: `"true"`, `"True"`, `1`, `0`, `null`, `[]`, `{}`, `{"enabled": true}` | not fast: F (D10); the manifest form is a Blocking finding before kickoff |
| child `fast_mode`: the same malformed values | child predicate false: C (D11) |
| `fast_mode` nested under `epic_context` or `variables` only | not read: F (epic) or C (child) |
| key case variant `Fast_Mode` | not read (ordinal property access): F or C |
| `fast_mode: true` with `child_ci: "Integration_Only"` or `per_child` (epic) | F (D7) |
| `fast_mode: true` with `child_ci: "Integration_Only"` or `per_child` (child) | C (D25); validator error under `require_complete` |
| `direct_merge.head_sha` uppercase, abbreviated, or non-string | O |
| two `features[]` entries with the same `direct_merge.head_sha` | O |
| child `epic_context.integration_branch` not matching the pattern | C (D30) |
| `step9_status: "pending"` in the child | C (D29) |

## Denial Strings

Each value below is the literal asserted value. Angle-bracket tokens are replaced by the run's values before comparison; every other character is asserted byte for byte. Every leg denial begins with the prefix `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: `.

| Stage | Literal reason |
| --- | --- |
| T | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage T (target): the merge target worktree could not be resolved from the command text.` |
| T | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage T (target): the target worktree is on <branch>, which matches the integration branch pattern, but no epic checkpoint resolves for it.` |
| X | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage X (main push): a fast-mode epic never pushes to main; the integration pull request is the only route to main.` |
| F | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage F (fast mode): the epic checkpoint does not record fast_mode true and child_ci integration_only; a child reaches the integration branch through a child pull request.` |
| S | stated below the table, because it contains a vertical bar |
| O | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage O (operand): <operand> is not the direct_merge.head_sha of exactly one features[] entry that is not merged.` |
| M | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage M (merge state): a merge is in progress in the target worktree.` |
| P | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage P (pushed head): refs/remotes/origin/<branch_name> does not equal the merge operand <operand>.` |
| C | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage C (child checkpoint): the checkpoint of branch <branch_name> could not be read as a JSON object.` |
| C | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage C (child checkpoint): the checkpoint of branch <branch_name> does not record epic_mode true, child_ci integration_only, fast_mode true, and a valid epic_context.integration_branch.` |
| C | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage C (child checkpoint): epic_context.integration_branch <recorded> differs from the target branch <target>.` |
| C | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage C (child checkpoint): step9_status of branch <branch_name> is not "passed".` |
| R | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage R (review): fast mode requires review_mode "concurrent".` |
| R | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage R (review): the last review_outcomes entry is not a PASS with an object-id head_sha.` |
| R | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage R (review): the review at <reviewed head> is stale against the merge operand <operand>.` |
| R | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage R (review): the review head state against the merge operand <operand> could not be resolved.` |
| L1 | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage L1 (record): the checkpoint records no local_qc_gate object.` |
| L1 | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage L1 (record): local_qc_gate.conclusion is not "success".` |
| L1 | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage L1 (record): local_qc_gate.head_sha is not a lowercase 40- or 64-character object id.` |
| L1 | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage L1 (record): the checkpoint feature-folder is absent or not a clean development-docs path.` |
| L1 | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage L1 (record): local_qc_gate.evidence_path is not a clean relative path under <feature-folder>/evidence/qa-gates/ that ends in .md.` |
| L2 | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage L2 (binding): local_qc_gate.head_sha <recorded head> differs from the head_sha of the last review_outcomes entry.` |
| L3 | the prefix followed by the detail string that `Get-EpicMergeGateChildLocalQcEvidenceDetail` returns, unchanged (for example `stage L3 (evidence): <path> has no EXIT_CODE: line.`) |
| error | `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: verification failed with an error: <message>` |

Stage S literal reason (the angle-bracket tokens here are literal text, not placeholders):

```text
EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: stage S (shape): a fast-mode child merge is one command of the form git [-C <path>] merge --no-ff [--no-edit] [-m <message> | -F <file>] <head_sha>.
```

The L1 and L2 details repeat the #1233 detail text of `Get-EpicMergeGateChildLocalQcResult` so that operators read one vocabulary.

New validator error, the literal asserted value in all three runtimes:

`Checkpoint completion validation failed: fast_mode requires child_ci integration_only.`

## Validators and Completion Hooks

### Orchestrator-state validators (byte-identical errors)

Under the child fast predicate, in `require_complete` mode:

- `validate_completion_pr_gate` in `scripts/dev_tools/_orchestrator_state_route_gates.py`, `validateCompletionPrGate` in `extensions/drm-copilot/src/lib/validate/orchestrator-state-completion.ts`, and `Get-OrchestratorStateCompletionPrGateError` in `.claude/lib/orchestrator-state/OrchestratorStateCompletionChecks.psm1` return no error for an absent `pr_gate`; a present `pr_gate` is still shape-checked (DEC-13).
- `validate_routing_contract` in `scripts/dev_tools/_orchestrator_state_routing.py`, `validateRoutingContract` in `extensions/drm-copilot/src/lib/validate/orchestrator-state-routing.ts`, and `.claude/lib/orchestrator-state/OrchestratorStateRoutingContract.psm1` skip only the `pr-author` agent receipt requirement (`Checkpoint missing required agent receipt: pr-author.`). The `required_agents` equality check and every MCP receipt, including `collect_pr_context`, are unchanged (UA-1, DEC-14).
- When the checkpoint records JSON `epic_mode` true and JSON `fast_mode` true but `child_ci` is not exactly `integration_only`, the validators append the new error after the gate-evidence errors.
- Without the child fast predicate, every validator returns the same errors as before this item. `require_pr_creation_ready` is unchanged.
- No new Python file is created. TypeScript adds `extensions/drm-copilot/src/lib/validate/orchestrator-state-fast-mode.ts` with its own `coverageThreshold` entry in `extensions/drm-copilot/jest.config.cjs`.

### Shared corpus

New corpus `tests/fixtures/orchestrator_state_fast_mode/`, one JSON file per case with `name`, `checkpoint`, and `expected_errors`. It covers: fast child with no `pr_gate` and no `pr-author` receipt (no errors); fast child with no `pr_gate`, no `pr-author` receipt, and no `feature-review` receipt (exactly `Checkpoint missing required agent receipt: feature-review.`, which proves the waiver skips only the `pr-author` receipt); fast child with a malformed `pr_gate` (existing shape error); non-fast large-route child with no `pr_gate` (existing errors unchanged); `fast_mode: true` with `child_ci` absent, `per_child`, and `Integration_Only` (new error); malformed `fast_mode` values (existing errors); fast child with `epic_mode` false (existing errors). The corpus is read by:

- Python: `tests/scripts/dev_tools/test_validate_orchestrator_state_completion.py` (extended), through `collect_fast_mode_completion_errors`, with a floor test asserting the case count equals the committed case count.
- TypeScript: `extensions/drm-copilot/test/lib/validate/orchestrator-state-fast-mode.test.ts`, through `collectFastModeCompletionErrors`.
- PowerShell: `tests/scripts/claude-lib/orchestrator-state/OrchestratorStateFastMode.Tests.ps1`, through `Get-OrchestratorStateFastModeCompletionError`.

Each runtime returns the `pr_gate`, routing-receipt, and fast-mode errors in that order, byte-identical to `expected_errors`.

### Completion-consistency hooks

- `Test-CompletionFastMode` is added with the same function text to `.claude/hooks/enforce-completion-helpers.ps1` and `.codex/hooks/enforce-completion-helpers.ps1`: the existing `Test-CompletionChildCiIntegrationOnly` holds and `fast_mode` is the JSON boolean `true`.
- `Get-MissingCompletionEvidence` in `.claude/hooks/enforce-completion-consistency.ps1` and its Codex twin `.codex/hooks/enforce-completion-consistency.ps1` skips the `pr_gate` requirement under `Test-CompletionFastMode`. The `issue-num`, `feature-folder`, and `local_qc_gate` requirements are unchanged.

### Fan-in acceptance

`Get-EpicMergedFeatureRoots` in `.claude/hooks/hook-epic-fan-in.ps1` and `.codex/hooks/hook-epic-fan-in.ps1` accepts a feature whose `pr_number` is an integer above 0 (unchanged), or the PR-less form of DEC-15. Every other value of `pr_number` is rejected as today. The #1141 follow-up allowance therefore applies to a fast-mode merged child, so its CI-dependent criteria can be checked off after the integration pull request CI succeeds.

## Data & State

- Epic checkpoint, top level: `fast_mode` (boolean), `fast_mode_source` (`"manifest"`, `"argument"`, `"default"`), `child_ci`.
- Epic checkpoint, `features[]` entry under fast mode: `direct_merge: { head_sha, requested_at, merged_at }`, `merge_status` (`worktree_created`, then `merged`, then `worktree_removed`, or `merge_conflict`), `merge_confirmed_at`, `merge_commit_sha`, and `pr_number`, `pr_url`, `pr_opened_at` as JSON `null`.
- Child checkpoint under fast mode: `fast_mode: true`, `child_ci: "integration_only"`, `review_mode: "concurrent"`, `step8_status: "not-applicable"`, `local_qc_gate`, `step9_status: "passed"`; no `pr_gate`.
- Invariants: `direct_merge.head_sha` equals the child's pushed head and the second parent of `merge_commit_sha`; no new `merge_status` value (DEC-12); no migration or backfill is required, because an absent key means off.

## Documentation, Templates, and Ledger

Fast-mode text is written as separately labeled units, `Fast mode (issue #1246):` in skills and the rule and `Fast mode (#1246):` in the brief, placed outside every #1233 `Child CI opt-out` unit and outside the test-cadence text, so that sibling items in the same parallel run merge in either order.

Hand-edited sources:

- `.claude/skills/epic-orchestrate/SKILL.md` and `.agents/skills/epic-orchestrate/SKILL.md`: manifest key, checkpoint keys, the epic orchestrator procedure, DEC-7, DEC-8, and the `epic-status.md` PR column.
- `.claude/skills/epic-run/SKILL.md` and `.agents/skills/epic-run/SKILL.md`: the `--fast` argument (DEC-9, DEC-11) and the `argument-hint` of the Claude copy.
- `.claude/skills/orchestrate/SKILL.md` and `.agents/skills/orchestrate/SKILL.md`: the child run under fast mode (S8, S9, `review_mode`, PR Creation Gate exemptions).
- `.dev/templates/epic/epic.md`: a commented `# fast_mode: true` line beside the `child_ci` line.
- `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (new), `.codex/hooks/enforce-epic-merge-gate-direct.ps1` (new, byte-identical), `.claude/hooks/enforce-epic-merge-gate.ps1`, `.codex/hooks/enforce-epic-merge-gate.ps1`, `.claude/hooks/hook-epic-fan-in.ps1`, `.codex/hooks/hook-epic-fan-in.ps1`, `.claude/hooks/enforce-completion-helpers.ps1`, `.codex/hooks/enforce-completion-helpers.ps1`, `.claude/hooks/enforce-completion-consistency.ps1`, `.codex/hooks/enforce-completion-consistency.ps1`.

Generator sources (one `scripts/harness-generation/Invoke-HarnessGeneration.ps1` run after all source edits, then `-Check`):

- `.agents/skills/epic-plan/SKILL.md` and `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` (the `--fast` rule and the Claude `argument-hint`; every `find` string still matches) generate `.claude/skills/epic-plan/SKILL.md`.
- `scripts/harness-generation/sources/rules/orchestrator-state.md` (new section `## Epic fast mode (issue #1246)` and one `## Enforcement` item) and `scripts/harness-generation/sources/rules/orchestrator-state.json` (the section id) generate `.claude/rules/orchestrator-state.md`.
- `.agents/skills/execution-environment/SKILL.md` generates `.claude/skills/execution-environment/SKILL.md`; the brief gains fast-mode units in `## Hook Execution Context`, `## CI Shape and Required Checks`, `## MCP Surfaces Run the Installed Extension`, and `## Contract Tests That Pin Mirrored Files`.

Bundle mirrors under `extensions/drm-copilot/resources/claude-customizations/`, `extensions/drm-copilot/resources/codex-and-agents-customizations/`, and `extensions/drm-copilot/resources/feature-templates/epic/epic.md` are byte-identical copies of the files above; the new hook file is listed in `extensions/drm-copilot/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-copilot/resources/codex-and-agents-customizations/pack-manifests/core.json`.

Pinned surfaces:

- `tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py`: the `.claude/skills/epic-orchestrate/SKILL.md` digest of `PINNED_FROZEN_SURFACE_HASHES` is re-baselined with a `RE-BASELINED by issue #1246` comment paragraph. The digest is recomputed after the final rebase onto `main`, so it is correct in either merge order with sibling items.
- `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1` (new) pins every fast-mode unit in every copy and the template key. The fast-mode units sit outside the #1233 units, so the #1233 contract rows keep matching.

Ledger:

- `.dev/engineering/process-reductions/0017-epic-fast-mode.md` (DEC-17) with `## Summary` (`reduction: 0017`, `Date:`, `Issue: #1246`, `Merge commit: pending (PR #N)`), `## Reason and Evidence`, `## Files Changed`, `## Prior Text` (one `### Revert Block:` per canonical file and per non-identical copy), `## Revert Steps` (the six README labels in order), and `## Revert Signals` (integration pull request CI failures attributable to a child; repeated merge-conflict loops on the integration branch; a fast-mode child merged without a matching review).
- `.dev/engineering/process-reductions/README.md` gains the 0017 index row in ascending ID order. When a sibling row lands in the same place, both rows are kept in ascending order.
- No edit lands inside a region recorded by ledger 0015; `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` stays green.

## Non-Goals

- No change to the integration pull request gate, the server ruleset, or CI workflow triggers.
- No new `merge_status` value and no change to the epic wave barrier.
- No `--no-fast` argument and no mid-run toggle change.
- No git-only replacement of the early dependent start procedure under fast mode (DEC-8).
- No edit of the epic-orchestrator agent (DEC-16).
- No new Python file, no new standalone hook, and no hook registry change.
- No resolution of merge conflicts on the integration branch.

## Limitations (Honest Disclosure)

- Policy-level control. `fast_mode`, `child_ci`, `direct_merge`, and the review records are self-declared by checkpoint writers. The leg proves internal consistency (recorded head, pushed head, review head state, evidence file at the operand), not origin. The integration pull request CI run is the backstop.
- Unread merges. A merge inside a script file (`sh <scratch script>`), encoded or variable-composed command text, and a variable `-C` issued from a session root that is not epic scope (D31) are not read by the leg.
- Listing failure. When the bounded `git worktree list --porcelain` call fails or times out, the leg returns `Applies = $false` (D36), so the gate decides as today and a direct child merge is not read in that call. The integration pull request CI run remains the backstop.
- Non-Bash tools. A merge performed through a tool other than Bash (an MCP tool or a non-Bash shell tool) is not read.
- No ruleset on `epic/**` (VF-2). A direct push of an arbitrary commit to an integration branch is not prevented by this item; only forced pushes are denied, by the existing forced-push rule.
- Codex completion pending an extension release. The installed MCP validator applies the fast-mode completion rule only after an extension release carries the TypeScript change. Codex, which has no fallback validator, cannot complete a fast-mode child until then. The Claude path validates through the Python CLI meanwhile.
- UA-1 is unconfirmed; DEC-14 states the contingency.

## Implementation Strategy

- New logic goes into `.claude/hooks/enforce-epic-merge-gate-direct.ps1` (and its byte-identical Codex copy), which stays below the 700-line advisory tier. Edits to the gates, `hook-epic-fan-in.ps1`, and the completion helpers are small and keep every edited code file below 700 lines.
- Every git, checkpoint, and resolver read in the leg goes through a seam (`Invoke-DocsOnlyGitExe`, the resolver and reader scriptblocks), so tests use in-memory fixtures and no temporary files.
- Rollout: default off; an epic adopts fast mode only through the manifest key or `--fast`. Revert follows ledger 0017.

## Acceptance Criteria

- [x] AC-1: The `fast_mode` manifest key is parsed as specified in `## Behavior` (absent off, YAML boolean as written, any other value a malformed manifest with a synthetic Blocking finding before kickoff), `fast_mode: true` with `child_ci` absent records `child_ci: "integration_only"`, and `fast_mode: true` with any other `child_ci` value is a malformed manifest; the rule is stated in both `epic-orchestrate` skills and pinned by `tests/scripts/claude-runtime/fast-mode-skill-contract.Tests.ps1`.
- [x] AC-2: `/epic-plan --fast` and `/epic-run --fast` follow DEC-9 and DEC-11, the Claude `argument-hint` values are `"[epic-slug] [--fast]"` and `"[--fast] [epic objective or epic-manifest-path]"`, and the generated `.claude/skills/epic-plan/SKILL.md` carries the rule after one generator run.
- [x] AC-3: The epic checkpoint records `fast_mode` and `fast_mode_source` at kickoff, a child records `fast_mode: true` and `child_ci: "integration_only"` at its first checkpoint write only when fast mode is on, and a resume whose effective value differs after a child launched stops with a synthetic Blocking finding (DEC-10).
- [x] AC-4: `.claude/hooks/enforce-epic-merge-gate-direct.ps1` and `.codex/hooks/enforce-epic-merge-gate-direct.ps1` exist, are byte-identical to each other and to their bundle copies, are listed in both bundle `core.json` files, and are dot-sourced by both epic merge gates with the guarded dependency pattern before the `gh`-based scope filter.
- [x] AC-5: `tests/fixtures/epic_merge_gate_direct/decision-table.json` holds every row of `## Normative Decision Table` and every entry of `## Adversarial Enumeration`, and `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` and `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct.Tests.ps1` each run every entry as one data-driven test and pass.
- [x] AC-6: For every allow row the leg returns `Allowed = $true`; for every unchanged row it returns `Applies = $false`; for every deny row it denies at the stated stage with the reason string of `## Denial Strings`, asserted byte for byte after placeholder substitution, including the prefix `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: `.
- [x] AC-7: Stages run in the DEC-2 order (T, X, A, F, S, O, M, P, C, R, L1, L2, L3), the first failure does not fall through, and the leg makes no `gh` call (asserted by a mock that fails the test on any `gh` invocation).
- [x] AC-8: Stages R, L1, L2, and L3 call the existing #1233 and #1097 leaf functions named in `## Direct-Merge Leg` and reimplement none of them; L3 details are the strings those functions return.
- [x] AC-9: An unexpected error inside any stage denies with `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: verification failed with an error: <message>` (row D35).
- [x] AC-10: Gate wiring tests in both runtimes show that a command without a `git merge`, `git pull`, or `git push` invocation, and a checkpoint set without `fast_mode`, keep the decision the gate made before this item (rows D33 and D34 plus the existing gate test files passing unchanged).
- [x] AC-11: Under the child fast predicate in `require_complete`, the Python, TypeScript, and PowerShell validators return no `pr_gate` error for an absent `pr_gate`, still shape-check a present `pr_gate`, and skip only the `pr-author` agent receipt requirement; every other routing and MCP receipt requirement is unchanged.
- [x] AC-12: The Python, TypeScript, and PowerShell validators return `Checkpoint completion validation failed: fast_mode requires child_ci integration_only.` when JSON `epic_mode` and JSON `fast_mode` are true and `child_ci` is not exactly `integration_only`, appended after the gate-evidence errors.
- [x] AC-13: The shared corpus `tests/fixtures/orchestrator_state_fast_mode/` covers the cases listed in `## Shared corpus`, and the pytest, Jest, and Pester readers named there return errors byte-identical to each case's `expected_errors`; the pytest floor test asserts the case count equals the committed case count.
- [x] AC-14: Without the child fast predicate, each validator returns the same errors as before this item: the existing #1233 child CI corpus readers and the existing completion tests in the Python, TypeScript, and PowerShell runtimes pass.
- [x] AC-15: `extensions/drm-copilot/src/lib/validate/orchestrator-state-fast-mode.ts` has a `coverageThreshold` entry in `extensions/drm-copilot/jest.config.cjs` at or above the repository thresholds, and no new Python file is added.
- [x] AC-16: `Test-CompletionFastMode` exists with the same function text in both `enforce-completion-helpers.ps1` copies, and both completion-consistency hooks admit a fast-mode large-route child Write that asserts completion without `pr_gate` while still denying one that lacks `local_qc_gate`; rows are added to `tests/scripts/claude-hooks/enforce-completion-consistency.Tests.ps1`, `tests/scripts/codex-hooks/codex-completion-consistency-hook.Tests.ps1`, and `tests/scripts/codex-hooks/enforce-completion-helpers.Tests.ps1`.
- [x] AC-17: `Get-EpicMergedFeatureRoots` in both `hook-epic-fan-in.ps1` copies accepts the PR-less form of DEC-15 and rejects `pr_number` null with an absent or invalid `direct_merge.head_sha` or `merge_commit_sha`, with rows in `tests/scripts/claude-hooks/hook-epic-fan-in.Tests.ps1`.
- [x] AC-18: The integration pull request to `main` still requires green CI: `tests/scripts/claude-hooks/enforce-epic-merge-gate.Tests.ps1` cases "allows gh pr merge <N> --merge when epic_merge_pr.ci_gate.conclusion is success and PR number matches" and "denies when epic_merge_pr.ci_gate.conclusion is pending" and `tests/scripts/codex-hooks/enforce-epic-merge-gate-decision-surface.Tests.ps1` pass unchanged, and one new row per runtime asserts that an epic checkpoint with `fast_mode: true` and `epic_merge_pr.ci_gate.conclusion: "pending"` is still denied (rows D23 and D24).
- [x] AC-19: Under fast mode the push of an integration tip to `main` is denied at stage X in every refspec form of `## Adversarial Enumeration`, and the same push in a non-fast epic is unchanged (rows D21 and D32).
- [x] AC-20: The orchestrate skills (both copies) state the fast-mode child run of `## Behavior` (concurrent review, S8 not applicable without a pull request, S9 push without merge, the bounded return fields) in `Fast mode (issue #1246):` units.
- [x] AC-21: The epic-orchestrate skills (both copies) state the epic orchestrator procedure of `## Behavior`, the canonical merge command of DEC-6, DEC-7, DEC-8, and the `epic-status.md` PR column text, in `Fast mode (issue #1246):` units outside every #1233 unit and outside the test-cadence text.
- [x] AC-22: The rule source `scripts/harness-generation/sources/rules/orchestrator-state.md` carries the section `## Epic fast mode (issue #1246)` with its id in `scripts/harness-generation/sources/rules/orchestrator-state.json`, one `## Enforcement` item, and the `## Limitations` disclosures; the brief source `.agents/skills/execution-environment/SKILL.md` carries `Fast mode (#1246):` units in the brief sections named in `## Documentation, Templates, and Ledger`.
- [x] AC-23: `.dev/templates/epic/epic.md` and its bundle copy carry a commented `# fast_mode: true` line beside the `child_ci` line.
- [x] AC-24: Generated outputs change only through one `scripts/harness-generation/Invoke-HarnessGeneration.ps1` run, `-Check` reports no drift, and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` and the push-down resource and pack-manifest contract tests pass.
- [x] AC-25: `PINNED_FROZEN_SURFACE_HASHES` carries the re-baselined `.claude/skills/epic-orchestrate/SKILL.md` digest with a `RE-BASELINED by issue #1246` paragraph, recomputed after the final rebase, and the existing skill contract tests that read the edited skill sections (the #1233 child CI opt-out, #1156 regeneration-path, and #1097 concurrent-review contract tests) pass.
- [x] AC-26: `.dev/engineering/process-reductions/0017-epic-fast-mode.md` exists with every section the ledger README requires, `## Revert Steps` names the revert-step labels of the ledger README in their stated order, the README index carries the 0017 row in ascending order, the entry names no ledger entry above 0015 as a dependency, and `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` passes.
- [x] AC-27: UA-1 is verified by the first plan task that exercises the fast child flow, and the outcome and any DEC-14 contingency are recorded in the plan.
- [x] AC-28: Every edited or new PowerShell, Python, and TypeScript file passes its toolchain loop, line coverage of each new or changed production file meets the repository threshold (and branch coverage for TypeScript and Python), no edited code file reaches 700 lines, all test runs are parallel, and the full suite runs only at the `Phase 0 baseline` and in the final QA loop.

## Definition of Done

- [ ] Acceptance criteria documented and mapped to tests or demos
- [ ] Behavior matches acceptance criteria in all documented environments
- [ ] Tests updated/added (unit/integration as applicable)
- [ ] Edge cases and error handling covered by tests
- [ ] Docs updated (README, .dev/active/... links)
- [ ] Telemetry/logging added or updated (if applicable)
- [ ] Toolchain pass completed (format → lint → type-check → test)

## Seeded Test Conditions (from potential)

- [ ] Fast mode on and off; missing local QC record; review at a stale head.
- [ ] Integration PR gate unchanged.
