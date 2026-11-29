# Preflight Fixes

Timestamp: 2026-11-29T03-11
Plan: .dev/active/1253-drm-harness-push-down-compatibility/plan.2026-11-28T21-24.md

## Fix 1

- Location: [P0-T2] Acceptance
- Defect class: unsatisfiable literal condition (trivial; meaning kept)
- Before: `git status --porcelain` is unchanged by the task.
- After: `git status --porcelain` is unchanged by the task apart from the new files under `<FEATURE>/evidence/`.
- Reason: the task writes its own baseline artifacts under `<FEATURE>/evidence/baseline/`, which appear as untracked entries in porcelain output, so the unqualified condition could not pass. The intent (no tracked file changed by a check-mode formatter) is unchanged.

## Fix 2

- Location: [P1-T1] Acceptance
- Defect class: unsatisfiable literal condition (trivial; meaning kept)
- Before: `git status --porcelain` lists only PD1 paths;
- After: `git status --porcelain` lists only PD1 paths apart from the new files under `<FEATURE>/evidence/`;
- Reason: the Phase 0 artifacts and the P1-T1 dry-run and apply artifacts are untracked files under `<FEATURE>/evidence/` and appear in porcelain output. The intent (the sweep changes only push-down surface paths) is unchanged.
