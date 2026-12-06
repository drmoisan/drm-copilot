# Task Check [P2-T1]

Timestamp: 2026-12-06T11-07
Command: sh SCRATCH/exec/issue-1256-tc.sh <worktree> SCRATCH/exec p2t1 (prettier --check on the changed files; eslint on the three TS files; npm --prefix extensions/drm-harness run typecheck; launcher suites jest-extension, jest, pytest (with the pending node 31 --deselect), and pester -TestPath over the selection below)
EXIT_CODE: 0
Output Summary:
- Changed files: `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts` (new), `extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts` (new), `extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts` (new), `extensions/drm-harness/jest.legacy-identity-coverage.json` (new), `extensions/drm-harness/jest.config.cjs` (one `require` line after the push-down require, one spread after `...pushDownCoverageThresholds`; 699 lines).
- First pass: prettier exit 1 on `legacy-identity-map.test.ts` (line wrap); `prettier --write` applied and the check restarted from step 1. Second pass: prettier 0 ("All matched files use Prettier code style!"), eslint 0, tsc 0.
- jest-extension: 6 suites, 44 tests passed (the 7 map tests, the 2 coverage tests, and the 4 `jest.config.cjs` readers).
- jest root: `tests/unit/jest-config-resolution.test.ts` 14 passed.
- pytest: 87 passed.
- Pester: 1109 cases, 0 failed, 0 skipped; `PRC-LEDGER-CHAIN-HOLDS` and `PRC-LEDGER-SUBCHAIN-HOLDS` pass, so the `jest.config.cjs` edit lies outside every recorded ledger region.

## Selection and Rule

Rule: the new test files, plus the D-18 readers of `extensions/drm-harness/jest.config.cjs` and the new `jest.legacy-identity-coverage.json` (tracked test-tree files whose text holds the path; support modules replaced by the tests that import or dot-source them), plus `ProcessReductionChain.Ledger.Tests.ps1`.

| Test file | Reason | Disposition |
|---|---|---|
| extensions/drm-harness/test/legacy-identity/legacy-identity-map.test.ts | new | new |
| extensions/drm-harness/test/legacy-identity/legacy-identity-coverage.test.ts | new; reads the map and `jest.config.cjs` | new |
| extensions/drm-harness/test/discovery-coverage-contracts.test.ts | reader (joined) | unchanged: asserts only its own entries |
| extensions/drm-harness/test/development-docs-migration-coverage-contracts.test.ts | reader (joined) | unchanged: asserts only its own entries |
| extensions/drm-harness/test/jest-config-resolution.test.ts | reader (package-relative) | unchanged: asserts `testMatch` |
| extensions/drm-harness/test/lib/validate/plan-gate-scratch.test.ts | reader (package-relative) | unchanged |
| tests/unit/jest-config-resolution.test.ts | reader (root `jest.config.cjs`) | unchanged |
| tests/scripts/claude-lib/blast-radius/BlastRadiusTokenShape.Tests.ps1 | in-memory token fixture | unchanged: hand-edited file not read |
| tests/scripts/dev_tools/test_blast_radius_extraction_rules.py | in-memory token fixture | unchanged: hand-edited file not read |
| tests/scripts/dev_tools/test_blast_radius_token_shapes.py | in-memory token fixture | unchanged: hand-edited file not read |
| tests/scripts/claude-skills/test-execution-policy/TestCadenceTier.Tests.ps1 | names the file (search on the current tree; not in the plan list) | unchanged |
| tests/scripts/claude-lib/file-size-policy/ (folder) | importers of the support file `FileSizePolicy.Cases.ps1` | unchanged |
| tests/scripts/product-rename/ (folder) | importers of the support file `ProductRename.SpecTables.ps1` | unchanged (X-15) |
| tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1 | ledger region check (D-15) | unchanged |

Support files naming the path in comments only: `test/lib/validate/parallel-kickoff-fixtures.ts`, `test/lib/validate/parallel-state-test-support.ts` (not test files).
