# Preflight Fixes — Issue #1246 (round 3, revised plan)

Timestamp: 2026-11-29T00-40
Plan: .dev/active/1246-epic-fast-mode-direct-child-merge/plan.2026-11-28T19-24.md

Each entry is a trivial in-place fix to task text. No task was added, removed, or reordered. The earlier records `preflight-fixes.2026-11-28T23-48.md` and `preflight-fixes.2026-11-29T00-17.md` are unchanged.

## Carry-forward check

- Round 1 fixes 1 (PD-7 path tokens), 5 (P3-T2 template placement), and 6 (P3-T3 brief contract suites) are present in the revised plan. Round 1 fixes 2 to 4 (corpus floors) are present in their revised form: the floor is the committed case count, now 10, or 11 on `UA-1: FALSIFIED`, matching the ten corpus files P2-T1 lists.
- Round 2 fixes 1 (P1-T1 `/synthetic-worktrees/` roots), 2 (Pre-Mortem `CI-only behavior` bullet), and 3 (P1-T4 quoted `.ps1`/`.psm1` literals) are present.

## Fix 1 — P1-T1 leg load before P1-T2

- Defect class: validator-blind task-ordering detail whose correction keeps the assertion's meaning.
- Change: added "Each suite dot-sources its runtime's leg file only when that file exists (a `Test-Path` guard), so its `BeforeAll` does not fail before P1-T2." An unguarded dot-source of a file that P1-T2 creates fails the outermost `BeforeAll` and therefore every `It`, including the data-integrity `It`s that the acceptance requires to pass.

## Fix 2 — P1-T1 expected-failure set

- Defect class: acceptance wording that misclassifies which tests fail; the correction does not change what any test asserts.
- Change: the acceptance now lists the interception probe `It` and the bound `It` with the data-integrity `It`s as passing before P1-T2. The probe `It` calls only `Invoke-EpicStateInterceptionProbe`, and the bound `It` compares fixture fields only; neither calls `Get-EpicMergeGateDirectMergeDecision`, so "every other `It` fails" was unsatisfiable for them.

## Recount

- Applying R1 to R6 to spec revision 0.3 gives 81 table, 55 command-form, 33 config-field, and 28 denial-string alternatives, matching the per-source counts of `## Row-Set Derivation`; the sweep list holds 32 items; total 229. No numeric correction was needed.
