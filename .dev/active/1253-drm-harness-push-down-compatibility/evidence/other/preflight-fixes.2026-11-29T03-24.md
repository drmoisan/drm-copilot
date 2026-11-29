# Preflight Fixes (second preflight)

Timestamp: 2026-11-29T03-24
Plan: .dev/active/1253-drm-harness-push-down-compatibility/plan.2026-11-28T21-24.md

## Fix 1

- Location: [P1-T2] unit-stage union
- Defect class: inconsistent task text (trivial; meaning kept)
- Before: the union listed the Jest files, the two extension tests of P0-T1, `tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1`, and the three Python gitignore tests.
- After: the union also lists `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`.
- Reason: [P1-T1] `Existing tests` states that `HarnessGeneration.RepoGate.Tests.ps1` reads swept output and runs in the P1 gate, but the P1-T2 union omitted it. The fix aligns the gate with the stated intent; no assertion changes.

## Fix 2

- Location: [P2-T4] Acceptance
- Defect class: unsatisfiable literal condition (trivial; meaning kept)
- Before: the parity fixture and Python twin are not modified (`git status --porcelain` lists neither).
- After: the parity fixture and Python twin are not modified by this task (the `git hash-object` value of each, recorded in the task-check evidence before and after the task, is unchanged, and the Python twin's value equals the one in the P1-T1 apply artifact).
- Reason: [P1-T1] rewrites both files through the rename tool and the plan has no commit task between phases, so both files are listed as modified by `git status --porcelain` at P2-T4 regardless of what P2-T4 does. The intent (P2-T4 adds no change to either file) is unchanged and is now observable.
