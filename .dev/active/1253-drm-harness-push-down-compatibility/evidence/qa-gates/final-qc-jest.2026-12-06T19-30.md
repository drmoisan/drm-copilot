Timestamp: 2026-12-06T19-30
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary "--testNamePattern=^(?!independent binding authority over a mutated envelope blocks (an equal relationship whose observed HEAD differs from the expected source HEAD|when the observed checkout branch contradicts the independent context)$)"
EXIT_CODE: 0
Head: a824b30e77197f94720c332998e212b8ad7165cf
Pass type: full
Tier: CURRENT
Restart reason: pass 1 showed a per-file branch-ratio drop for integration-validate-artifacts.ts (91.89% to 91.78%); a V4 test was added and the loop restarted
Trigger files: none
Duration seconds: 45
Output Summary: full parallel Jest run in coverage mode with the two pending-integration nodes deselected: Test Suites 450 passed / 450; Tests 7373 passed, 2 skipped (the deselected nodes), 0 failed. Repo-wide (extension): lines 97.73% (79198/81031), branches 95.25% (12721/13355). The same run without deselection (2026-12-06T19-06) had exactly the two pending-integration nodes failing, both also failing in the Phase 0 baseline.

## Comparison with the Phase 0 Baseline (jest-coverage.2026-12-06T17-45.md)

| File | Baseline lines / branches | Final lines / branches | Result |
| --- | --- | --- | --- |
| repo-wide (extension) | 97.68% / 95.18% | 97.73% / 95.25% | no drop |
| src/lib/push-down/push-down-ci-workflows.ts | 100% / 97.18% | 100% / 97.46% | no drop |
| src/lib/push-down/push-down-ci-layer.ts | 100% / 96.66% | 100% / 96.77% | no drop |
| src/lib/push-down/push-down-apply.ts | 100% / 98.27% | 100% / 98.41% | no drop |
| src/lib/push-down/claude-gitignore-merge.ts | 100% / 100% | 100% / 100% | no drop |
| src/lib/push-down/push-down-integration-needed.ts | 100% / 95.55% | 100% / 97.87% | no drop |
| src/lib/push-down-integration/integration-items.ts | 100% / 100% | 100% / 100% | no drop |
| src/lib/push-down-integration/integration-detect.ts | 100% / 99.25% | 100% / 99.29% | no drop |
| src/lib/push-down-integration/integration-validate-artifacts.ts | 100% / 91.89% | 100% / 93.24% | no drop |
| src/lib/push-down/legacy-name-mapping.ts (new) | - | 100% / 94.11% | meets 85 / 75 |
| src/lib/push-down-integration/integration-legacy-names.ts (new) | - | 100% / 98.36% | meets 85 / 75 |

New failing tests: none. Baseline failures resolved by the sweep: the 11 push-down-surface failures of the baseline (push-down-ci-contract, extension.push-down-claude-customizations, repo-automation-command-registration-admin.push-down, push-down-integration-exposure) now pass. Pending-integration nodes: see `pending-integration.2026-12-06T19-27.md`.
