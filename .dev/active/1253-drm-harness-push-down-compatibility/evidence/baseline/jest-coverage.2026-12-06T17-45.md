Timestamp: 2026-12-06T17-45
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary
EXIT_CODE: 1
Head: 70d7ec5ff
Pass type: full
Tier: CURRENT
Output Summary: Phase 0 baseline, one parallel Jest run (normal workers). Test Suites: 5 failed, 440 passed, 445 total. Tests: 13 failed, 7279 passed, 7292 total. Repo-wide (extension) coverage: lines 97.68% (78604/80468), branches 95.18% (12601/13239).

## Per-File Coverage (from coverage-summary.json of this run)

| File | Lines | Branches |
| --- | --- | --- |
| src/lib/push-down/push-down-ci-workflows.ts | 100% | 97.18% |
| src/lib/push-down/push-down-ci-layer.ts | 100% | 96.66% |
| src/lib/push-down/push-down-apply.ts | 100% | 98.27% |
| src/lib/push-down/claude-gitignore-merge.ts | 100% | 100% |
| src/lib/push-down/push-down-integration-needed.ts | 100% | 95.55% |
| src/lib/push-down-integration/integration-items.ts | 100% | 100% |
| src/lib/push-down-integration/integration-detect.ts | 100% | 99.25% |
| src/lib/push-down-integration/integration-validate-artifacts.ts | 100% | 91.89% |

## Baseline Failures (13 tests in 5 files)

- `test/lib/push-down/push-down-ci-contract.test.ts`: "every brief copy names the CI data file after the refresh rule" (push-down surface; the brief already holds the renamed data-file path, the test still holds the legacy token).
- `test/extension.push-down-claude-customizations.test.ts`: 4 tests of "drm-copilot pushDownClaudeCustomizations command" (push-down surface, pre-rename command ids).
- `test/repo-automation-command-registration-admin.push-down.test.ts`: 5 tests of "push-down command additions (issue #1029)" (push-down surface, pre-rename command ids).
- `test/packaging/push-down-integration-exposure.test.ts`: "S55 positive: the bundled Codex config enables both tools after validate_orchestration_artifacts with no approval table" (push-down surface, pre-rename MCP server key).
- `test/lib/validate/orchestration-handoff-authority-service-binding.test.ts`: 2 tests of "independent binding authority over a mutated envelope" (extension surface; not a push-down file).
