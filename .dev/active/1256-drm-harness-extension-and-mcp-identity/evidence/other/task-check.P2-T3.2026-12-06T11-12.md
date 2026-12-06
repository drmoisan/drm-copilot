# Task Check [P2-T3]

Timestamp: 2026-12-06T11-12
Command: sh SCRATCH/exec/issue-1256-tcprep.sh <worktree> SCRATCH/exec p2t3 write (prettier --write, then prettier --check on the changed files; eslint on the two TS files; npm --prefix extensions/drm-harness run typecheck; launcher suite jest-extension over the selection below)
EXIT_CODE: 0
Output Summary:
- Changed files: `extensions/drm-harness/src/legacy-identity/settings-migration.ts` (new), `extensions/drm-harness/test/legacy-identity/settings-migration.test.ts` (new), `extensions/drm-harness/jest.legacy-identity-coverage.json` (entry `./src/legacy-identity/settings-migration.ts` at lines 85, branches 75).
- prettier --write wrapped lines in the two new files before the check; prettier --check 0 ("All matched files use Prettier code style!"), eslint 0, tsc 0, jest-extension 0 (3 suites, 20 tests passed).
- Adapter tests: US-AC-1 (one Global update of the new key with the old value at `ConfigurationTarget.Global`), US-AC-2 (the same at `ConfigurationTarget.Workspace`), US-AC-3 (both set: no update), US-AC-4 (multi-root folder value: one report line naming the key; no update, none at `WorkspaceFolder`), AC-24 and US-AC-7 (updates recorded, none names an old key), AC-25 (marker `drmHarnessExtension.settingsMigration.v1` absent while a Global update is pending; each marker written to its own memento after the last update of its scope), AC-26 and US-AC-6 (rejection logged with key, `Global`, and the error; Global marker unset; the next run retries and sets it), US-AC-5 (second run performs no update), and `rejects when inspect throws`.
- The adapter guards only the `update` call; a failing `inspect` rejects the migration promise.

## Selection and Rule

Rule: the new test file, the coverage-map tests (D-18 readers of `jest.legacy-identity-coverage.json`), and the planner tests (the adapter calls the planner). No pytest or Pester file reads the new paths (search of the test trees).

| Test file | Disposition |
|---|---|
| extensions/drm-harness/test/legacy-identity/settings-migration.test.ts | new |
| extensions/drm-harness/test/legacy-identity/settings-migration-plan.test.ts | unchanged |
| extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts | unchanged; reads the updated map |
