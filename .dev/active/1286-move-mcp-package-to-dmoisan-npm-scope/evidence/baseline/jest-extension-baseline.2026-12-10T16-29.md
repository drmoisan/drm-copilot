# Phase 0 Baseline: Jest Extension Gate (P0-T4)

Timestamp: 2026-12-10T16-28
Command: env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension --coverage --coverageReporters=json-summary --coverageReporters=text-summary --coverageReporters=lcov (one Jest coverage run of `extensions/drm-harness` through `node run-jest.cjs`, normal parallel workers)
EXIT_CODE: 0
Pass type: full
Tier: CURRENT
Output Summary:
- `Test Suites: 450 passed, 450 total`; `Tests: 7375 passed, 7375 total`. Failures: 0. Pre-existing failures: none.
- Repo-wide coverage (`extensions/drm-harness/coverage/coverage-summary.json`, total): lines 79198 of 81031 = 97.73%; branches 12722 of 13356 = 95.25%.
- Per-file coverage of the in-scope TypeScript files:
  - `extensions/drm-harness/src/lib/push-down/legacy-name-mapping.ts`: lines 167 of 167 = 100%; branches 16 of 17 = 94.11%.
  - `extensions/drm-harness/src/lib/push-down-integration/integration-legacy-names.ts`: lines 262 of 262 = 100%; branches 60 of 61 = 98.36%.
  - `extensions/drm-harness/src/migrate-development-docs-cli.ts`: lines 138 of 143 = 96.5%; branches 39 of 41 = 95.12%.
- Summary helper: SCRATCH/issue-1286-jest-summary.ps1 (reads the summary report only).
