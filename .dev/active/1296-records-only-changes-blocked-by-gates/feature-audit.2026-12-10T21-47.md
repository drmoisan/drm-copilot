# Feature Audit: records-only changes blocked by gates (#1296), remediation cycle 1 reaudit

- Reviewer: feature-review agent
- Audit date: 2026-12-10 (UTC)
- Work mode: `full-bug` (from `issue.md`); the acceptance-criteria source is `spec.md` only

## Scope and Baseline

- Base branch: `main`, resolved as `origin/main` at `4e7371dab7f2d80679d39648acda0c3d49e981bf`.
- Head: `9561e6358cd0ab1491da00488a012a509807951d`, PR #1300. CI run 48651095841 completed with every check passing.
- Scope: the full branch diff (127 files).
- Baseline behavior: in a checkpoint-free worktree the gates denied directory-operand adds, pathless and `-F` commits, the pr-author receipt Write, and `Agent(pr-author)`; the docs-only merge branch admitted `--admin`.

## Acceptance Criteria Inventory

### Acceptance criteria

- spec.md AC-1 to AC-19 (19 items), all marked as delivered at the head.

## Acceptance Criteria Evaluation

| ID | Criterion (short) | Status | Evidence |
|---|---|---|---|
| AC-1 | Directory-operand adds admitted on Claude and Codex | PASS | RecordsLeg suites in CI; real-process probe of `git add -- .dev/potential` allowed in both trees |
| AC-2 | Pathless `-m`, `-F`, and path-limited long forms admitted | PASS | RecordsLeg suites in CI; pass-after evidence |
| AC-3 | Checkpoint-free `Agent(pr-author)` over a records-only diff admitted | PASS | Delegation suite in CI; real-process probe allowed |
| AC-4 | Receipt Write admitted with a records-only diff, denied with a mixed diff | PASS | Real-process probe of both outcomes; Claude RecordsLeg suite |
| AC-5 | `gh pr create` and head-pinned `gh pr merge` admitted | PASS | Docs-only suites in CI |
| AC-6 | R3 follow-up admitted; protected files and evidence edits denied | PASS | Classifier and leg suites; probe of an added evidence note allowed |
| AC-7 | Non-terminal or unparseable live checkpoint gives FOLDER_OPEN from both legs | PARTIAL | Item, epic, parallel, and garbage text give FOLDER_OPEN. A zero-byte live checkpoint gives allow from the model-routing leg (D1, probe 3); the preimplementation leg gives FOLDER_OPEN |
| AC-8 | Excluded paths stay denied; base text unchanged apart from the suffix | PASS | 48 base-against-head comparisons; classifier suite |
| AC-9 | Empty and unreadable reads give the stated codes; no leg throws | PASS | RecordsLeg rows in both trees; probe with a locked checkpoint |
| AC-10 | When a checkpoint file exists at the root, the legs do not decide | PARTIAL | The preimplementation legs comply in every probed state. With a zero-byte root checkpoint the model-routing leg decides and allows, where the base gate denies (D1, probe 2) |
| AC-11 | Leg order and pinned suffix order unchanged | PASS | Gate diffs; `release-pull-request.Parity.Tests.ps1` and the existing gate suites pass in CI with no expected-text edit |
| AC-12 | `--admin` denied in both docs-only merge gates; head pin optional | PASS | Merge suites in CI; M1 diff |
| AC-13 | PromotionPr issue-first and multi-folder; one records definition | PASS | ReviewVerdictEligibility.PullRequest suite; module diff |
| AC-14 | Byte identity, manifests, push-down tests | PASS | Reviewer sha256 and cmp; parity and push-down suites in CI |
| AC-15 | Codex gate at or below 500 lines; no Python | PASS | 499 lines; no Python invocation in the diff |
| AC-16 | Line threshold met; facts injected; no temporary file | PASS | CI per-file figures: new files 98.08% to 100%, lowest changed file 91.23% |
| AC-17 | Records route documented; copies match; no drift | PASS | Skill contract suite in CI; generator `-Check` no drift. CR-5 notes three lists that omit R5 |
| AC-18 | E7 header comments accurate | PASS | Diff of both files |
| AC-19 | Fail-before and pass-after evidence for the five cases | PASS | evidence/regression-testing/ |

## Summary

- PASS: 17
- PARTIAL: 2 (AC-7, AC-10)
- FAIL: 0
- Both partial results have one cause, finding D1 in `.claude/hooks/enforce-model-routing-receipt-records.ps1`.
- The first review rated AC-7 and AC-10 as PASS. Its probe covered the preimplementation leg with an injected reader and did not run the model-routing leg against a zero-byte file.
- Recommendation: one contained remediation cycle for D1, then a reaudit of that change.

## Acceptance Criteria Check-off

- Newly marked by this review: none.
- Confirmed PASS and already marked: AC-1 to AC-6, AC-8, AC-9, and AC-11 to AC-19.
- Not met and still marked in spec.md: AC-7 and AC-10. This review was directed to change no file other than its own artifacts, so it did not edit spec.md. The remediation executor returns both to unmarked and marks them again after D1 is fixed and verified.

### AC Status Summary

- Source: `.dev/active/1296-records-only-changes-blocked-by-gates/spec.md`
- Total AC items: 19
- Verified as delivered: 17
- Remaining: 2
- Items remaining: AC-7 (open or unparseable live checkpoint gives FOLDER_OPEN from both legs) and AC-10 (the legs do not decide when a checkpoint file exists at the root)
