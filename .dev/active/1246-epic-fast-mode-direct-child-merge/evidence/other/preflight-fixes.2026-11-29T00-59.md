# Preflight Fixes — Issue #1246 (round 4, plan revision 1.3)

Timestamp: 2026-11-29T00-59
Plan: .dev/active/1246-epic-fast-mode-direct-child-merge/plan.2026-11-28T19-46.md

Each entry is a trivial in-place fix to plan prose. No task was added, removed, or reordered, and no count or expected outcome changed. The earlier records `preflight-fixes.2026-11-28T23-48.md`, `preflight-fixes.2026-11-29T00-17.md`, and `preflight-fixes.2026-11-29T00-40.md` are unchanged.

## Fix 1 — `## Row-Set Derivation` sweep record: stage T recorded-branch instance

- Defect class: evidence instance left to executor selection (validator-blind); the correction keeps every count, expected stage, and reason.
- Finding: spec stage T returns `Applies = $false` only when the target HEAD is not equal to a recorded integration branch and does not match the integration pattern. The alternative "recorded integration branch that does not match the pattern" (the leg still applies) had no fixed instance: the D18 epic-scope entry and the D30 "fails the pattern" entry could both be authored with pattern-matching branches, and an implementation that tests only the pattern would then pass every entry.
- Change: the sweep record now fixes the instance on two existing entries. `A-D18-1` places the epic-scope session root on a recorded non-pattern `integration_branch` (T, first string). `A-D30-2` sets the target HEAD, the epic `integration_branch`, and the child `epic_context.integration_branch` to one non-pattern name (C, second string, because `Test-EpicMergeGateChildCiOptOut` requires the pattern on the child side). Both entries keep their R3 alternative, stage, and reason template; the totals 81, 55, 33, 28, 39, and 236 are unchanged.

## Checks of the revision 1.3 sweep entries (no change needed)

- SW-33 and SW-34: unresolvable merge target under DEC-4 from an epic-scope session root; stage T first string. Agrees with stage T and DEC-4.
- SW-35 to SW-37: DEC-5 allowlisted forms (bare `git merge`; `git pull --rebase origin` own and other integration branch); candidate invocations under DEC-21, `Applies = $false` at stage A after one listing call; `git_calls` 1, `session_root_calls` 1. Agrees with DEC-5, DEC-21, and the `-GetSessionRoot` rule; correctly excluded from the D33 zero-call list.
- SW-38: child `epic_mode` false with other clauses holding; stage C second string. Agrees with the child fast predicate.
- SW-39: no epic checkpoint records the pattern-matching target HEAD; stage T second string. Agrees with the FM predicate and stage T.
- D33 zero-call list (D22, D23, D24, D33, D34, `A-CF24-1`, `A-CF26-1`, `A-CF27-1`, `A-SW-29`): every listed entry holds no candidate invocation under DEC-21, and no other entry is candidate-free.
- Count sites: PD-9, PD-11, R1, the per-source counts, P1-T1 (index size and per-source tags), P1-T2, the Pre-Mortem `Coverage` bullet, and `## Test Plan` all state 236 and sweep 39; the per-source sums recompute to 81, 55, 33, 28, and 39.
