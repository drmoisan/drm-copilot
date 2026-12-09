# Task Check [P2-T2]

Timestamp: 2026-12-06T11-10
Command: sh SCRATCH/exec/issue-1256-tcprep.sh <worktree> SCRATCH/exec p2t2 (prettier --check on the changed files; eslint on the two TS files; npm --prefix extensions/drm-harness run typecheck; launcher suite jest-extension over the selection below)
EXIT_CODE: 0
Output Summary:
- Changed files: `extensions/drm-harness/src/legacy-identity/settings-migration-plan.ts` (new), `extensions/drm-harness/test/legacy-identity/settings-migration-plan.test.ts` (new), `extensions/drm-harness/jest.legacy-identity-coverage.json` (entry `./src/legacy-identity/settings-migration-plan.ts` at lines 85, branches 75).
- First pass: eslint exit 1 (`@typescript-eslint/no-unused-vars` on two destructured names in the test helper); the helper was rewritten to filter entries and the check restarted from step 1. Second pass: prettier 0 ("All matched files use Prettier code style!"), eslint 0, tsc 0, jest-extension 0 (3 suites, 18 tests passed).
- The planner's only import is `import type { LegacyIdentityPair }` from `./legacy-identity-map`; it imports nothing from `vscode`.
- Cases (each over the three pairs of `LEGACY_SETTINGS_KEYS`, count asserted): AC-18 Global copy, AC-19 Workspace copy (single-folder workspace with a folder value, no `folder-window-scope` skip), AC-20 new only, AC-21 both set, AC-22 multi-root folder value with a report line naming the key, AC-23 markers present, Global marker only; plus a single-folder case asserting no `folder-window-scope` skip.

## Selection and Rule

Rule: the new test file, the coverage-map tests (D-18 readers of `jest.legacy-identity-coverage.json`), and the map tests (the planner reads `LEGACY_SETTINGS_KEYS`). No pytest or Pester file reads the new paths (search of the test trees for `settings-migration-plan` and `jest.legacy-identity-coverage`: only the two coverage and planner tests).

| Test file | Disposition |
|---|---|
| extensions/drm-harness/test/legacy-identity/settings-migration-plan.test.ts | new |
| extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts | unchanged; reads the updated map |
| extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts | unchanged |
