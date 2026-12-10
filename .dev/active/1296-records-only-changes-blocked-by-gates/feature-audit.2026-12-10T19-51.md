# Feature Audit: records-only changes blocked by gates (#1296)

- Reviewer: feature-review agent
- Audit date: 2026-12-10 (UTC)
- Work mode: `full-bug` (from `issue.md`); the acceptance-criteria source is `spec.md` only

## Scope and Baseline

- Base branch: `main`, resolved as `origin/main` at `4e7371dab7f2d80679d39648acda0c3d49e981bf`.
- Head: `c622404267e2a65a3b315f648962cf474dfa3b02`, PR #1300, CI running concurrently.
- Scope: the full branch diff (111 files).
- Baseline behavior: in a checkpoint-free worktree the preimplementation gate denied directory-operand adds, pathless and `-F` commits, and the pr-author receipt Write; the model-routing gate denied `Agent(pr-author)`; the docs-only merge branch admitted `--admin` (fail-before evidence, nine rows).

## Acceptance Criteria Inventory

### Acceptance criteria

- spec.md AC-1 to AC-19 (19 items), all checked at the head by the executor.

## Acceptance Criteria Evaluation

| ID | Criterion (short) | Status | Evidence |
|---|---|---|---|
| AC-1 | Directory-operand adds of `.dev/potential` and `.dev/active/<F>` admitted on Claude and Codex | PASS | RecordsLeg suites (reviewer run 0 failures); fail-before rows 1 and 4, pass-after; reviewer probe case "add potential dir, records" allowed |
| AC-2 | Pathless `-m`, `-F`; path-limited `--message`, `--file`, `--trailer` admitted | PASS | RecordsLeg suites; fail-before rows 2 and 5; reviewer probe pathless `-m` and `--trailer -F -- <path>` allowed |
| AC-3 | Checkpoint-free `Agent(pr-author)` with one `branch:` and `base: main` over a records-only diff admitted | PASS | enforce-model-routing-receipt.RecordsLeg.Tests.ps1; fail-before row 6; 100% line coverage of the leg |
| AC-4 | Receipt Write admitted with a records-only diff, denied with a mixed diff | PASS | Claude RecordsLeg suite; reviewer probe both outcomes |
| AC-5 | `gh pr create` and `gh pr merge --match-head-commit` admitted for records-only | PASS | enforce-pr-author-skill.DocsOnly.Exemption.Tests.ps1 new row; docs-only merge suites |
| AC-6 | R3 follow-up admitted; `spec.md`, plan edit, evidence modify or delete denied | PASS | hook-records-only-context.Tests.ps1 and RecordsLeg rows; classifier lines 325-332 |
| AC-7 | Open item, epic, parallel, or unparseable live checkpoint gives FOLDER_OPEN | PASS | Classifier and leg suites; `Test-RecordsOnlyFolderOpen` returns open for unparseable text |
| AC-8 | Excluded paths stay denied; base deny text unchanged apart from the suffix | PASS | Suites and reviewer probe (code, template, non-`.md` intake declined); gate diff appends `$records.DenySuffix` only |
| AC-9 | Empty and unreadable reads give the stated codes; no leg throws | PASS | RecordsLeg rows for failed, timed-out, and throwing seams; outer try/catch in each leg |
| AC-10 | Checkpoint present: legs do not decide | PASS | Leg returns not-applicable on checkpoint text; reviewer probe "checkpoint present" declined with no suffix |
| AC-11 | Leg order and pinned suffix order unchanged | PASS | Gate diffs; release-pull-request.Parity.Tests.ps1 in the 128-file union run, 0 failures; existing suites gained mocks only |
| AC-12 | `--admin` denied in Claude and Codex docs-only merge; head pin optional | PASS | fail-before rows 7 to 9, pass-after; M1 diff |
| AC-13 | PromotionPr issue-first and multi-folder; single records definition | PASS | ReviewVerdictEligibility.PullRequest.Tests.ps1; old root and pattern variables removed |
| AC-14 | Byte identity of copies, manifests, push-down tests | PASS | Reviewer sha256 and cmp; parity suites; final-pytest 54 passed |
| AC-15 | Codex gate at or below 500 lines; no Python | PASS | 499 lines (reviewer); reviewer search 0 hits |
| AC-16 | New and changed files meet the line threshold; seams, no temporary file | PASS | Reviewer run: new files 96.04% to 100%; coverage-comparison lowest changed file 85.96%; no temporary-file call in new suites. Repo-wide total is pending CI (F1) |
| AC-17 | Records route documented in skills, brief, rule; copies match; no generator drift | PASS | records-only-route-skill-contract.Tests.ps1; reviewer generator `-Check` no drift; bundle cmp identical. Non-blocking CR-1 and CR-2 on wording |
| AC-18 | E7 header comments accurate | PASS | Diff of both files names `docs/`, `.dev/`, the docs-init workflow path, and `.claude/agent-memory/` |
| AC-19 | Fail-before and pass-after evidence for the five cases | PASS | evidence/regression-testing/fail-before.2026-12-10T17-23.md and pass-after.2026-12-10T19-02.md |

## Summary

- PASS: 19
- PARTIAL: 0
- FAIL: 0
- Outstanding (not an AC failure): F1, awaiting_ci. The full Pester and pytest suites and the repository-wide PowerShell coverage at the head come from CI on PR #1300 under owner directive OD-4.
- Recommendation: proceed to the CI green gate once CI completes; no remediation of code is required.

## Acceptance Criteria Check-off

- Already checked at the head by the executor and confirmed PASS by this review: AC-1 to AC-19. No further check-off was needed.
- Left unchecked: none.
- Reverted by this review: none.

### AC Status Summary

- Source: `.dev/active/1296-records-only-changes-blocked-by-gates/spec.md`
- Total AC items: 19
- Checked off (delivered): 19
- Remaining (unchecked): 0
- Items remaining: none
