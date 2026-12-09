# Scope Check (Remediation Cycle 1, F2) [P2-T2]

Timestamp: 2026-12-06T10-04
Command: sh SCRATCH/issue-1251-scope.sh (merge base from `git merge-base origin/epic/drm-harness-rename-integration HEAD`; pre-cycle head is the parent of the first cycle commit; `git diff --name-status -M` and `git diff --numstat -M` against both refs; `git status --porcelain`)
EXIT_CODE: 0
Output Summary:
- Merge base: `e866c466fe6eab1524b2ce60a8773a327213a9ba`. Pre-cycle head: `35260063f618eb18af4e60e4b72032302cfad2de`.
- This cycle (pre-cycle head to HEAD): 21 paths. Added: 18 evidence files under `evidence/baseline/`, `evidence/other/`, and `evidence/qa-gates/`. Modified: `remediation-plan.2026-12-06T09-40.md` (planner authoring plus check-offs; the plan of record), `spec.md` (1 line in, 1 out: the S5 checkbox), and `poetry.lock` (6 in, 6 out).
- `poetry.lock` is the only path outside the feature folder that this cycle changed.
- Branch diff from the merge base: 609 paths, 552 of them outside the feature folder (the same set as before this cycle). `poetry.lock` from the merge base is now 3 in, 3 out (name, package `python-versions`, content-hash), down from the F2 state.
- Paths outside the feature folder that appear in the merge-base diff now but did not before this cycle: 0. No path outside the main plan's allowed set was added.
- `git status --porcelain`: empty (every change is committed).
- Result: PASS.
