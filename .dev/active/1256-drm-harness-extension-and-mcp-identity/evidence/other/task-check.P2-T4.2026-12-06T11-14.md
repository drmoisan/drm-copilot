# Task Check [P2-T4]

Timestamp: 2026-12-06T11-14
Command: sh SCRATCH/exec/issue-1256-tcprep.sh <worktree> SCRATCH/exec p2t4 (prettier --check on the changed files; eslint on the two TS files; npm --prefix extensions/drm-harness run typecheck; launcher suite jest-extension over the selection below)
EXIT_CODE: 0
Output Summary:
- Changed files: `extensions/drm-harness/src/legacy-identity/command-aliases.ts` (new), `extensions/drm-harness/test/legacy-identity/command-aliases.test.ts` (new), `extensions/drm-harness/jest.legacy-identity-coverage.json` (entry `./src/legacy-identity/command-aliases.ts` at lines 85, branches 75).
- First pass: eslint exit 1 (`@typescript-eslint/no-unused-vars` on a rest parameter of the warning mock); the mock was retyped through `jest.fn<...>` and the check restarted from step 1. Second pass: prettier 0 ("All matched files use Prettier code style!"), eslint 0, tsc 0, jest-extension 0 (3 suites, 14 tests passed).
- Registrar tests, each iterating every pair of `LEGACY_COMMAND_IDS` (count asserted non-zero): one alias per old id when the legacy extension is absent; AC-28 and US-AC-8 (arguments forwarded to the new id, the new command's result returned); AC-29 and US-AC-9 (one-argument warning naming the old and new id, no `modal: true`, alias resolves while the warning promise never settles); AC-30 (one output line per invocation naming the old id); AC-32 (legacy extension installed: no registration, exactly one reason line).
- `extensions/drm-harness/package.json` is unchanged (`git diff HEAD` empty), and the map test `contributes.commands holds no legacy id` passes in this selection.

## Selection and Rule

Rule: the new test file, the coverage-map tests (D-18 readers of `jest.legacy-identity-coverage.json`), and the map tests (which pin `contributes.commands`). No pytest or Pester file reads the new paths.

| Test file | Disposition |
|---|---|
| extensions/drm-harness/test/legacy-identity/command-aliases.test.ts | new |
| extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts | unchanged |
| extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts | unchanged; reads the updated map |
